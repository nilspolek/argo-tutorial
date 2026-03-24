#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

DOCKER_USERNAME="nilspolek"
IMAGE_NAME="testing-argo"
IMAGE_TAG="latest"
FULL_IMAGE="$DOCKER_USERNAME/$IMAGE_NAME:$IMAGE_TAG"

echo -e "${YELLOW}Build & Push Script for ArgoCD Deploy${NC}"
echo "=========================================="

# Step 1: Build the Docker image
echo -e "${YELLOW}Step 1: Building Docker image...${NC}"
docker build -t "$FULL_IMAGE" .
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Image built successfully!${NC}"
else
    echo -e "${RED}✗ Build failed!${NC}"
    exit 1
fi

# Step 2: Login to DockerHub
echo -e "${YELLOW}Step 2: Logging in to DockerHub...${NC}"
docker login
if [ $? -ne 0 ]; then
    echo -e "${RED}✗ DockerHub login failed!${NC}"
    exit 1
fi

# Step 3: Push to DockerHub
echo -e "${YELLOW}Step 3: Pushing image to DockerHub...${NC}"
docker push "$FULL_IMAGE"
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Image pushed successfully!${NC}"
    echo -e "${GREEN}✓ Image available at: $FULL_IMAGE${NC}"
else
    echo -e "${RED}✗ Push failed!${NC}"
    exit 1
fi

# Step 4: Generate Kubernetes manifests
echo -e "${YELLOW}Step 4: Generating Kubernetes manifests...${NC}"
cd /Users/nilspolek/Documents/Programming/argo-tutorial
go run . || cdk8s synth
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Manifests generated in dist/ directory${NC}"
else
    echo -e "${RED}✗ Manifest generation failed!${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=========================================="
echo "✓ All steps completed successfully!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Push your manifests to your Git repository"
echo "2. Create ArgoCD Application with:"
echo "   kubectl apply -f argocd-app.yaml"
echo "3. Check deployment status:"
echo "   kubectl get pods -l app=my-app"
echo -e "${NC}"
