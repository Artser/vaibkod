#Requires -Version 5.1
<#
.SYNOPSIS
    Запуск OpenClaw через Docker Compose
#>

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Error "Docker не установлен. Установите Docker Desktop: https://www.docker.com/products/docker-desktop/"
}

Set-Location $ProjectRoot

if (-not (Test-Path ".env")) {
    Write-Error "Создайте .env из .env.example и заполните ключи."
}

Write-Host "Запуск OpenClaw Gateway в Docker..." -ForegroundColor Cyan
docker compose up -d openclaw-gateway

Write-Host "`nGateway: http://127.0.0.1:18789/" -ForegroundColor Green
Write-Host "Логи: docker compose logs -f openclaw-gateway"
