#Requires -Version 5.1
<#
.SYNOPSIS
    Развёртывание OpenClaw с DeepSeek и Telegram (работа из РФ без VPN)
.DESCRIPTION
    Скрипт читает .env, настраивает OpenClaw и запускает Gateway.
    Использование:
      Copy-Item .env.example .env
      # заполните DEEPSEEK_API_KEY и TELEGRAM_BOT_TOKEN
      .\scripts\setup.ps1
#>

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$EnvFile = Join-Path $ProjectRoot ".env"

function Load-EnvFile {
    param([string]$Path)
    if (-not (Test-Path $Path)) {
        Write-Error "Файл .env не найден. Скопируйте .env.example в .env и заполните ключи."
    }
    Get-Content $Path | ForEach-Object {
        if ($_ -match '^\s*#' -or $_ -match '^\s*$') { return }
        $parts = $_ -split '=', 2
        if ($parts.Count -eq 2) {
            $name = $parts[0].Trim()
            $value = $parts[1].Trim()
            [Environment]::SetEnvironmentVariable($name, $value, "Process")
        }
    }
}

Write-Host "=== OpenClaw Setup (DeepSeek + Telegram, без VPN) ===" -ForegroundColor Cyan

# Проверка Node.js
$nodeVersion = node --version 2>$null
if (-not $nodeVersion) { Write-Error "Node.js не установлен. Установите Node.js 24.15+." }
Write-Host "Node.js: $nodeVersion"

# Проверка OpenClaw
$ocVersion = openclaw --version 2>$null
if (-not $ocVersion) {
    Write-Host "Устанавливаю OpenClaw..." -ForegroundColor Yellow
    npm install -g openclaw@latest
}
Write-Host "OpenClaw: $(openclaw --version)"

Load-EnvFile -Path $EnvFile

if (-not $env:DEEPSEEK_API_KEY -or $env:DEEPSEEK_API_KEY -like "sk-your-*") {
    Write-Error "Укажите DEEPSEEK_API_KEY в .env (https://platform.deepseek.com/)"
}
if (-not $env:TELEGRAM_BOT_TOKEN -or $env:TELEGRAM_BOT_TOKEN -like "123456789:*") {
    Write-Error "Укажите TELEGRAM_BOT_TOKEN в .env (создайте бота через @BotFather)"
}

# Базовая структура
Write-Host "`n[1/6] Создание базовой конфигурации..." -ForegroundColor Green
openclaw setup --baseline --accept-risk --non-interactive

# Кастомный SOUL.md
$workspace = Join-Path $env:USERPROFILE ".openclaw\workspace"
$soulSrc = Join-Path $ProjectRoot "SOUL.md"
if (Test-Path $soulSrc) {
    Copy-Item $soulSrc (Join-Path $workspace "SOUL.md") -Force
    Write-Host "  SOUL.md скопирован в workspace"
}

# Патч конфигурации
Write-Host "`n[2/6] Применение конфигурации (DeepSeek + Telegram)..." -ForegroundColor Green
$patchFile = Join-Path $ProjectRoot "config\openclaw.patch.json5"
openclaw config patch --file $patchFile

# Onboarding: DeepSeek
Write-Host "`n[3/6] Настройка провайдера DeepSeek..." -ForegroundColor Green
openclaw onboard `
    --non-interactive `
    --accept-risk `
    --mode local `
    --auth-choice deepseek-api-key `
    --deepseek-api-key $env:DEEPSEEK_API_KEY `
    --skip-channels `
    --skip-daemon `
    --skip-health `
    --no-install-daemon

# Telegram
Write-Host "`n[4/6] Подключение Telegram-бота..." -ForegroundColor Green
openclaw channels add --channel telegram --token $env:TELEGRAM_BOT_TOKEN

# Опциональный прокси для Telegram
if ($env:TELEGRAM_PROXY) {
    openclaw config set channels.telegram.proxy $env:TELEGRAM_PROXY
    Write-Host "  Прокси для Telegram: $($env:TELEGRAM_PROXY)"
}

# Doctor fix
Write-Host "`n[5/6] Проверка конфигурации..." -ForegroundColor Green
openclaw doctor --fix

# Проверка доступности API
Write-Host "`n[6/6] Проверка сетевой доступности..." -ForegroundColor Green
try {
    $ds = Invoke-WebRequest -Uri "https://api.deepseek.com" -Method Head -TimeoutSec 10 -UseBasicParsing
    Write-Host "  DeepSeek API: OK ($($ds.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "  DeepSeek API: $($_.Exception.Message)" -ForegroundColor Red
}
try {
    $tg = Test-NetConnection api.telegram.org -Port 443 -WarningAction SilentlyContinue
    if ($tg.TcpTestSucceeded) {
        Write-Host "  Telegram API: OK" -ForegroundColor Green
    } else {
        Write-Host "  Telegram API: недоступен напрямую. Настройте TELEGRAM_PROXY в .env" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  Telegram API: проверка не удалась" -ForegroundColor Yellow
}

Write-Host "`n=== Готово! ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "Запуск Gateway:"
Write-Host "  openclaw gateway run"
Write-Host ""
Write-Host "Dashboard:"
Write-Host "  openclaw dashboard"
Write-Host "  (или http://127.0.0.1:18789/)"
Write-Host ""
Write-Host "Pairing Telegram:"
Write-Host "  1. Напишите боту в Telegram"
Write-Host "  2. openclaw pairing list telegram"
Write-Host "  3. openclaw pairing approve telegram CODE"
