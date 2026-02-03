# ArgoCD

Создаем неймспейс
```
kubectl create namespace argocd
```

Инсталлируем последнюю стабильную версию ArgoCD

```
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
```

Либо указываем точную версию, чтобы не было сюрпризов
```
curl -o install.yaml https://raw.githubusercontent.com/argoproj/argo-cd/v2.0.1/manifests/install.yaml
```

Заходим на веб-интерфейс
```
kubectl get services -n argocd
kubectl port-forward service/argocd-server -n argocd 8080:443
```

Пароль для доступа
```
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

Удаление ArgoCD
```
kubectl delete -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl delete namespace argocd
```
