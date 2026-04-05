

Качаем модель (большие модели надо качать отдельно)

```bash
docker run --rm \
    -v ~/.cache/huggingface:/root/.cache/huggingface \
    -e HF_ENDPOINT=https://hf-mirror.com \
    -e HF_HUB_ENABLE_HF_TRANSFER=1 \
    python:3.10-slim \
    bash -c "pip install huggingface_hub hf_transfer && \
    python3 -c \"from huggingface_hub import snapshot_download; snapshot_download(repo_id='Qwen/Qwen2.5-7B-Instruct-GPTQ-Int4', local_files_only=False)\"
```

Запускаем когда скачается ad-hoc командой, либо в компоузе

```bash
docker run --runtime nvidia --gpus all \
    -v ~/.cache/huggingface:/root/.cache/huggingface \
    --ipc=host \
    -p 8000:8000 \
    vllm/vllm-openai:latest \
    --model Qwen/Qwen2.5-7B-Instruct-GPTQ-Int4 \
    --tensor-parallel-size 1 \
    --gpu-memory-utilization 0.9 \
    --max-model-len 8192
```

Я добавил `--gpu-memory-utilization 0.9`, так как в WSL часто возникают проблемы с аллокацией памяти, если vLLM пытается занять всё сразу

Что делают эти флаги:

`--runtime nvidia --gpus all`: пробрасывает вашу видеокарту в контейнер.

`-v ~/.cache/huggingface...`: монтирует папку с кешем, чтобы модель не скачивалась заново при каждом запуске.

`--ipc=host`: увеличивает объем разделяемой памяти, что критично для работы vLLM.

`-p 8000:8000`: открывает порт для доступа к API

---

Настройка AnythingLLM (First Run)
После запуска перейдите на http://localhost:3001. Пройдите через мастер настройки:

LLM Provider: Выберите Generic OpenAI.

Base URL: Укажите http://vllm:8000/v1 (поскольку они в одной Docker-сети, можно обращаться по имени сервиса).

API Key: Оставьте пустым или введите любой символ (vLLM его не требует по умолчанию).

Model Name: Впишите точно Qwen/Qwen2.5-0.5B-Instruct.

Token limit: Для этой модели поставьте около 8192


---

Запрос через curl:


```bash
curl http://localhost:8000/v1/chat/completions \
    -H "Content-Type: application/json" \
    -d '{
        "model": "Qwen/Qwen2.5-0.5B-Instruct",
        "messages": [{"role": "user", "content": "Привет! Как дела?"}]
    }'
```