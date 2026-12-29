# Cloud Run & Cloud Functions Deployment Scaffold

This repository provides a scaffold for deploying two independent workloads—**N8N** and **LangFlow**—to Google Cloud Platform (GCP) using Terraform. It includes opinionated defaults for managing Python tooling with [uv](https://github.com/astral-sh/uv), linting with [Ruff](https://docs.astral.sh/ruff/), and infrastructure-as-code definitions for Cloud Run and Cloud Functions.

## Repository layout

```
.
├── docs/                     # Extended documentation and runbooks
├── infra/                    # Shared Terraform provider configuration and modules
├── projects/
│   ├── langflow/             # LangFlow-specific IaC and application code
│   └── n8n/                  # N8N-specific IaC and application code
├── pyproject.toml            # Python project definition managed by uv
├── ruff.toml                 # Ruff linting configuration
└── README.md                 # Project overview and quickstart
```

Refer to [`docs/deployment.md`](docs/deployment.md) for detailed setup, deployment, and testing instructions.
# Cloud Run AI Deployment Scaffold

This repository provides a Terraform- and Python-based scaffold for deploying two independent
workloads—**N8N** and **LangFlow**—to Google Cloud Run and Google Cloud Functions. The project is
opinionated around:

- Infrastructure-as-code definitions managed with Terraform.
- Python automation tooling using [UV](https://github.com/astral-sh/uv) for dependency management.
- Google Cloud Python SDKs for scripting around deployment workflows.
- Linting and formatting enforced through [Ruff](https://docs.astral.sh/ruff/).

## Contents

- `docs/PROJECT_PLAN.md`: High-level roadmap and checklist for implementing the scaffold.
- `docs/DEPLOYMENT_GUIDE.md`: Step-by-step instructions for provisioning resources and running
  validation checks.
- `terraform/`: Terraform configurations for each workload.
- `scripts/`: Python helper utilities that will evolve into automation entrypoints.

## Getting Started

1. Install the required tooling:
   - [Terraform](https://developer.hashicorp.com/terraform/tutorials/gcp-get-started/install-cli)
   - [Google Cloud SDK](https://cloud.google.com/sdk/docs/install)
   - [UV](https://github.com/astral-sh/uv#installation)
   - Python 3.10 or newer

2. Install Python dependencies using UV:

   ```bash
   uv sync
   ```

3. Run Ruff to ensure code quality:

   ```bash
   uv run ruff check .
   ```

4. Follow the deployment guide in `docs/DEPLOYMENT_GUIDE.md` to provision infrastructure.

## Repository Status

The repository currently contains placeholder Terraform modules and Python scripts to illustrate the
structure. Extend the definitions with environment-specific variables, secrets management, and
CI/CD workflows as needed for production usage.

This repository provides a Terraform-first scaffold for deploying two independent workloads—**N8N** and **Lang Flow**—onto Google Cloud Run and Google Cloud Functions. It includes Python tooling managed by [uv](https://github.com/astral-sh/uv) and linting powered by [Ruff](https://docs.astral.sh/ruff/).

## Repository Layout

```
.
├── docs/
│   ├── deployment-guide.md       # Step-by-step operational documentation
│   └── project-plan.md           # High-level plan and backlog
├── projects/
│   ├── langflow/
│   │   └── terraform/            # Terraform IaC for Lang Flow
│   └── n8n/
│       └── terraform/            # Terraform IaC for N8N
├── scripts/                      # Python helper scripts (auth checks, deploy orchestration)
├── pyproject.toml                # Python environment managed through uv
├── ruff.toml                     # Linting rules for Ruff
└── README.md
```

## Getting Started

1. Install the prerequisites:
   - Terraform >= 1.5
   - Python 3.11+
   - [uv CLI](https://docs.astral.sh/uv/getting-started/installation/)
   - Google Cloud SDK (`gcloud`)

2. Authenticate with Google Cloud:
   ```bash
   gcloud auth login
   gcloud auth application-default login
   ```

3. Create a Python virtual environment managed by uv:
   ```bash
   uv venv
   source .venv/bin/activate
   uv pip install -e .
   ```

4. Navigate to the desired project (e.g., `projects/n8n/terraform`) and follow the deployment guide in [`docs/deployment-guide.md`](docs/deployment-guide.md).

## Contributing

- Run `uv pip install -e .` to install dependencies.
- Run `uv run ruff check .` before committing.
- Execute `terraform fmt` and `terraform validate` within each project directory to verify infrastructure configurations.

## License

This project is licensed under the [MIT License](LICENSE).
This repository provides Terraform infrastructure-as-code, Python deployment helpers, and tooling configuration for deploying **N8N** and **LangFlow** workloads to **Google Cloud Run** and **Google Cloud Functions**. The scaffold standardises provider configuration, package management with [uv](https://docs.astral.sh/uv/), linting with [Ruff](https://docs.astral.sh/ruff/), and automation scripts for future CI/CD pipelines.

## Repository layout

```
.
├── infrastructure/
│   ├── n8n/
│   │   ├── cloud_run/
│   │   └── cloud_functions/
│   └── langflow/
│       ├── cloud_run/
│       └── cloud_functions/
├── src/cloud_run_ai/
│   ├── common/
│   ├── langflow/
│   └── n8n/
├── scripts/
└── docs/
```

- `infrastructure/` – Terraform configurations for each workload and target platform.
- `src/cloud_run_ai/` – Python helpers for generating deployment manifests and orchestrating workflows.
- `scripts/` – Command line entry points, including `deploy.py`.
- `docs/` – Detailed documentation covering setup, testing, and deployment guidance.

## Getting started

### Prerequisites

- Terraform ≥ 1.6
- Python ≥ 3.11
- [uv](https://docs.astral.sh/uv/) for dependency management
- Google Cloud CLI with application default credentials

### Bootstrap the Python environment

```bash
uv sync
uv run scripts/deploy.py --help
```

`uv sync` reads `pyproject.toml` and installs both runtime and development dependencies (including Ruff when the `--dev` flag is used).

### Run linting

```bash
uv run ruff check src scripts
```

### Terraform workflows

Each workload has an independent Cloud Run and Cloud Functions stack. Navigate to the relevant directory, copy `terraform.tfvars.example`, customise values, and apply:

```bash
cd infrastructure/n8n/cloud_run
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

See [`docs/deployment-guide.md`](docs/deployment-guide.md) for a complete walkthrough, including environment variable recommendations and testing guidance.

## Automation helpers

The `scripts/deploy.py` CLI exposes a `show-config` command that surfaces the resolved Python configuration objects for each project. This can be integrated into CI jobs or used locally to validate configuration prior to applying Terraform.

```bash
uv run python scripts/deploy.py show-config n8n --project-id=my-project --region=us-central1 \
  --image=us-docker.pkg.dev/my-project/applications/n8n:latest --service-account=n8n@my-project.iam.gserviceaccount.com
```

## Next steps

1. Configure remote Terraform state (for example, using Google Cloud Storage).
2. Integrate the CLI and Terraform modules into your CI/CD pipeline.
3. Extend the Python helpers with API calls to trigger Cloud Build or Cloud Deploy once images are updated.
