

```bash
git clone https://github.com/langgenius/dify.git
cd dify/docker
cp .env.example .env
```

В файле .env можно ничего не менять для начала, но убедись, что порты не конфликтуют с твоим vLLM (vLLM на 8000, Dify на 80).

```bash
docker compose up -d
```
---

Подключаем твою модель Qwen2.5-7B к Dify
Открой в браузере: http://localhost (или IP твоего сервера).

Создай аккаунт администратора (первый вход).

В правом верхнем углу нажми на свой аватар -> Settings.

Перейди в раздел Model Provider.

Найди в списке OpenAI-compatible (или OAI-like).

Нажми Add Model и заполни данные:

Model Type: LLM

Model Name: Qwen/Qwen2.5-7B-Instruct-GPTQ-Int4 (ровно так, как в vLLM).

API Base URL: http://<твой_локальный_IP>:8000/v1 например http://172.17.0.1:8000/v1
(Важно: если Dify в докере, используй внутренний IP хоста или http://host.docker.internal:8000/v1).

Либо запусти отдельно LLM модель ad-hoc командой, а потом узнай имя сети Dify: 

```bash
docker network ls
```
обычно это docker_default.

Запусти vLLM, добавив флаг `--network docker_default`.

В Dify в поле API Base URL впиши:
http://vllm-engine:8000/v1

API Key: можно вписать любой символ (например, 123), vLLM его не требует, но поле не должно быть пустым.

---

Перейди в раздел Studio -> Create New App -> Chat App.

В настройках справа выбери свою модель Qwen.

Напиши системный промпт (например: "Ты — DevOps-ассистент").

Попробуй задать вопрос.