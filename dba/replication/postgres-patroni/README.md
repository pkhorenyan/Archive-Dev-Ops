# PostgreSQL High Availability с Patroni

Высокодоступный кластер PostgreSQL с автоматическим failover на базе Patroni, etcd и HAProxy.

## Архитектура

- **PostgreSQL 15** — два узла (лидер + реплика)
- **Patroni** — управление кластером, автоматический failover
- **etcd** — распределенное хранилище конфигурации (DCS)
- **HAProxy** — балансировщик, маршрутизирует запросы только к лидеру

## Запуск

```bash
# Запуск всех сервисов
docker-compose up -d

# Проверка статуса
docker-compose ps
```

## Порты

- `5432` — HAProxy (основной порт для подключения)
- `5433` — PostgreSQL1 (прямое подключение)
- `5434` — PostgreSQL2 (прямое подключение)
- `8008` — Patroni REST API для postgres1
- `8009` — Patroni REST API для postgres2
- `7000` — HAProxy статистика (http://localhost:7000)

## Проверка статуса

### Через Patroni API

```bash
# Статус первого узла
curl http://localhost:8008/patroni

# Статус второго узла
curl http://localhost:8009/patroni
```

Поле `"role"` показывает: `"leader"` или `"replica"`.

### Через Patroni CLI

```bash
docker exec -it postgres1 patronictl list my_cluster
```

### HAProxy статистика

Откройте в браузере: http://localhost:7000

## Тестирование

### Подключение к базе данных

```bash
# Через HAProxy (рекомендуется - всегда подключается к лидеру)
docker exec -it postgres1 psql -h haproxy -p 5432 -U postgres -d postgres

# Или локально (если установлен psql)
PGPASSWORD=postgres_password psql -h localhost -p 5432 -U postgres -d postgres
```

### Тест записи и репликации

```sql
-- Создать тестовую таблицу
CREATE TABLE test_table (
    id SERIAL PRIMARY KEY,
    message TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Вставить данные
INSERT INTO test_table (message) VALUES ('Test data');

-- Проверить данные
SELECT * FROM test_table;
```

Проверка на реплике (прямое подключение):
```bash
docker exec -it postgres2 psql -U postgres -d postgres -c "SELECT * FROM test_table;"
```

На реплике запись должна завершиться ошибкой:
```sql
INSERT INTO test_table (message) VALUES ('Should fail');
-- Ошибка: cannot execute INSERT in a read-only transaction
```

### Тест автоматического failover

1. Определить текущего лидера:
```bash
curl -s http://localhost:8008/patroni | grep -o '"role":"[^"]*"'
curl -s http://localhost:8009/patroni | grep -o '"role":"[^"]*"'
```

2. Остановить лидера:
```bash
docker stop postgres1
```

3. Подождать 10-20 секунд, проверить статус:
```bash
curl http://localhost:8009/patroni
```

4. Второй узел автоматически станет лидером. Проверить подключение:
```bash
docker exec -it postgres2 psql -h haproxy -p 5432 -U postgres -d postgres -c "SELECT * FROM test_table;"
```

5. Восстановить первый узел:
```bash
docker start postgres1
```

Он автоматически присоединится как реплика.

## Полезные команды

```bash
# Логи
docker-compose logs -f postgres1
docker-compose logs -f postgres2
docker-compose logs -f haproxy

# Статус репликации (на лидере)
docker exec -it postgres1 psql -U postgres -c "SELECT * FROM pg_stat_replication;"

# Остановка
docker-compose down

# Остановка с удалением данных
docker-compose down -v
```

## Учетные данные

- **Пользователь:** postgres
- **Пароль:** postgres_password
- **Пользователь репликации:** replicator
- **Пароль репликации:** rep_password

## Файлы конфигурации

- `docker-compose.yaml` — определение всех сервисов
- `haproxy.cfg` — конфигурация HAProxy

## Примечания

- Используется официальный образ **Spilo** от Zalando (`ghcr.io/zalando/spilo-15:3.2-p1`)
- Spilo автоматически конфигурирует Patroni на основе переменных окружения
- Первый узел автоматически инициализирует кластер при первом запуске
- Второй узел автоматически присоединяется как реплика
- HAProxy проверяет health через Patroni REST API (`/master` endpoint)
- Данные хранятся в Docker volumes и сохраняются между перезапусками
