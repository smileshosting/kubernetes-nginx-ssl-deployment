Write-Host "=== Nginx Kubernetes Deployment Script ===" -ForegroundColor Cyan
Write-Host "This script will deploy nginx with SSL/TLS for k8sdev.smileshosting.com" -ForegroundColor Green

# Check current status
Write-Host "`n1. Checking current deployment status..." -ForegroundColor Yellow
kubectl get pods
kubectl get deployments
kubectl get services

# Wait for nginx deployment to be ready
Write-Host "`n2. Waiting for nginx deployment to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=available --timeout=300s deployment/nginx-welcome-deployment

# Check ingress controller status
Write-Host "`n3. Checking ingress controller status..." -ForegroundColor Yellow
kubectl get pods -n ingress-nginx

# Check cert-manager status  
Write-Host "`n4. Checking cert-manager status..." -ForegroundColor Yellow
kubectl get pods -n cert-manager

Write-Host "`n5. Current pod status:" -ForegroundColor Yellow
kubectl get pods --all-namespaces

Write-Host "`n=== Next Steps ===" -ForegroundColor Cyan
Write-Host "1. Wait for ingress-nginx-controller to be Running" -ForegroundColor White
Write-Host "2. Wait for cert-manager pods to be Running" -ForegroundColor White
Write-Host "3. Apply cert-issuer.yaml" -ForegroundColor White
Write-Host "4. Apply nginx-ingress.yaml" -ForegroundColor White
Write-Host "5. Configure DNS: k8sdev.smileshosting.com -> LoadBalancer IP" -ForegroundColor White

Write-Host "`n=== Manual Commands (run these once services are ready) ===" -ForegroundColor Cyan
Write-Host "kubectl apply -f cert-issuer.yaml" -ForegroundColor Green
Write-Host "kubectl apply -f nginx-ingress.yaml" -ForegroundColor Green
Write-Host "kubectl get ingress" -ForegroundColor Green
Write-Host "kubectl get certificates" -ForegroundColor Green
