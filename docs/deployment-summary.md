# Nginx Kubernetes Deployment with SSL

## 🎯 Objective
Deploy nginx with 3 replicas, custom "Welcome to Kubernetes" page, SSL/TLS support for domain `k8sdev.smileshosting.com`

## ✅ What's Been Deployed

### 1. Core Application Components
- **ConfigMap** (`nginx-welcome-config`): Custom HTML welcome page
- **Deployment** (`nginx-welcome-deployment`): 3 nginx replicas with resource limits
- **Service** (`nginx-welcome-service`): ClusterIP service for internal routing

### 2. Infrastructure Components
- **NGINX Ingress Controller**: For HTTP/HTTPS routing and SSL termination
- **cert-manager**: For automatic SSL certificate management via Let's Encrypt

### 3. Configuration Files Created
- `nginx-configmap.yaml`: Beautiful welcome page configuration
- `nginx-deployment.yaml`: Deployment + Service manifests
- `nginx-ingress.yaml`: SSL-enabled ingress with security headers
- `cert-issuer.yaml`: Let's Encrypt certificate issuer configuration
- `nginx-ingress-http.yaml`: HTTP-only ingress for testing

## 🔄 Current Status
**Issue**: Pods are stuck in `ContainerCreating` due to Calico networking authorization issue.

## 🚀 Next Steps (Once networking is resolved)

### 1. Verify Pods are Running
```bash
kubectl get pods --all-namespaces
```

### 2. Apply SSL Configuration
```bash
# Wait for cert-manager to be ready
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=cert-manager -n cert-manager --timeout=300s

# Apply certificate issuer
kubectl apply -f cert-issuer.yaml

# Apply SSL-enabled ingress
kubectl apply -f nginx-ingress.yaml
```

### 3. Check Certificate Status
```bash
kubectl get certificates
kubectl describe certificate k8sdev-tls-secret
```

### 4. Get LoadBalancer IP
```bash
kubectl get svc -n ingress-nginx ingress-nginx-controller
```

### 5. Configure DNS
Point `k8sdev.smileshosting.com` to the LoadBalancer external IP

## 🌟 Features Included

### Application Features
- ✅ 3 replicas for high availability
- ✅ Custom welcome page with Kubernetes branding
- ✅ Resource limits and requests
- ✅ Health checks (liveness + readiness probes)
- ✅ Load balancing across replicas

### Security Features
- ✅ SSL/TLS encryption via Let's Encrypt
- ✅ Automatic certificate renewal
- ✅ Security headers (X-Frame-Options, X-XSS-Protection, etc.)
- ✅ Force HTTPS redirect

### Production Ready
- ✅ Horizontal Pod Autoscaling ready
- ✅ Monitoring ready (health endpoints)
- ✅ Rolling deployment strategy
- ✅ ConfigMap for easy content updates

## 🔧 Troubleshooting Commands

### Check Pod Status
```bash
kubectl get pods -o wide
kubectl describe pod <pod-name>
kubectl logs <pod-name>
```

### Check Ingress Status
```bash
kubectl get ingress
kubectl describe ingress nginx-welcome-ingress
```

### Check Certificate Status
```bash
kubectl get certificates
kubectl describe certificate k8sdev-tls-secret
kubectl get certificaterequests
```

### Check Service Status
```bash
kubectl get svc
kubectl get endpoints
```

## 📋 Manual Fixes for Common Issues

### If networking issues persist:
1. Check Calico installation
2. Verify RBAC permissions
3. Restart kubelet on worker nodes

### If SSL doesn't work:
1. Ensure DNS is pointing to correct IP
2. Check cert-manager logs: `kubectl logs -n cert-manager -l app.kubernetes.io/name=cert-manager`
3. Verify HTTP-01 challenge can reach the domain

## 🎉 Expected Final Result
- **URL**: https://k8sdev.smileshosting.com
- **SSL**: Valid Let's Encrypt certificate
- **Content**: Beautiful "Welcome to Kubernetes" page
- **High Availability**: 3 replicas behind load balancer
- **Auto-renewal**: Certificates auto-renew before expiry
