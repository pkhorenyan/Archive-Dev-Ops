Задание 1. Подготовить Helm-чарт для приложения

    Необходимо упаковать приложение в чарт для деплоя в разные окружения.
    Каждый компонент приложения деплоится отдельным deployment’ом или statefulset’ом.
    В переменных чарта измените образ приложения для изменения версии.

Задание 2. Запустить две версии в разных неймспейсах

    Подготовив чарт, необходимо его проверить. Запуститe несколько копий приложения.
    Одну версию в namespace=app1, вторую версию в том же неймспейсе, третью версию в namespace=app2.
    Продемонстрируйте результат.

---


{{ include "011_chart.fullname" . }}

указываем папку проекта, тогда при

```
helm install myapp .
```
название будет

```yaml
metadata:
  name: myapp-cache
```

Деплоим в один неймспейс два раза

```
helm install myapp-release-1 . -n app1 -f values-app1.yaml
```

```
helm install myapp-release-2 . -n app1 -f values-app1.yaml
```

удаляем конкретный релиз
```
helm uninstall myapp-release-1 -n app1
```
Деплоим в другой неймспейс

```
helm install myapp-release-1 . -n app2 -f values-app2.yaml