# Prometheus + Grafana (kube-prometheus-stack)

Это один чарт, который ставит почти всё нужное.

Добавь репозиторий
```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
```

Установка
```bash
helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --create-namespace
  ```

Что создастся
```
kubectl get pods -n monitoring
```

Ты увидишь примерно:

```
prometheus-monitoring-kube-prometheus-prometheus-0
alertmanager-monitoring-kube-prometheus-alertmanager-0
monitoring-grafana-xxxx
monitoring-kube-state-metrics-xxxx
monitoring-prometheus-node-exporter-xxxx
```

Это и есть поды, которые собирают метрики

Если сайдкары в Grafana крашатся, то можно попробовать передеплоить через grafana-values.yaml:
```yaml
grafana:
  livenessProbe:
    initialDelaySeconds: 60
    periodSeconds: 10
  readinessProbe:
    initialDelaySeconds: 60
    periodSeconds: 10

  sidecar:
    resources:
      limits:
        cpu: 200m
        memory: 256Mi
      requests:
        cpu: 50m
        memory: 128Mi
```

или вовсе их отрубить

```yaml
grafana:
  sidecar:
    dashboards:
      enabled: false
    datasources:
      enabled: false
```
Если выключим, то не будем видеть метрик из коробки, когда войдем в Grafana.
Но это не критично, мы можем потом сами накатить любые дашборды вручную.

```bash
helm upgrade monitoring prometheus-community/kube-prometheus-stack -n monitoring -f grafana-values.yaml
```

# Loki + Promtail
Добавь репозиторий
```bash
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
```

Установка Loki
```bash
helm install loki grafana/loki \
  --namespace monitoring
```

Для Loki надо указать S3 хранилище.
Запускаем MinIO

```bash
docker compose up -d
```
После запуска зайдите на http://localhost:9001, залогиньтесь и **обязательно** создайте Bucket с именем `loki-data`

Узнаем IP хранилища

Обычно это адрес вида 172.x.x.x или 192.168.x.x. Именно его мы подставим в конфиг.

Правим конфиг Helm для Loki (loki-values.yaml)
Этот конфиг учитывает, что MinIO находится вне кластера и исправляет другие переменные.

Обновляем через Helm
```bash
helm upgrade loki grafana/loki -n monitoring -f loki-values.yaml
```

Установка Promtail

```bash
helm install promtail grafana/promtail \
  --namespace monitoring
```

Если надо, то обновляем через Helm (включаем serviceMonitor)
```bash
helm upgrade promtail grafana/promtail -n monitoring -f promtail-values.yaml
```

Проверка
```bash
kubectl get pods -n monitoring
```

Promtail должен быть на каждой ноде (DaemonSet)

Для входа в Grafana нужно достать пароль из Secrets.

Добавляем Datasource в Grafana:

#### Prometheus
`http://monitoring-kube-prometheus-prometheus.monitoring.svc.cluster.local:9090`

#### Loki
`http://loki.monitoring.svc.cluster.local:9090`

## Удаление

```bash
helm uninstall monitoring loki promtail -n monitoring
```