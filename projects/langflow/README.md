# LangFlow Deployment

This directory contains Terraform configuration and application scaffolding for running [LangFlow](https://github.com/logspace-ai/langflow) on Google Cloud Run with a companion Cloud Function for lightweight HTTP proxying or automation tasks.

## Structure

- `terraform/` — Infrastructure definitions for Cloud Run, Cloud Functions, buckets, and IAM.
- `app/cloud_function/` — Python entry point scaffold for the HTTP Cloud Function.

## Usage

1. Copy `terraform/terraform.tfvars.example` to `terraform.tfvars` and adjust values for your project.
2. Initialize Terraform in the directory:

   ```bash
   cd terraform
   terraform init
   ```

3. Review the plan before applying:

   ```bash
   terraform fmt
   terraform validate
   terraform plan -var-file="terraform.tfvars"
   ```

4. Apply once the plan meets expectations:

   ```bash
   terraform apply -var-file="terraform.tfvars"
   ```

Customize `app/cloud_function/main.py` to integrate with LangFlow APIs or automation requirements. Manage dependencies using the `langflow` optional dependency group defined in the repository `pyproject.toml`.
# Lang Flow Infrastructure

Terraform configuration for deploying the Lang Flow application to Google Cloud Run with an accompanying Cloud Function for orchestrating asynchronous tasks.

## Infrastructure Components

- Google Cloud Run v2 service running the Lang Flow container image.
- Dedicated service account associated with the Cloud Run revision.
- Optional public invoker binding for external access.
- Cloud Storage bucket dedicated to function source archives.
- 2nd generation Cloud Function for orchestrating webhook or batch processing tasks with access to the Cloud Run URL.
- API enablement for Cloud Run, Cloud Functions, Cloud Build, Artifact Registry, and Secret Manager.

## Required Variables

| Variable | Description |
| --- | --- |
| `project_id` | Target Google Cloud project ID. |
| `region` | Deployment region (defaults to `us-central1`). |
| `langflow_container_image` | Fully qualified container image for Lang Flow. |
| `langflow_function_bucket_name` | Cloud Storage bucket hosting the function artifact. |
| `langflow_function_source_object` | Object name for the uploaded Cloud Function source archive. |

## Usage

```bash
terraform init
terraform apply -var="project_id=YOUR_PROJECT" \
  -var="langflow_container_image=REGION-docker.pkg.dev/YOUR_PROJECT/langflow/langflow:latest" \
  -var="langflow_function_bucket_name=YOUR_BUCKET" \
  -var="langflow_function_source_object=langflow-function.zip"
```

Refer to [`../../docs/deployment-guide.md`](../../docs/deployment-guide.md) for a full walkthrough.
