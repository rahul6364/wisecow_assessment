# 🐮 Wisecow – Containerization & Kubernetes Deployment

[![Docker](https://img.shields.io/badge/docker-%230db7ed.svg?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![Kubernetes](https://img.shields.io/badge/kubernetes-%23326ce5.svg?style=for-the-badge&logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![GitHub Actions](https://img.shields.io/badge/github%20actions-%232088FF.svg?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![License](https://img.shields.io/badge/license-MIT-green.svg?style=for-the-badge)](file:///c:/cloudOps/wisecow/wisecow/LICENSE)

This repository contains the containerized implementation of the **Wisecow** Bash application, deployed onto a local Kubernetes (Kind) cluster. The deployment features full secure TLS communication using an NGINX Ingress Controller and cert-manager, automated using a robust GitHub Actions CI/CD pipeline integrated with a self-hosted runner.

---

## 📖 Project Overview

**Wisecow** is a lightweight Bash-based utility web server that generates a random quote using the `fortune` program, pipes it through `cowsay` for a graphical presentation in the terminal, and serves it over HTTP using `netcat`. 

The primary goal of this project was to modernize this legacy utility and transform it into a containerized, resilient, and enterprise-grade cloud-native application, adhering to modern DevOps engineering best practices.

### Key Implementations
- **Containerization**: Sandboxing the Bash script into a secure, minimal Ubuntu-based Docker image.
- **Orchestration & Routing**: Deploying the container within a local Kubernetes cluster, managed via Namespace boundaries, replicas, and secure ingress traffic routing.
- **Automated TLS Encryption**: Generating self-signed certificates dynamically using cert-manager to encrypt transit traffic.
- **Automated CI/CD**: A complete build-and-deploy pipeline using GitHub Actions, pushing dual tags (`latest` and Git SHA) to Docker Hub and triggering zero-downtime updates via a self-hosted runner.

---

## 📐 Architecture Diagram

The architecture below illustrates the end-to-end flow from code changes made by the developer to user traffic traversing the TLS-enabled ingress path inside the Kubernetes cluster:

```mermaid
graph TD
    Dev[Developer] -->|Git Push| GH[GitHub Repository]
    GH -->|Triggers Workflow| GHA[GitHub Actions CI/CD]
    
    subgraph GitHub Cloud
        GHA -->|Build & Push Image| DH[Docker Hub Registry]
    end
    
    subgraph Local / Private Network
        GHA_Runner[GitHub Actions Self-hosted Runner] -->|Polls Jobs| GHA
        GHA_Runner -->|kubectl set image| Kind[Kind Kubernetes Cluster]
        DH -->|Pulls Image| Kind
        
        subgraph Kubernetes Cluster (wisecow namespace)
            Kind --> Dep[Deployment: wisecow-app]
            Dep --> Svc[Service: wisecow-service]
            Ing[NGINX Ingress Controller] -->|Routes HTTPS| Svc
            CertMgr[cert-manager] -->|Issues Cert| Secret[TLS Secret: wisecow-tls]
            Secret --> Ing
        end
    end
    
    User[User] -->|HTTPS Requests| Ing
```

---

## ✨ Features

- **Robust Containerization**: Minimal image footprints, clean cleanup commands, and security context compliance.
- **Resilient Kubernetes Setup**: Multi-replica deployments with auto-healing (liveness and readiness probes configured).
- **Ingress Traffic Routing**: NGINX Ingress Controller handles path-based routing externally, decoupling routing configurations from application code.
- **Dynamic TLS Certificate Provisioning**: Automatic certificate creation and rotation handling by `cert-manager`.
- **Zero-Downtime CI/CD Pipeline**: Safe deployment updates using `kubectl rollout status` verification steps.
- **Image Versioning Strategy**: Dual-tagging of Docker images using the immutable Git Commit SHA (to allow rollbacks) and the mutable `latest` tag (for convenience).

---

## 🛠️ Technology Stack

| Technology | Category | Description |
|---|---|---|
| **Bash** | Programming | Logic script for running the application web server. |
| **Docker** | Containerization | Builds sandbox application container image. |
| **Docker Hub** | Registry | Hosts versioned Docker images (`latest` and Git SHA tags). |
| **Kubernetes** | Orchestration | Manages application lifecycle, scaling, and container scheduling. |
| **Kind** | Local Cluster | Node engine executing Kubernetes inside Docker container nodes. |
| **NGINX Ingress** | Traffic Routing | Directs external network requests to internal services. |
| **cert-manager** | Certificate Management | Automated issuance and configuration of TLS certificates. |
| **GitHub Actions** | CI/CD Engine | Builds pipelines and triggers workflows automatically. |
| **Self-hosted Runner** | CD Execution | Safely bridges GitHub actions with Kind API within local firewalls. |

---

## 📋 Prerequisites

To run this project locally, ensure you have the following installed:
* **Git**: To clone and manage repositories.
* **Docker Desktop** (or Docker Engine on Linux): Container runtime.
* **WSL 2** (Required for Windows users to support Kind and Linux shells natively).
* **Kind (Kubernetes in Docker)**: Kubernetes cluster provisioner.
* **kubectl**: The Kubernetes command-line interface tool.

---

## 🚀 Running the Application

### Method 1: Run Locally (Bare-Metal)
Install system dependencies and run the script directly:

```bash
# Ubuntu/Debian dependencies
sudo apt-get update && sudo apt-get install fortune-mod cowsay netcat-openbsd -y

# Configure executable permissions and run the script
chmod +x wisecow.sh
./wisecow.sh
```
Access the application at `http://localhost:4499`.

---

### Method 2: Run with Docker
Build the container image and execute it locally:

```bash
# Build the Docker image
docker build -t rahul6364/wisecow:latest .

# Run the container
docker run -d -p 4499:4499 --name wisecow-container rahul6364/wisecow:latest
```
Access the application at `http://localhost:4499`.

---

### Method 3: Run on Kubernetes
Deploy the application and dependencies to your local Kind cluster:

```bash
# 1. Create the Kind cluster
kind create cluster --name wisecow --config kind-config.yml

# 2. Deploy all Kubernetes manifests
kubectl apply -f k8s/
```

---

## ☸️ Kubernetes Deployment

The application is deployed across several logical components under the `wisecow` namespace to isolate resource management:

> [!NOTE]
> All resources are defined inside the directory [k8s/](file:///c:/cloudOps/wisecow/wisecow/k8s) and are applied in a single command using `kubectl apply -f k8s/`.

### 1. Namespace
Creates an isolated boundary `wisecow` to run all project workloads:
```bash
kubectl apply -f k8s/namespace.yml
```

### 2. Deployment
Defines the state of the application container, configuring resources (CPU/Memory requests and limits), readiness/liveness health checks, and running `2` replicas for high availability:
```bash
kubectl apply -f k8s/deployment.yml
```

### 3. Service
Exposes the Deployment internally as a ClusterIP Service to enable discovery:
```bash
kubectl apply -f k8s/service.yml
```

### 4. Ingress
Maps outside traffic hitting host `wisecow.local` to the internal Service:
```bash
kubectl apply -f k8s/ingress.yml
```

### 5. ClusterIssuer
Configures cert-manager to generate self-signed certificates:
```bash
kubectl apply -f k8s/clusterissuer.yml
```

### 6. Certificate
Generates a secret `wisecow-tls` containing the public and private key certificate files to enable TLS:
```bash
kubectl apply -f k8s/certificate.yml
```

---

## 🔒 TLS Configuration

Secure communications (HTTPS) are managed inside the cluster via **cert-manager**:

1. **Self-Signed ClusterIssuer**: Defines the certificate signing authority that handles authentication requests.
2. **Certificate Resource**: Instructs cert-manager to generate a certificate matching DNS name `wisecow.local` using the self-signed issuer.
3. **Ingress Association**: The Ingress routes HTTPS traffic on port `8443` and references the `wisecow-tls` secret to establish the secure session.

> [!WARNING]
> Since this is a local Kind cluster environment, a self-signed Root CA is used. Browsers will display a security warning (e.g., `NET::ERR_CERT_AUTHORITY_INVALID`) when navigating to `https://wisecow.local:8443`. This is expected behavior and can be bypassed for testing.

---

## 🔄 CI/CD Pipeline

The repository integrates a full automation pipeline implemented in [.github/workflows/ci-cd.yml](file:///c:/cloudOps/wisecow/wisecow/.github/workflows/ci-cd.yml).

### Workflow Job Structure
```mermaid
graph LR
    subgraph CI Job (Ubuntu Runner)
        Checkout[Checkout Repository] --> SetupBuildx[Setup Docker Buildx]
        SetupBuildx --> LoginDH[Login to Docker Hub]
        LoginDH --> BuildPush[Build & Push Image <br> latest & Git SHA tags]
    end
    subgraph CD Job (Self-hosted Runner)
        BuildPush -->|Needs Build| CheckoutCD[Checkout Repository]
        CheckoutCD --> VerifyK8s[Verify Kubernetes Context]
        VerifyK8s --> SetImage[Update Deployment Image <br> kubectl set image]
        SetImage --> RolloutStatus[Wait for Rollout <br> kubectl rollout status]
        RolloutStatus --> VerifyDeploy[Verify Pods & Services]
    end
```

#### Job 1: `build` (Continuous Integration)
- **Environment**: GitHub-hosted runner (`ubuntu-latest`).
- **Function**: Checks out the code, configures Buildx, logs into Docker Hub using secrets, and pushes the build using dual tags:
  - `rahul6364/wisecow:latest` (latest release reference).
  - `rahul6364/wisecow:<git-commit-sha>` (immutable reference).

#### Job 2: `deploy` (Continuous Deployment)
- **Environment**: Self-hosted runner (executes inside the local network where Kind resides).
- **Function**: Automatically updates the running Kubernetes cluster using the target build:
  - Updates the container image using `kubectl set image`.
  - Verifies the state of the deployment rollouts using `kubectl rollout status`.
  - Validates network endpoint configurations.

---

## 🔑 GitHub Secrets

Add these secrets to your repository at **Settings > Secrets and variables > Actions** to authenticate the workflow:

| Secret Name | Description | Example / Format |
|---|---|---|
| `DOCKER_USERNAME` | Docker Hub username credentials | `rahul6364` |
| `DOCKER_PASSWORD` | Docker Hub access token (recommended) or password | `dckr_pat_...` |

---

## 🔍 Verification

Execute the following verification suite to inspect the health of the application components:

Check resources under the `wisecow` namespace:
```bash
kubectl get all -n wisecow
```

Verify the ingress routing rules:
```bash
kubectl get ingress -n wisecow
```

Confirm that the TLS Certificate has been successfully issued:
```bash
kubectl get certificate -n wisecow
```

Inspect logs on running pods:
```bash
kubectl get pods -n wisecow
```

---

## 📸 Screenshots

*Below are placeholder regions to insert visual evidence of the successful deployment steps:*

- **Architecture Diagram**: `[Placeholder: Insert Architecture diagram rendering]`
- **Docker Build logs**: `[Placeholder: Insert shell logs of docker build -t command]`
- **Docker Hub Repository**: `[Placeholder: Insert screenshot of rahul6364/wisecow tags page]`
- **GitHub Actions Execution**: `[Placeholder: Insert screenshot of green CI/CD actions log]`
- **Kubernetes Pods Health**: `[Placeholder: Insert shell output showing Running pods]`
- **Kubernetes Services Exposing Port**: `[Placeholder: Insert shell output showing wisecow-service]`
- **Ingress Route Configuration**: `[Placeholder: Insert ingress details output]`
- **TLS HTTPS Access in Browser**: `[Placeholder: Insert browser rendering showing https://wisecow.local:8443]`

---

## 📁 Project Structure

```
.
├── .github/
│   └── workflows/
│       └── ci-cd.yml
├── k8s/
│   ├── certificate.yml
│   ├── clusterissuer.yml
│   ├── deployment.yml
│   ├── ingress.yml
│   ├── namespace.yml
│   └── service.yml
├── Dockerfile
├── LICENSE
├── README.md
├── kind-config.yml
└── wisecow.sh
```

---

## 📊 Assessment Requirements Checklist

| Requirement | Description | Status |
|:---|:---|:---:|
| **Dockerfile** | Containerization of the Wisecow application | ✅ |
| **Kubernetes Deployment** | Multi-replica Deployment definition | ✅ |
| **Service** | Externalized internal routing configuration | ✅ |
| **Ingress** | Ingress rule targeting wisecow.local host | ✅ |
| **TLS** | Provisioned SSL/TLS keys using cert-manager | ✅ |
| **GitHub Actions CI** | Push build automatically to Docker Hub registry | ✅ |
| **Continuous Deployment** | Integrated CD deployments on self-hosted runner | ✅ |

---

## 🚀 Future Improvements

To transition this architecture to an enterprise production environment:
1. **Helm Charts**: Package manifests as Helm charts to streamline configuration management across environments.
2. **GitOps Engine**: Integrate **Argo CD** or Flux CD to deploy declaratively, avoiding manual CLI updates.
3. **Observability**: Install **Prometheus** and **Grafana** for monitoring cluster and application health.
4. **Horizontal Pod Autoscaling (HPA)**: Set up replica autoscaling dynamically based on CPU/Memory load.
5. **Production TLS Certificates**: Configure Let's Encrypt integration via DNS-01 or HTTP-01 challenges to resolve browser warning flags.

---

## 👤 Author

**Rahul K U**
*B.E. Computer Science Engineering*
*Specialization: DevOps | Cloud Engineering | Kubernetes | CI/CD*
*Portfolio / Assessment Submission*
