# PreviewOps

A CI/CD platform that gives every pull request its own live preview and deploys `main` to AWS with automatic rollback.

**Tech:** Linux, Bash, Git, GitHub Actions, Docker Compose, AWS (EC2, ECR, IAM, SSM), FastAPI, PostgreSQL

## Architecture
```mermaid
flowchart LR
  Dev[Developer] --> GH[GitHub Actions]
  GH -->|OIDC login| AWS[AWS IAM]
  GH -->|push image| ECR
  GH -->|SSM command| EC2
  ECR -->|pull image| EC2
  EC2 --> Prod[Main app :80]
  EC2 --> PR[PR previews :8001-8100]
```

## Features
- Tests run before every deployment
- A separate app and database for each pull request, removed on close
- Automatic rollback when a health check fails
- No stored AWS access keys and no open SSH port

- Trivy scan blocks images with fixable high or critical vulnerabilities (on pushes and PR checks)

## Screenshots
![Rollback](docs/rollback.png)
![Preview](docs/preview.png)

## Limitations
- Brief downtime during deployment
- HTTP only, on a single server
- Previews share the production server