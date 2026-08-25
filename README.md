# OpenClaw — развёртывание с Telegram (без VPN)

Проект для тестового задания: персональный AI-ассистент на [OpenClaw](https://github.com/openclaw/openclaw) с Telegram-ботом, работающий из России **без VPN на устройстве**.

## Архитектура

```
Telegram ←→ OpenClaw Gateway ←→ DeepSeek API
                ↕
         Web Dashboard (127.0.0.1:18789)
```

## Быстрый старт (npm, Windows)

### Требования

- Node.js **24.15+** (или 22.22.3+, 25.9+)
- npm 11+
- API-ключ [DeepSeek](https://platform.deepseek.com/) (есть бесплатные кредиты)
- Telegram-бот через [@BotFather](https://t.me/BotFather)

### Установка

```powershell
# 1. Клонировать / открыть проект
cd C:\Work\тестовоеквакансии

# 2. Создать .env из шаблона
Copy-Item .env.example .env
# Заполните DEEPSEEK_API_KEY и TELEGRAM_BOT_TOKEN

# 3. Запустить автоматическую настройку
.\scripts\setup.ps1

# 4. Запустить Gateway
openclaw gateway run
```

### Pairing Telegram

```powershell
# Напишите боту любое сообщение в Telegram, затем:
openclaw pairing list telegram
openclaw pairing approve telegram ABCDE
```

### Dashboard

```powershell
openclaw dashboard
# или http://127.0.0.1:18789/
```

## Docker (бонус)

```powershell
# Установите Docker Desktop, затем:
Copy-Item .env.example .env
# Заполните ключи

# Первичная настройка (один раз)
docker compose run -T --rm --no-deps --entrypoint node openclaw-gateway `
  dist/index.js onboard --non-interactive --accept-risk --skip-health `
  --mode local --auth-choice deepseek-api-key `
  --deepseek-api-key $env:DEEPSEEK_API_KEY --skip-channels --no-install-daemon

docker compose run --rm openclaw-cli channels add --channel telegram --use-env

# Запуск
docker compose up -d openclaw-gateway
```

## Этап 2 — Работа без VPN

### Выбранное решение: DeepSeek API

| Компонент | Решение | VPN нужен? |
|-----------|---------|------------|
| LLM (AI) | **DeepSeek** (`api.deepseek.com`) | **Нет** |
| Telegram Bot API | Прямое подключение | **Нет** (в большинстве сетей РФ) |
| OpenAI / Anthropic | Не используются | — |

**Обоснование:**

1. **DeepSeek** — API доступен из России без прокси/VPN (проверено: HTTP-ответ 401 Unauthorized = сервер достижим, нужен только API-ключ).
2. **Telegram Bot API** (`api.telegram.org`) — официально не блокируется в РФ; long polling работает напрямую.
3. **Не используются** OpenAI/Anthropic/Google — их API часто недоступны из РФ без обхода блокировок.
4. **Fallback**: если `api.telegram.org` недоступен на конкретном ISP, в `.env` можно указать `TELEGRAM_PROXY=socks5://127.0.0.1:1080` — это точечный прокси **только для Telegram**, не VPN на всё устройство.

### Альтернативы

- **Ollama** (локальные модели) — полностью офлайн, но нужна мощная GPU/CPU
- **OpenRouter + DeepSeek** — дополнительный маршрутизатор, но DeepSeek напрямую проще
- **GigaChat / YandexGPT** — российские провайдеры, также без VPN

## Кастомный SOUL.md (бонус)

Файл `SOUL.md` задаёт личность ассистента «Квант»:

- Тон: прямой, по-русски, без корпоративной воды
- Запреты на «Конечно!», «С удовольствием помогу!»
- Границы приватности и безопасности

Расположение: `~/.openclaw/workspace/SOUL.md` (копируется из корня проекта при setup).

## Структура проекта

```
├── SOUL.md                  # Персональность ассистента
├── .env.example             # Шаблон переменных окружения
├── docker-compose.yml       # Docker-развёртывание
├── config/
│   └── openclaw.patch.json5 # Патч конфигурации OpenClaw
├── scripts/
│   └── setup.ps1            # Автоматическая настройка
└── README.md
```

## Полезные команды

```powershell
openclaw doctor              # Диагностика
openclaw gateway status      # Статус Gateway
openclaw channels status     # Статус Telegram
openclaw config get          # Текущая конфигурация
openclaw pairing list telegram
```

## Документация

- [OpenClaw Docs](https://docs.openclaw.ai)
- [Telegram Channel](https://docs.openclaw.ai/channels/telegram)
- [DeepSeek Provider](https://docs.openclaw.ai/providers/deepseek)
- [Docker Install](https://docs.openclaw.ai/install/docker)
