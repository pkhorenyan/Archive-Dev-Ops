# PostgreSQL Master-Slave Replication в Docker

Инструкция по развертыванию отказоустойчивой связки PostgreSQL 16 с использованием потоковой репликации.

## 1. Конфигурация Docker Compose

Обратите внимание, что оба инстанса используют одинаковые учетные данные, так как Slave станет полной копией Master.

```yaml
services:
  postgres_master:
    image: postgres:16
    container_name: postgres_master
    restart: always
    environment:
      POSTGRES_USER: user1
      POSTGRES_PASSWORD: password1
      POSTGRES_DB: database1
    ports:
      - "5431:5432"
    volumes:
      - postgres_master_data:/var/lib/postgresql/data

  postgres_slave:
    image: postgres:16
    container_name: postgres_slave
    restart: always
    environment:
      POSTGRES_USER: user1
      POSTGRES_PASSWORD: password1
      POSTGRES_DB: database1
    ports:
      - "5432:5432"
    volumes:
      - postgres_slave_data:/var/lib/postgresql/data
    depends_on:
      - postgres_master

volumes:
  postgres_master_data:
  postgres_slave_data:
```

## 2. Настройка Master

### Запустите контейнеры:

```bash
docker-compose up -d
```

### Настройка Master-сервера для разрешения репликации:

**Вход в контейнер:**

```bash
docker exec -it postgres_master bash
```

**Настройка параметров (внутри контейнера):**

```bash
# Включаем репликацию в основном конфиге
echo "wal_level = replica
max_wal_senders = 10
max_replication_slots = 10
hot_standby = on" >> /var/lib/postgresql/data/postgresql.conf

# Разрешаем подключения для репликации в pg_hba.conf
echo "host replication all 0.0.0.0/0 trust" >> /var/lib/postgresql/data/pg_hba.conf
```

**Перезапуск Master:**

```bash
exit
docker restart postgres_master
```

## 3. Настройка Slave

Для настройки Slave необходимо удалить его начальные данные и заменить их копией с Master.

**Вход в контейнер:**

```bash
docker exec -it postgres_slave bash
```

**Очистка данных и клонирование (внутри контейнера):**

```bash
su - postgres
# Удаляем автоматически созданные данные
rm -rf /var/lib/postgresql/data/*

# Создаем базовую копию с Master
pg_basebackup -P -R -X stream -c fast -h postgres_master -D /var/lib/postgresql/data -U user1
```

> **Примечание:** Пароль (password1) может потребоваться, если не сработал trust в конфигах.

**Перезапуск Slave:**

```bash
exit
exit
docker restart postgres_slave
```

## 4. Тестирование

### Проверка записи (на Master)

```bash
docker exec -it postgres_master psql -U user1 -d database1
```

```sql
CREATE TABLE sync_test (id SERIAL PRIMARY KEY, val TEXT);
INSERT INTO sync_test (val) VALUES ('Sent from Master');
\q
```

### Проверка чтения (на Slave)

```bash
docker exec -it postgres_slave psql -U user1 -d database1
```

```sql
SELECT * FROM sync_test;
```

Вы должны увидеть запись "Sent from Master".

### Проверка режима Read-Only (на Slave)

Попробуйте выполнить:

```sql
INSERT INTO sync_test (val) VALUES ('Attempt to write on slave');
```

Должна возникнуть ошибка: `ERROR: cannot execute INSERT in a read-only transaction`.

### Мониторинг репликации

Посмотреть статус активных реплик на Master:

```sql
SELECT * FROM pg_stat_replication;
```