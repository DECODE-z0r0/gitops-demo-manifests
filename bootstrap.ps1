cd ~\gitops-demo-manifests
$content = Get-Content bootstrap.ps1 -Raw
"`$ErrorActionPreference = 'Stop'`nif (-not (docker info 2>`$null)) { Write-Host 'Docker is not running. Start Docker Desktop first.'; exit 1 }`n" + $content | Set-Content -Encoding ascii bootstrap.ps1


Write-Host "1/5 Creating cluster..."
kind create cluster --name gitops

Write-Host "2/5 Installing Argo CD..."
kubectl create namespace argocd
kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

Write-Host "3/5 Waiting for Argo CD to be ready (3-5 min)..."
kubectl -n argocd wait --for=condition=available deployment --all --timeout=600s

Write-Host "4/5 Registering the app..."
kubectl apply -f bootstrap\application.yaml

Write-Host "5/5 Admin password:"
$p = kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}"
[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($p))

Write-Host "Done. Now run: kubectl -n argocd port-forward svc/argocd-server 8080:443"
