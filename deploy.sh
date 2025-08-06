#!/bin/bash

# Kubernetes Nginx SSL Deployment Script
# Author: Kubernetes Nginx SSL Deployment Project
# Version: 1.0.0

set -e

echo "🎯 Kubernetes Nginx SSL Deployment"
echo "=================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check kubectl
    if ! command -v kubectl &> /dev/null; then
        print_error "kubectl is not installed or not in PATH"
        exit 1
    fi
    
    # Check cluster connection
    if ! kubectl cluster-info &> /dev/null; then
        print_error "Cannot connect to Kubernetes cluster. Please check your kubeconfig."
        exit 1
    fi
    
    print_success "Prerequisites check passed"
}

# Install NGINX Ingress Controller
install_nginx_ingress() {
    print_status "Installing NGINX Ingress Controller..."
    
    if kubectl get namespace ingress-nginx &> /dev/null; then
        print_warning "NGINX Ingress Controller already exists"
    else
        kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.2/deploy/static/provider/cloud/deploy.yaml
        print_success "NGINX Ingress Controller installed"
    fi
    
    print_status "Waiting for NGINX Ingress Controller to be ready..."
    kubectl wait --namespace ingress-nginx \
        --for=condition=ready pod \
        --selector=app.kubernetes.io/component=controller \
        --timeout=120s || print_warning "Timeout waiting for ingress controller (continuing anyway)"
}

# Install cert-manager
install_cert_manager() {
    print_status "Installing cert-manager..."
    
    if kubectl get namespace cert-manager &> /dev/null; then
        print_warning "cert-manager already exists"
    else
        kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.2/cert-manager.yaml
        print_success "cert-manager installed"
    fi
    
    print_status "Waiting for cert-manager to be ready..."
    kubectl wait --namespace cert-manager \
        --for=condition=ready pod \
        --selector=app.kubernetes.io/name=cert-manager \
        --timeout=120s || print_warning "Timeout waiting for cert-manager (continuing anyway)"
}

# Deploy application
deploy_application() {
    print_status "Deploying nginx application..."
    
    # Apply manifests in order
    kubectl apply -f k8s-manifests/nginx-configmap.yaml
    print_success "ConfigMap applied"
    
    kubectl apply -f k8s-manifests/nginx-deployment.yaml
    print_success "Deployment and Service applied"
    
    # Wait for deployment to be ready
    print_status "Waiting for deployment to be ready..."
    kubectl wait --for=condition=available --timeout=300s deployment/nginx-welcome-deployment
    
    kubectl apply -f k8s-manifests/cert-issuer.yaml
    print_success "Certificate issuer applied"
    
    kubectl apply -f k8s-manifests/nginx-ingress.yaml
    print_success "Ingress applied"
}

# Verify deployment
verify_deployment() {
    print_status "Verifying deployment..."
    
    echo ""
    echo "📊 Deployment Status:"
    echo "===================="
    kubectl get pods -l app=nginx-welcome
    echo ""
    kubectl get services -l app=nginx-welcome
    echo ""
    kubectl get ingress
    echo ""
    kubectl get certificates
    echo ""
    
    print_success "Deployment verification complete"
}

# Main deployment flow
main() {
    echo ""
    print_status "Starting Kubernetes Nginx SSL deployment..."
    echo ""
    
    check_prerequisites
    install_nginx_ingress
    install_cert_manager
    deploy_application
    verify_deployment
    
    echo ""
    print_success "🎉 Deployment completed successfully!"
    echo ""
    echo "📋 Next Steps:"
    echo "=============="
    echo "1. Update your DNS to point to the LoadBalancer IP"
    echo "2. Wait for SSL certificate to be issued (5-15 minutes)"
    echo "3. Monitor certificate status: kubectl get certificates"
    echo "4. Access your website once DNS propagates"
    echo ""
    echo "📞 Troubleshooting:"
    echo "=================="
    echo "- Check pods: kubectl get pods -l app=nginx-welcome"
    echo "- Check ingress: kubectl describe ingress nginx-welcome-ingress"
    echo "- Check certificates: kubectl describe certificate k8sdev-tls-secret"
    echo ""
}

# Run main function
main "$@"
