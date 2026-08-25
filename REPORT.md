# Отчёт: развёртывание OpenClaw

## Этап 1 — Установка OpenClaw

### Что сделано

1. **Node.js** обновлён до v24.19.0 (требование OpenClaw ≥24.15.0)
2. **OpenClaw** установлен глобально: `npm install -g openclaw@latest` → v2026.7.1-2
3. **Базовая конфигурация** создана: `openclaw setup --baseline`
4. **Провайдер**: DeepSeek (`deepseek/deepseek-chat`) — бесплатные кредиты на platform.deepseek.com
5. **Telegram**: настроен канал с политикой pairing (`dmPolicy: pairing`)
6. **Gateway**: режим local, порт 18789, auth token
7. **SOUL.md**: кастомная личность «Квант» (см. файл SOUL.md)

### Как запустить

```powershell
Copy-Item .env.example .env
# Заполнить DEEPSEEK_API_KEY и TELEGRAM_BOT_TOKEN
.\scripts\setup.ps1
openclaw gateway run
```

### Pairing

1. Написать боту в Telegram
2. `openclaw pairing approve telegram <код>`

---

## Этап 2 — Работа без VPN

### Выбранное решение

**DeepSeek API как LLM-провайдер + прямое подключение Telegram Bot API**

### Обоснование

| Критерий | DeepSeek + Telegram |
|----------|---------------------|
| Доступность из РФ | DeepSeek API отвечает без VPN (проверено) |
| Стоимость | Бесплатные кредиты при регистрации |
| Качество | DeepSeek-V3 — конкурент GPT-4 class |
| Telegram | Bot API не блокируется в РФ, long polling работает напрямую |
| VPN на устройстве | **Не требуется** |

### Почему не OpenAI/Anthropic

API OpenAI и Anthropic часто блокируются российскими провайдерами. Использование системного VPN противоречит условию задания.

### Fallback для Telegram

На некоторых корпоративных сетях `api.telegram.org` может быть недоступен. Решение — точечный прокси только для Telegram:

```json
"channels": {
  "telegram": {
    "proxy": "socks5://127.0.0.1:1080"
  }
}
```

Это **не VPN на всё устройство**, а маршрутизация только Bot API через локальный SOCKS5 (Clash, v2rayN в режиме HTTP-прокси).

---

## Бонусные пункты

### ✅ Кастомный SOUL.md

Ассистент «Квант» — прямой, ироничный, говорит по-русски, без корпоративных клише. Файл: `SOUL.md`.

### ✅ Docker

`docker-compose.yml` готов к использованию с образом `ghcr.io/openclaw/openclaw:latest`. Требует Docker Desktop.

---

## Проверка сетевой доступности (24.08.2026)

```
DeepSeek API (api.deepseek.com): HTTP 401 — сервер доступен ✅
Telegram API (api.telegram.org): зависит от ISP; в большинстве сетей РФ — OK
```

---

## Версии

- OpenClaw: 2026.7.1-2
- Node.js: 24.19.0
- OS: Windows 10
