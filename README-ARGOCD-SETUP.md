# ArgoCD Nginx Deployment

A complete setup for building, pushing, and deploying an nginx server with a custom HTML page using Docker and ArgoCD.

## Project Structure

```
.
├── index.html              # Static HTML file served by nginx
├── Dockerfile              # Docker image definition
├── main.go                 # CDK8s manifest definition (Go)
├── cdk8s.yaml              # CDK8s configuration
├── argocd-app.yaml         # ArgoCD Application manifest
├── build-and-push.sh       # Build and push automation script
└── dist/                   # Generated Kubernetes manifests (from cdk8s synth)
```

## Prerequisites

- Docker installed and running
- Go 1.19+ installed
- kubectl configured with a Kubernetes cluster
- ArgoCD installed on your cluster
- DockerHub account
- Git repository for manifests (recommended)

## Quick Start

### 1. Build and Push Docker Image

**Option A: Using the automation script (recommended)**
```bash
chmod +x build-and-push.sh
./build-and-push.sh
```

**Option B: Manual steps**
```bash
# Build the Docker image
docker build -t nilspolek/testing-argo:latest .

# Login to DockerHub
docker login

# Push to DockerHub
docker push nilspolek/testing-argo:latest

# Generate Kubernetes manifests
go run . # or: cdk8s synth
```

### 2. Deploy with ArgoCD

Before deploying with ArgoCD, you need to push your manifests to a Git repository:

```bash
# Add your repo and push (if not already done)
git add .
git commit -m "Add nginx app with ArgoCD config"
git push origin main

# Update the argocd-app.yaml with your repo URL, then deploy:
kubectl apply -f argocd-app.yaml
```

**Note:** Update the `repoURL` in `argocd-app.yaml` with your actual Git repository URL.

### 3. Verify Deployment

```bash
# Check ArgoCD Application status
kubectl get applications -n argocd
kubectl describe application testing-argo-app -n argocd

# Check pods
kubectl get pods -l app=my-app

# Port-forward to access the service
kubectl port-forward svc/<service-name> 8080:80
# Then open: http://localhost:8080
```

## Customization

### Change the Docker Image Name
Edit these files:
1. `main.go` - Update the `Image` field in the Container spec
2. `argocd-app.yaml` - Update if you want to reference it differently

### Change the HTML Content
Edit `index.html` - The Dockerfile copies this file into the nginx container

### Change Deployment Replicas
Edit `main.go` - Modify the `Replicas` field in the DeploymentSpec

## How It Works

1. **HTML File** - `index.html` contains the web page to serve
2. **Docker Image** - `Dockerfile` creates a lightweight nginx:alpine image with your HTML
3. **Kubernetes Manifest** - `main.go` uses CDK8s to generate a Kubernetes Deployment
4. **ArgoCD** - `argocd-app.yaml` tells ArgoCD to sync manifests from your Git repo to the cluster

## Troubleshooting

**Docker build fails:**
```bash
docker build --no-cache -t nilspolek/testing-argo:latest .
```

**Can't push to DockerHub:**
```bash
docker login  # Re-authenticate
docker push nilspolek/testing-argo:latest
```

**ArgoCD not syncing:**
- Verify the repo URL is correct and accessible
- Check ArgoCD credentials for your repository
- View logs: `kubectl logs -n argocd deploy/argocd-application-controller`

**Pods not running:**
```bash
kubectl describe pod <pod-name>
kubectl logs <pod-name>
```

## Next Steps

1. Modify `index.html` with your own content
2. Update Docker image name/tag as needed
3. Set up a Git repository for your manifests
4. Configure ArgoCD to auto-sync from your repository
5. Implement CI/CD pipeline to automate builds on push
