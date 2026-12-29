# Deployment Guide

This guide walks through configuring and deploying the N8N and Lang Flow projects onto Google Cloud Run and Google Cloud Functions using Terraform.

## Prerequisites

- Google Cloud project with billing enabled.
- IAM permissions: `roles/owner` or a combination that grants access to Cloud Run, Cloud Functions, IAM, Artifact Registry, and Cloud Build.
- Installed tooling:
  - Terraform >= 1.5
  - Python 3.11+
  - [uv](https://docs.astral.sh/uv/) for Python package management
  - Google Cloud SDK (`gcloud`)

## 1. Authenticate and Configure GCP

```bash
gcloud auth login
gcloud auth application-default login
gcloud config set project <PROJECT_ID>
```

Enable required APIs (Terraform also enables them, but pre-enabling reduces first-run latency):

```bash
gcloud services enable run.googleapis.com cloudfunctions.googleapis.com \
  artifactregistry.googleapis.com cloudbuild.googleapis.com secretmanager.googleapis.com
```

## 2. Bootstrap the Python Environment

```bash
uv venv
source .venv/bin/activate
uv pip install -e .[dev]
```

Verify tooling:

```bash
uv run python -m scripts.env_check
uv run ruff check .
```

## 3. Prepare Artifact Registries and Images

1. Create an Artifact Registry repository for each workload (optional but recommended).
2. Build and push container images for N8N and Lang Flow:

```bash
gcloud builds submit --tag REGION-docker.pkg.dev/PROJECT_ID/n8n/n8n:latest path/to/n8n

gcloud builds submit --tag REGION-docker.pkg.dev/PROJECT_ID/langflow/langflow:latest path/to/langflow
```

## 4. Package Cloud Function Source

1. Author Cloud Function code (Python 3.11) for background tasks or webhooks.
2. Package the source code:

```bash
cd path/to/function
zip -r n8n-function.zip main.py requirements.txt
zip -r langflow-function.zip main.py requirements.txt
```

3. Upload the archives to dedicated Cloud Storage buckets (or allow Terraform to create them):

```bash
gsutil mb -l REGION gs://n8n-functions-<SUFFIX>/
gsutil cp n8n-function.zip gs://n8n-functions-<SUFFIX>/

gsutil mb -l REGION gs://langflow-functions-<SUFFIX>/
gsutil cp langflow-function.zip gs://langflow-functions-<SUFFIX>/
```

## 5. Deploy Infrastructure with Terraform

### N8N

```bash
cd projects/n8n/terraform
terraform init
terraform apply \ 
  -var="project_id=PROJECT_ID" \ 
  -var="n8n_container_image=REGION-docker.pkg.dev/PROJECT_ID/n8n/n8n:latest" \ 
  -var="n8n_function_bucket_name=n8n-functions-SUFFIX" \ 
  -var="n8n_function_source_object=n8n-function.zip"
```

### Lang Flow

```bash
cd projects/langflow/terraform
terraform init
terraform apply \ 
  -var="project_id=PROJECT_ID" \ 
  -var="langflow_container_image=REGION-docker.pkg.dev/PROJECT_ID/langflow/langflow:latest" \ 
  -var="langflow_function_bucket_name=langflow-functions-SUFFIX" \ 
  -var="langflow_function_source_object=langflow-function.zip"
```

## 6. Post-Deployment Validation

1. Confirm Cloud Run services are serving traffic:
   ```bash
   curl https://<n8n-service-url>
   curl https://<langflow-service-url>
   ```
2. Trigger Cloud Functions via HTTP or Pub/Sub (depending on your implementation) to ensure proper wiring.
3. Inspect Cloud Run and Cloud Functions logs via:
   ```bash
   gcloud logs read --project=PROJECT_ID --limit=50 "resource.type=cloud_run_revision"
   gcloud logs read --project=PROJECT_ID --limit=50 "resource.type=cloud_function"
   ```

## 7. Testing Methodology

- **Infrastructure Validation**: Run `terraform validate` in each project directory and optionally `terraform plan` before apply.
- **Integration Tests**: Use Cloud Run URL smoke tests and Cloud Function invocations as described above.
- **Python Tooling**: Execute `uv run ruff check .` and `uv run python -m scripts.env_check` in CI to ensure dependencies and environment remain healthy.
- **Observability**: Configure alerting on Cloud Run error rates and Cloud Function execution failures using Cloud Monitoring.

## 8. Cleanup

To remove resources when no longer needed:

```bash
terraform destroy -var="project_id=PROJECT_ID" ...
```

Repeat for both project directories.
This guide outlines the steps required to provision the infrastructure for N8N and LangFlow on Google Cloud using Terraform, configure the Python tooling, and validate the resulting deployments.

## 1. Plan the deployment

1. Identify the Google Cloud project that will host the workloads.
2. Create a dedicated Artifact Registry repository for container images (`gcloud artifacts repositories create`).
3. Decide on networking requirements (VPC connectors, ingress restrictions, secrets) for each service.
4. Gather environment variables and secrets required by N8N and LangFlow.

Document these decisions inside your team runbook or in a `terraform.tfvars` file before applying the infrastructure.

## 2. Configure authentication

```bash
# Authenticate the gcloud CLI and application default credentials
gcloud auth login
gcloud auth application-default login

# Set the target project and region
gcloud config set project <PROJECT_ID>
gcloud config set run/region <REGION>
```

If you are using a CI/CD system, configure a dedicated service account with the following roles:

- `roles/run.admin`
- `roles/cloudfunctions.admin`
- `roles/iam.serviceAccountUser`
- `roles/secretmanager.admin`
- `roles/storage.admin`

## 3. Manage Python dependencies with uv

```bash
uv sync --dev
```

The `--dev` flag installs Ruff alongside runtime dependencies so you can lint the repository locally. To inspect the generated Python configuration for a workload, use the CLI helper:

```bash
uv run python scripts/deploy.py show-config langflow --target=cloud-run \
  --project-id=<PROJECT_ID> --region=<REGION> \
  --image=<REGION>-docker.pkg.dev/<PROJECT_ID>/langflow/langflow:latest \
  --service-account=langflow@<PROJECT_ID>.iam.gserviceaccount.com
```

## 4. Prepare Terraform variables

Each Terraform directory expects a `terraform.tfvars` file. Example values for N8N Cloud Run:

```hcl
project_id             = "my-project"
region                 = "us-central1"
image                  = "us-docker.pkg.dev/my-project/applications/n8n:latest"
service_name           = "n8n-automation"
service_account_email  = "n8n@my-project.iam.gserviceaccount.com"
min_instances          = 1
max_instances          = 3
environment_variables = {
  N8N_BASIC_AUTH_USER = "admin"
  N8N_BASIC_AUTH_PASSWORD = "changeme"
}
labels = {
  environment = "dev"
  workload    = "n8n"
}
annotations = {
  "run.googleapis.com/client-name" = "terraform"
}
```

For Cloud Functions, specify `source_bucket_name` and `source_archive_object` that contain your zipped function code, along with the `event_trigger` object describing Pub/Sub topics or other events.

## 5. Apply Terraform

```bash
cd infrastructure/n8n/cloud_run
terraform init
terraform plan -var-file=terraform.tfvars -out=tfplan
terraform apply tfplan
```

Repeat the process for `langflow/cloud_run`, `n8n/cloud_functions`, and `langflow/cloud_functions` as required. Consider configuring backend state storage (for example, a Google Cloud Storage bucket) before collaboration.

## 6. Post-deployment validation

1. Visit the Cloud Run URL output by Terraform to confirm the application loads.
2. For Cloud Functions, trigger the Pub/Sub topic or HTTP invocation depending on the event trigger.
3. Verify logs using:

   ```bash
  gcloud run services logs read <SERVICE_NAME> --region <REGION>
  gcloud functions logs read <FUNCTION_NAME> --gen2
   ```

4. Ensure the service accounts have the correct permissions and secrets are accessible.

## 7. Automated testing strategy

- **Infrastructure validation**: run `terraform plan` in CI on every pull request and fail the build when changes introduce drift.
- **Policy enforcement**: integrate tools like `terraform fmt` and `terraform validate` to catch syntax errors early.
- **Runtime smoke tests**: implement HTTP or Pub/Sub based checks that run after deployment to confirm the services respond with 200 OK and return expected payloads.
- **Python linting**: execute `uv run ruff check` as part of the CI pipeline to guarantee code quality across helper scripts.

Following these steps ensures repeatable, auditable deployments for both N8N and LangFlow across Cloud Run and Cloud Functions.
