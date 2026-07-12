# 🐮 Wisecow – Containerization & Kubernetes Deployment

![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat-square&logo=docker&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=flat-square&logo=kubernetes&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=flat-square&logo=github-actions&logoColor=white)
![MIT License](https://img.shields.io/badge/License-MIT-green?style=flat-square)
![GitHub last commit](https://img.shields.io/github/last-commit/rahul6364/wisecow?style=flat-square)
![Docker Pulls](https://img.shields.io/docker/pulls/rahul6364/wisecow?style=flat-square)

---

## 📝 Project Overview

The **Wisecow** project represents the modernization and cloud-native migration of a legacy utility script. Wisecow is a Bash-based web application server that serves random quotes using the `fortune` command, processes them through `cowsay` for graphical representation, and listens for TCP/HTTP incoming requests using `netcat`.

In its original state, the application was dependent on local operating system binaries and lacked resiliency, security, routing, and deployment consistency. This project modernization implements containerization, advanced Kubernetes orchestration, automated secure TLS networking, and a full CI/CD GitOps workflow, creating an enterprise-grade cloud-native solution suitable for production.

---

## 🎯 Project Objectives

- **Containerization**: Standardize the application environment using Docker to build a secure, self-contained, and lightweight runtime environment.
- **Kubernetes Orchestration**: Implement a declarative deployment structure with namespaces, self-healing replicas, health checking, and strict resource limitations.
- **TLS Security Integration**: Encrypt all client-to-cluster network communication by routing requests through NGINX Ingress and dynamically provisioning SSL/TLS certificates via cert-manager.
- **Automation & CI/CD**: Design a robust workflow to automatically build, test, version, and deploy code changes directly to the local Kind Kubernetes cluster upon every commit to the main branch.
- **Local Sandbox Modeling**: Emulate standard cloud environments inside a local workstation utilizing Kind (Kubernetes in Docker) to validate high-availability configurations.

---

## ✨ Features

- **Docker Sandboxing**: Fully isolated runtime containing minimal dependencies, separating utility binaries from host nodes.
- **Replica Resiliency**: A 2-replica configuration guaranteeing zero application downtime during rolling updates.
- **Self-Healing Probes**: Liveness and readiness HTTP probes continuously monitoring port health.
- **Resource Constraints**: Defined CPU and Memory requests/limits to prevent resource starvation on cluster nodes.
- **Unified Routing**: Unified NGINX Ingress routing traffic on `wisecow.local`.
- **Dynamic Certificate Issuance**: cert-manager issuing certificates using a local `ClusterIssuer`.
- **Hybrid CI/CD Pipeline**: GitHub-hosted runner executes compilation and Docker pushes, while a local self-hosted runner performs secure target deployments inside the private network.
- **Dual-Tag Versioning**: Every Docker image built is tagged as both `latest` and with its unique Git Commit SHA to track changes and facilitate rollbacks.

---

## 📐 Architecture Diagram

```mermaid
graph TD
    Dev[Developer] -->|Git Push| GH[GitHub Repository]
    GH -->|Triggers Workflow| GHA[GitHub Actions CI/CD]
    
    subgraph "GitHub Cloud"
        GHA -->|Build & Push Image| DH[Docker Hub Registry]
    end
    
    subgraph "Local Environment / Private Network"
        GHA_Runner[GitHub Actions Self-hosted Runner] -->|Polls Work/Deploy| GHA
        GHA_Runner -->|kubectl set image| Kind[Kind Kubernetes Cluster]
        DH -->|Pulls Image| Kind
        
        subgraph "Kubernetes Cluster (wisecow namespace)"
            Kind --> Dep[Deployment: wisecow-app]
            Dep --> Svc[Service: wisecow-service]
            Ing[NGINX Ingress Controller] -->|Routes HTTPS Traffic| Svc
            CertMgr[cert-manager] -->|Issues SSL Certificate| Secret[TLS Secret: wisecow-tls]
            Secret --> Ing
        end
    end
    
    User[User] -->|HTTPS Requests via wisecow.local| Ing
```

---

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| **Bash** | Scripting logic representing the underlying application server. |
| **Docker** | Packaging application files and system dependencies into containerized runtimes. |
| **Docker Hub** | Artifact registry acting as the single source of truth for versioned images. |
| **GitHub Actions** | Orchestration engine executing builds and running tests. |
| **GitHub Self-hosted Runner** | Execution agent enabling secure deployment triggers inside a local private network. |
| **Kind** | Kubernetes engine simulating cloud environments using local Docker container nodes. |
| **Kubernetes** | Declares and maintains container replicas, resource configurations, and scheduling. |
| **kubectl** | CLI tool for interacting with the Kubernetes Cluster API. |
| **NGINX Ingress Controller** | Edge router acting as reverse proxy and load balancer. |
| **cert-manager** | X.509 certificate manager for managing, issuing, and renewing TLS keys. |
| **TLS** | Enforces transport layer security for secure user-to-application data transfers. |

---

## 📁 Repository Structure

```
.
├── .github/
│   └── workflows/
│       └── ci-cd.yml      # CI/CD GitHub Actions Workflow
├── k8s/
│   ├── certificate.yml    # cert-manager TLS Certificate Manifest
│   ├── clusterissuer.yml  # cert-manager Cluster-wide Issuer
│   ├── deployment.yml     # Wisecow Pod Deployment Definition
│   ├── ingress.yml        # NGINX Ingress Route Configuration
│   ├── namespace.yml      # Logical Namespace Boundary Definition
│   └── service.yml        # Internal ClusterIP Service Discovery
├── Dockerfile             # Multi-stage Containerization Recipe
├── LICENSE                # Open-source License Document
├── README.md              # Project Documentation
├── kind-config.yml        # Kind Multi-node/Ingress Port Config File
└── wisecow.sh             # Wisecow Web Server script
```

---

## 📋 Prerequisites

To run this application, ensure the following tools are installed on your workstation:
- **Docker Desktop / Engine**: Containerization runtime.
- **Kind (Kubernetes in Docker)**: Runs local Kubernetes nodes inside Docker.
- **kubectl**: Kubernetes CLI tool to control cluster configuration.
- **Git**: Version control.
- **WSL 2** (Required for Windows users to support Kind and native Linux network features).

---

## 🚀 Running the Application

### Method 1: Run Locally (Bare-Metal)
To run the server script directly on your local environment:
```bash
# Install dependencies
sudo apt-get update && sudo apt-get install fortune-mod cowsay netcat-openbsd -y

# Configure execution permissions
chmod +x wisecow.sh

# Run application
./wisecow.sh
```
Access the service endpoint in a terminal window at `http://localhost:4499`.

---

### Method 2: Run with Docker
Build the docker image and run it inside a container:
```bash
# Build the Docker image
docker build -t rahul6364/wisecow:latest .

# Run the container in detached mode exposing port 4499
docker run -d -p 4499:4499 --name wisecow-app rahul6364/wisecow:latest
```
Access the running server locally at `http://localhost:4499`.

---

### Method 3: Run on Kubernetes
Deploy the application onto a local Kind Kubernetes cluster.

#### 1. Cluster Configuration (kind-config.yml)
The cluster configuration file [kind-config.yml](file:///c:/cloudOps/wisecow/wisecow/kind-config.yml) is used to bootstrap the local Kind nodes.
- **Port Mapping**: Maps NGINX Ingress container port `80` (HTTP) and `443` (HTTPS) to host ports `8081` and `8443`.
- **Why Port 8081 & 8443?**: Standard ports `80` and `443` on the host machine were already occupied by another active local cluster. Using `8081` and `8443` avoids conflicts while allowing ingress traffic ingestion.

#### 2. Detailed Step-by-Step Deployment Guide

1. **Create the Kind cluster**:
   ```bash
   kind create cluster --name wisecow --config kind-config.yml
   ```

2. **Install the NGINX Ingress Controller**:
   ```bash
   kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
   ```

3. **Wait for the Ingress Controller to become Ready**:
   ```bash
   kubectl wait --namespace ingress-nginx \
     --for=condition=ready pod \
     --selector=app.kubernetes.io/component=controller \
     --timeout=90s
   ```

4. **Install cert-manager**:
   ```bash
   kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.3/cert-manager.yaml
   ```

5. **Wait for cert-manager deployments to complete**:
   ```bash
   kubectl wait --namespace cert-manager \
     --for=condition=available deployment/cert-manager \
     --timeout=90s
   kubectl wait --namespace cert-manager \
     --for=condition=available deployment/cert-manager-cainjector \
     --timeout=90s
   kubectl wait --namespace cert-manager \
     --for=condition=available deployment/cert-manager-webhook \
     --timeout=90s
   ```

6. **Apply the Kubernetes manifests in the correct dependency order**:
   ```bash
   # Create logical namespace boundaries
   kubectl apply -f k8s/namespace.yml

   # Deploy the Wisecow pods
   kubectl apply -f k8s/deployment.yml

   # Expose the application internally
   kubectl apply -f k8s/service.yml

   # Configure cert-manager cluster issuer
   kubectl apply -f k8s/clusterissuer.yml

   # Request self-signed SSL/TLS certificate
   kubectl apply -f k8s/certificate.yml

   # Establish HTTP/HTTPS ingress routing rules
   kubectl apply -f k8s/ingress.yml
   ```

---

## 🌐 Configure Local DNS Resolution

Because `wisecow.local` is not a publicly registered domain, you must configure your local hosts file to map `wisecow.local` to your local loopback address (`127.0.0.1`). This allows your web browser to resolve the domain address properly.

### Windows (Administrator Shell)
Update the file `C:\Windows\System32\drivers\etc\hosts` by appending the following line:
```hosts
127.0.0.1    wisecow.local
```

### Linux / WSL (Sudo Privileges)
Update the file `/etc/hosts` by appending the following line:
```bash
echo "127.0.0.1    wisecow.local" | sudo tee -a /etc/hosts
```

---

## 🔀 Configure Port Mapping and HTTPS Access

The network ingress topology is configured as follows:
- **Internal Cluster Routing**: Inside the Kubernetes cluster, NGINX Ingress listens on standard ports `80` and `443`.
- **Host Port Forwarding**: The [kind-config.yml](file:///c:/cloudOps/wisecow/wisecow/kind-config.yml) maps these internal container ports directly to host ports `8081` and `8443`.
- **Target Connection URLs**: Consequently, to access the Wisecow application from your host web browser, you must specify the mapped host ports:
  - **HTTP Endpoint**: `http://wisecow.local:8081`
  - **HTTPS Endpoint**: `https://wisecow.local:8443`
  *(Navigating to ports 80/443 directly will result in a connection error).*

---

## 🐳 Dockerization

The container configuration is defined in the [Dockerfile](file:///c:/cloudOps/wisecow/wisecow/Dockerfile) file:
- **Base Image**: Uses `ubuntu:22.04` for compatibility with the required networking binaries.
- **Package Installation**: Installs `fortune-mod`, `cowsay`, and `netcat-openbsd` while cleaning up cache files to reduce overall layer size.
- **Runtime Environment**: Adds `/usr/games` to the container `PATH` so `cowsay` and `fortune` can be resolved globally.
- **Entrypoint**: Sets permissions on `wisecow.sh` and runs it with Bash.

### Build and Run Commands:
```bash
# Build with tags
docker build -t rahul6364/wisecow:latest .

# Verify image creation
docker images | grep wisecow

# Spin up container
docker run -d -p 4499:4499 --name wisecow-server rahul6364/wisecow:latest
```

---

## ☸️ Kubernetes Deployment

Each file inside the [k8s/](file:///c:/cloudOps/wisecow/wisecow/k8s) directory defines a specific component:

### 1. `namespace.yml`
Creates the logical boundary `wisecow` within the cluster.
- **Why it exists**: Isolates the Wisecow application workloads from system namespaces, preventing naming collisions, enabling scope-based access controls, and allowing granular namespace teardowns.

### 2. `deployment.yml`
Defines the replication controller, health checks, and system requirements.
- **Why it exists**: 
  - Runs **2 replicas** for high availability, ensuring that if one pod fails or restarts, the application remains reachable.
  - Configures **resource requests and limits** (CPU: 100m–250m, Memory: 128Mi–256Mi) to prevent any container from hogging cluster node memory.
  - Implements **Liveness and Readiness Probes** pointing to the HTTP server port (`4499`) to auto-restart frozen containers and prevent the traffic router from targeting uninitialized pods.

### 3. `service.yml`
Exposes the pods internally using a `ClusterIP` configuration.
- **Why it exists**: Provides a stable internal IP address and DNS name (`wisecow-service.wisecow.svc.cluster.local`) targeting the active pod replicas. Pod IPs change dynamically when pods are recreated, and the Service abstracts this away.

### 4. `ingress.yml`
The external network traffic router.
- **Why it exists**: Connects the cluster to the outside world. It instructs the NGINX Ingress controller to route HTTP/HTTPS requests targeting `wisecow.local` to the internal Service port. It also links the TLS certificate configuration to enable SSL/TLS termination at the boundary.

### 5. `clusterissuer.yml`
The cert-manager ClusterIssuer resource.
- **Why it exists**: Defines a certificate-issuing authority at the cluster level. It uses a self-signed format to generate encryption keys for the cert-manager component.

### 6. `certificate.yml`
Requests a certificate for the host `wisecow.local`.
- **Why it exists**: Declares the TLS domain rules. cert-manager processes this definition, coordinates with the `ClusterIssuer` to create certificates, and automatically updates the Kubernetes Secret `wisecow-tls` with the dynamic public/private keys.

---

## 🔒 TLS Configuration

Transport Layer Security (TLS) is managed dynamically by cert-manager to encrypt network data in transit:

### Complete Traffic Flow
```
[ Browser ]
    │
    ▼ (HTTPS Request to https://wisecow.local:8443)
[ Host Port 8443 ]
    │
    ▼ (Kind Port Mapping)
[ NGINX Ingress Controller (Port 443) ]  <─── Authenticates using Secret: wisecow-tls
    │
    ▼ (Decrypted HTTP traffic forwarded internally)
[ Service: wisecow-service (Port 80) ]
    │
    ▼ (Load balanced request target)
[ Pod: wisecow-app (Port 4499) ]
```

### Certificate Provisioning Lifecycle
1. **ClusterIssuer Configuration**: Defines the CA engine type.
2. **Certificate Registration**: The Certificate resource defines the domain metadata (`wisecow.local`) and references the Issuer.
3. **Secret Generation**: **cert-manager** creates the Secret from the Certificate resource using the ClusterIssuer.
4. **Ingress Decryption**: The NGINX Ingress Controller consumes the `wisecow-tls` secret to establish the HTTPS handshake and decrypt incoming transit requests.

> [!WARNING]
> Because this deployment uses a local `ClusterIssuer` generating **Self-Signed Certificates**, your web browser will show a warning flag (`Not Secure - Invalid Certificate Authority`). This is normal for local developer testing. The communication channel remains fully encrypted.

---

## 🔄 GitHub Actions CI/CD

The workflow in [.github/workflows/ci-cd.yml](file:///c:/cloudOps/wisecow/wisecow/.github/workflows/ci-cd.yml) automates testing, packaging, and deployments.

### Workflow Process Diagram
```mermaid
graph TD
    A[Code Push to main] --> B[Start CI Job on GitHub runner]
    B --> C[Checkout Repository]
    C --> D[Setup Docker Buildx]
    D --> E[Login to Docker Hub]
    E --> F[Build and Push Docker Image]
    F -->|latest & Git SHA tags| G[Trigger CD Job on Self-hosted Runner]
    G --> H[Checkout Code locally]
    H --> I[Verify Kubernetes Context]
    I --> J[Set Image on Deployment <br> kubectl set image --record]
    J --> K[Wait for Rollout <br> kubectl rollout status]
    K --> L[Validate Deployment Health]
```

### 1. The Build Job (Continuous Integration)
Runs on `ubuntu-latest` (GitHub runner) to package the application:
* **Checkout**: Downloads the source repository code.
* **Buildx Setup**: Configures Docker Buildx to enable layer caching.
* **Registry Login**: Authenticates against Docker Hub using secrets.
* **Build and Push**: Generates the Docker image using the Dockerfile and pushes it with two tags:
  - `rahul6364/wisecow:latest`
  - `rahul6364/wisecow:<git-commit-sha>` (allowing rollbacks).

### 2. The Deploy Job (Continuous Deployment)
Runs on a `self-hosted` runner situated in the private local network where the Kind cluster is located:
* **Context Verification**: Confirms contact with the local Kind cluster.
* **Rollout Update**: Runs the update command:
  ```bash
  kubectl set image deployment/wisecow-app wisecow-app=rahul6364/wisecow:${{ github.sha }} -n wisecow --record
  ```
* **Rollout Validation**: Uses `kubectl rollout status` to check deployment status, rolling back the update automatically if health checks fail.
* **System Logging**: Outputs the deployment configuration for verification.

---

## 🔑 GitHub Secrets

Configure the following secrets in your GitHub repository (**Settings > Secrets and variables > Actions**):

| Secret Name | Purpose |
|---|---|
| `DOCKER_USERNAME` | The Docker Hub username credentials required to authenticate push requests. |
| `DOCKER_PASSWORD` | The Docker Hub Personal Access Token (PAT) used as the secure authentication secret instead of your account password. |

---

## 🔍 Verification

Execute the following verification commands to validate cluster configuration and workload health:

### 1. Verify Active Nodes
Confirm that the Kind control-plane and worker nodes are online and running:
```bash
kubectl get nodes
```
*Expected Output*: The status of the node (e.g. `wisecow-control-plane`) should be `Ready`.

### 2. Verify Namespace Workloads
Verify that the services, pods, and deployments are online inside the isolated boundary:
```bash
kubectl get all -n wisecow
```
*Expected Output*: The pods should show a status of `Running` with readiness marked as `1/1` (and `2` active replicas total).

### 3. Verify Ingress Routing Configuration
Inspect ingress path mappings and TLS endpoints:
```bash
kubectl get ingress -n wisecow
```
*Expected Output*: Shows the host `wisecow.local` mapped to ports `80` and `443`, with the certificate secret configuration listed.

### 4. Check TLS Certificate State
Confirm that cert-manager has issued the certificate secrets successfully:
```bash
kubectl get certificate -n wisecow
```
*Expected Output*: Displays the certificate name `wisecow-tls` with a `READY` status showing `True`.

### 5. Verify NGINX Ingress Controller Service
Check the status of the ingress controller service exposing ports to the host network:
```bash
kubectl get svc -n ingress-nginx
```
*Expected Output*: The service `ingress-nginx-controller` is active, showing ports `80:30080/TCP` and `443:30443/TCP`.


---

## 📸 Screenshots

### GitHub Actions Pipeline

![GitHub Actions Success](screenshots/github-actions-success.png)

> Successful CI/CD workflow building, pushing, and deploying the application.

---

### Docker Hub Image

![Docker Hub](screenshots/dockerhub-image.png)

> Docker image published automatically with both `latest` and immutable Git SHA tags.

---

### Kubernetes Deployment

![Kubernetes Resources](screenshots/kubectl-get-all.png)

> Shows the Deployment, ReplicaSet, Pods, and Service running successfully.

---

### Ingress & TLS

![Ingress and TLS](screenshots/ingress-tls.png)

> Ingress configured with NGINX and TLS certificate issued by cert-manager.

---

### HTTPS Access

![HTTPS Browser](screenshots/browser-https.png)

> Wisecow application securely accessible over HTTPS.

---

### Continuous Deployment

![Deployment Success](screenshots/deployment-success.png)

> GitHub Actions automatically updated the Kubernetes Deployment using the latest Docker image.

---

## 📊 Assessment Requirement Checklist

| Requirement | Description | Status |
|:---|:---|:---:|
| **Dockerization** | Write Dockerfile, build application environment and package resources | ✅ |
| **Kubernetes Deployment** | Deploy workload configurations, configuring multi-replicas | ✅ |
| **Service** | Configure ClusterIP configuration for internal discovery | ✅ |
| **Ingress** | NGINX routing maps external endpoints to internal services | ✅ |
| **GitHub Actions CI** | Automate code pulls, Docker logins, builds, and pushes | ✅ |
| **Continuous Deployment** | Update deployment configurations automatically using Git SHA | ✅ |
| **TLS** | Dynamic secure certificate creation using cert-manager | ✅ |
| **Docker Hub** | Store versioned registry images with latest & Git SHA tags | ✅ |
| **Self-hosted Runner** | runner executing pipeline actions inside local networks | ✅ |

---

## 💡 Challenges Faced

During the implementation of the project, several network isolation and configuration issues were encountered and resolved:

### 1. Local Kind Cluster Port Mapping
- **Challenge**: Standard Ingress controller resources cannot route traffic from your physical host machine directly into containers inside Kind, since Kind runs nodes as Docker containers.
- **Resolution**: Configured `kind-config.yml` using `extraPortMappings` to forward ports `80` and `443` from the workstation host directly into the Kind control-plane container nodes.

### 2. DNS Resolution for `wisecow.local`
- **Challenge**: Using ingress rules pointing to `wisecow.local` fails to load in browsers because the local machine does not recognize this custom domain name.
- **Resolution**: Updated the local system `hosts` file (`C:\Windows\System32\drivers\etc\hosts` on Windows/WSL or `/etc/hosts` on Linux) to resolve `wisecow.local` directly to local loopback loop:
  ```
  127.0.0.1 wisecow.local
  ```

### 3. cert-manager Self-signed CA Trust
- **Challenge**: Local self-signed certificates generate certificate warning exceptions in browsers.
- **Resolution**: Kept CA self-signed for local sandbox testing, documenting the warning behavior, and planned Let's Encrypt integration via HTTP-01 challenges for production environments.

### 4. Self-hosted runner Security Context
- **Challenge**: GitHub-hosted runners have no direct routes to access the local Kind cluster api server inside a private network, blocking the CD pipeline job.
- **Resolution**: Set up a GitHub self-hosted runner package running inside the local workstation. The runner establishes outbound connections to GitHub to process tasks, and then runs local commands targeting Kind without requiring public firewall inbound modifications.

### 5. Windows vs WSL 2 Networking
- **Challenge**: Networking differences between Windows and WSL 2 often break localhost communication bindings.
- **Resolution**: Confirmed docker-desktop integration configurations are set up to share the network stack, letting both systems access `localhost` resources seamlessly.

---

## 🚀 Future Improvements

To transition this architecture to an enterprise production environment:
1. **Helm Packaging**: Convert the raw manifests inside [k8s/](file:///c:/cloudOps/wisecow/wisecow/k8s) to a Helm chart to enable versioned, templated releases.
2. **GitOps Engine**: Install **Argo CD** to sync changes to the cluster automatically, replacing manual `kubectl` actions.
3. **Observability Integration**: Set up **Prometheus** operator along with **Grafana** dashboards to monitor pod resources, network rates, and request count history.
4. **Horizontal Pod Autoscaling (HPA)**: Configure auto-scaling rules based on CPU utilization to scale pod counts under load.
5. **Let's Encrypt CA**: Use cert-manager to challenge real domain name registrations using Let's Encrypt certificates to avoid browser warnings.
6. **Production Kubernetes**: Migrate the workloads from Kind to a cloud Kubernetes cluster (e.g., EKS/GKE).

---

## 🌐 Application Endpoints

Once the deployment guide is fully executed, the application will be accessible via these URLs:

| Protocol | URL | Target Port (Host) | Description |
|---|---|---|---|
| **HTTP** | [http://wisecow.local:8081](http://wisecow.local:8081) | `8081` | Direct HTTP access through Ingress port mappings. |
| **HTTPS** | [https://wisecow.local:8443](https://wisecow.local:8443) | `8443` | Encrypted HTTPS access using TLS certificates. |

> [!NOTE]
> When accessing the HTTPS link in your browser, a security warning will appear because a self-signed certificate is used for local development. You can safely select "Advanced" and proceed to the site.

---

## 👤 Author

**Rahul K U**
- *B.E. Computer Science Engineering*
- *Specialization*: DevOps | Cloud Infrastructure | Kubernetes | Automation
- [GitHub Profile](https://github.com/rahul6364)
