# 🐮 Wisecow - Containerization & Kubernetes Deployment

This repository contains the **Wisecow** Bash application containerized using Docker and deployed to a Kubernetes cluster (Kind) with secure TLS communication using **NGINX Ingress** and **cert-manager**.

This project was completed as part of the **AccuKnox DevOps Trainee Practical Assessment**.

---

# Project Overview

Wisecow is a lightweight Bash-based web application that:

- Generates a random quote using `fortune`
- Displays it using `cowsay`
- Serves the response over HTTP using `netcat`

The application has been modernized with:

- Docker containerization
- Kubernetes deployment
- NGINX Ingress
- TLS using cert-manager
- GitHub Actions CI pipeline

---

# Project Architecture

```
                Git Push
                    │
                    ▼
           GitHub Actions (CI)
                    │
         Build Docker Image
                    │
                    ▼
            Docker Hub Registry
                    │
                    ▼
        Kubernetes Deployment
                    │
              ClusterIP Service
                    │
          NGINX Ingress Controller
                    │
          HTTPS (TLS Certificate)
                    │
            https://wisecow.local:8443
```

---

# Technology Stack

- Bash
- Docker
- Docker Hub
- Kubernetes
- Kind
- NGINX Ingress Controller
- cert-manager
- GitHub Actions

---

# Repository Structure

```
.
├── .github/
│   └── workflows/
│       └── ci-cd.yml
├── k8s/
│   ├── namespace.yml
│   ├── deployment.yml
│   ├── service.yml
│   ├── ingress.yml
│   ├── clusterissuer.yml
│   └── certificate.yml
├── Dockerfile
├── wisecow.sh
└── README.md
```

---

# Dockerization

Build the Docker image:

```bash
docker build -t rahul6364/wisecow:latest .
```

Run the container:

```bash
docker run -d \
  -p 4499:4499 \
  rahul6364/wisecow:latest
```

Access:

```
http://localhost:4499
```

---

# Kubernetes Deployment

## Create Kind Cluster

```bash
kind create cluster --name wisecow --config kind-config.yml
```

## Load Local Image (Optional)

If using a locally built image:

```bash
kind load docker-image wisecow:latest --name wisecow
```

If using Docker Hub, Kubernetes will pull the image automatically.

---

## Deploy Application

```bash
kubectl apply -f k8s/
```

Verify:

```bash
kubectl get all -n wisecow
```

---

# Ingress

Install NGINX Ingress Controller:

```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
```

Access:

```
http://wisecow.local:8081
```

---

# TLS Configuration

TLS is implemented using:

- cert-manager
- SelfSigned ClusterIssuer
- Kubernetes Certificate resource

Certificate Secret:

```
wisecow-tls
```

Secure Access:

```
https://wisecow.local:8443
```

> **Note**: Since this project uses a local Kind cluster, a self-signed certificate is used. Browsers will display a security warning, which is expected.

---

# GitHub Actions CI Pipeline

The repository includes a GitHub Actions workflow located at:
```
.github/workflows/ci-cd.yml
```

### Pipeline Stages
- **Checkout Repository**: Checks out the code to the runner.
- **Setup Docker Buildx**: Configures multi-platform building and caching.
- **Login to Docker Hub**: Authenticates securely using GitHub Secrets.
- **Build & Push Image**: Builds the Dockerfile and pushes it to Docker Hub as `rahul6364/wisecow:latest`.

### Workflow Triggers
- Push to `main` branch
- Manual trigger (`workflow_dispatch`)

---

# Required GitHub Secrets

| Secret | Description |
|---|---|
| `DOCKER_USERNAME` | Docker Hub Username |
| `DOCKER_PASSWORD` | Docker Hub Personal Access Token (PAT) / Password |

---

# Continuous Deployment (Challenge Goal)

The deployment pipeline includes an optional `deploy` job as a commented template to demonstrate Continuous Deployment (CD).

### Architectural Breakdown

#### 1. Why CI Works Immediately
The Continuous Integration (CI) job runs on public **GitHub-hosted runners**. Since Docker Hub has a public API endpoint, the runner has direct outbound internet access to authenticate, build, and push the image.

#### 2. Why CD is Commented Out for Local Kind Clusters
A **local Kind (Kubernetes in Docker) cluster** runs on a local workstation inside a private network, behind NAT and firewalls.
- Public GitHub Actions runners have no network route to connect to a local API server or SSH into your host.
- Therefore, a direct CD deploy job would fail due to network isolation.

#### 3. How to Enable CD in Production

To enable automatic deployment, choose one of the two approaches below:

##### Option A: Use a Self-Hosted GitHub Actions Runner (Recommended for Local Dev)
1. Set up a **Self-Hosted GitHub Actions Runner** on your local machine (or a local VM with access to your Kind cluster).
2. Configure the runner to join your GitHub repository runner pool.
3. In [.github/workflows/ci-cd.yml](file:///.github/workflows/ci-cd.yml), uncomment the `deploy` job and change the runner target:
   ```yaml
   runs-on: self-hosted
   ```
4. Since the runner executes inside your private network, it can interact directly with the local Kubernetes API.

##### Option B: Remote Kubernetes Server / Cloud Deployment
If your Kubernetes cluster is running on a cloud provider (e.g., EKS, GKE, AKS, or a VPS with a public endpoint):
1. Add the following secrets to GitHub:
   - `SSH_HOST`: IP address or domain of the remote server.
   - `SSH_USER`: Username to log in.
   - `SSH_PRIVATE_KEY`: Private SSH key for authentication.
2. Uncomment the `deploy` job in [.github/workflows/ci-cd.yml](file:///.github/workflows/ci-cd.yml).
3. The job will SSH into the target host, pull the latest image, restart the deployment, and monitor status.

---

# Kubernetes Resources

This deployment includes:

- Namespace
- Deployment
- Service
- Ingress
- ClusterIssuer
- Certificate

---

# Verification Commands

Pods:
```bash
kubectl get pods -n wisecow
```

Services:
```bash
kubectl get svc -n wisecow
```

Ingress:
```bash
kubectl get ingress -n wisecow
```

Certificate:
```bash
kubectl get certificate -n wisecow
```

---

# Screenshots

Add screenshots for:

- Docker Container Running
- Kubernetes Pods
- Kubernetes Service
- Ingress
- HTTPS Working
- GitHub Actions Success
- Docker Hub Repository

---

# Assessment Requirements Status

| Requirement | Status |
|------------|--------|
| Dockerfile | ✅ |
| Docker Image | ✅ |
| Kubernetes Deployment | ✅ |
| Kubernetes Service | ✅ |
| GitHub Actions CI | ✅ |
| Automatic Docker Push | ✅ |
| TLS Communication | ✅ |
| Continuous Deployment | ✅ (Template Included) |

---

# Author

Rahul K U

AccuKnox DevOps Trainee Assessment
