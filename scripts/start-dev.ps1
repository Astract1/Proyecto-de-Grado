# Proyecto de Grado - Development Environment Starter
param(
    [switch]$Clean = $false,
    [switch]$Build = $false,
    [switch]$Logs = $false
)

Write-Host "Starting development environment - Proyecto de Grado" -ForegroundColor Cyan
Write-Host "=" * 60 -ForegroundColor Gray

function Test-DockerRunning {
    try {
        $null = docker version 2>$null
        return $true
    }
    catch {
        return $false
    }
}

function Wait-ForService {
    param(
        [string]$ServiceName,
        [string]$Url,
        [int]$MaxAttempts = 30,
        [int]$DelaySeconds = 5
    )
    
    Write-Host "Waiting for $ServiceName to be available..." -ForegroundColor Yellow
    
    for ($i = 1; $i -le $MaxAttempts; $i++) {
        try {
            if ($Url) {
                $response = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
                if ($response.StatusCode -eq 200) {
                    Write-Host "$ServiceName is running!" -ForegroundColor Green
                    return $true
                }
            }
        }
        catch {
            Write-Host "   Attempt $i/$MaxAttempts - $ServiceName not available yet..." -ForegroundColor DarkYellow
        }
        
        if ($i -lt $MaxAttempts) {
            Start-Sleep -Seconds $DelaySeconds
        }
    }
    
    Write-Host "$ServiceName did not respond after $MaxAttempts attempts" -ForegroundColor Red
    return $false
}

if (-not (Test-DockerRunning)) {
    Write-Host "Docker is not running. Please start Docker Desktop." -ForegroundColor Red
    Write-Host "Press any key to exit..." -ForegroundColor Yellow
    $null = Read-Host
    exit 1
}

Write-Host "Docker is running" -ForegroundColor Green

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

if ($Clean) {
    Write-Host "Cleaning existing containers and volumes..." -ForegroundColor Yellow
    docker-compose -f docker-compose.dev.yml down -v --remove-orphans 2>$null
    docker system prune -f 2>$null
    Write-Host "Cleanup completed" -ForegroundColor Green
}

if ($Build) {
    Write-Host "Building images..." -ForegroundColor Yellow
    docker-compose -f docker-compose.dev.yml build --no-cache
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Error building images" -ForegroundColor Red
        exit 1
    }
    Write-Host "Images built successfully" -ForegroundColor Green
}

Write-Host "Starting Docker services with Hot Reload..." -ForegroundColor Cyan
docker-compose -f docker-compose.dev.yml up -d

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error starting services" -ForegroundColor Red
    exit 1
}

Write-Host "Docker services started" -ForegroundColor Green
Write-Host "`nVerifying services..." -ForegroundColor Cyan

Write-Host "Checking PostgreSQL..." -ForegroundColor Yellow
$pgReady = $false
for ($i = 1; $i -le 20; $i++) {
    $pgStatus = docker-compose -f docker-compose.dev.yml exec -T postgres pg_isready -U postgres 2>$null
    if ($LASTEXITCODE -eq 0) {
        $pgReady = $true
        Write-Host "PostgreSQL is ready!" -ForegroundColor Green
        break
    }
    Write-Host "   Attempt $i/20 - PostgreSQL starting..." -ForegroundColor DarkYellow
    Start-Sleep -Seconds 3
}

if (-not $pgReady) {
    Write-Host "PostgreSQL is not responding" -ForegroundColor Red
}

Write-Host "`nService URLs:" -ForegroundColor Cyan
Write-Host "Frontend:     http://localhost:3000" -ForegroundColor White
Write-Host "Backend API:  http://localhost:3001" -ForegroundColor White
Write-Host "pgAdmin:      http://localhost:5051" -ForegroundColor White
Write-Host "PostgreSQL:   localhost:5433" -ForegroundColor White

Write-Host "`npgAdmin Credentials:" -ForegroundColor Cyan
Write-Host "Email:    admin@admin.com" -ForegroundColor White
Write-Host "Password: admin" -ForegroundColor White

Write-Host "`nPostgreSQL Connection:" -ForegroundColor Cyan
Write-Host "Host:     postgres" -ForegroundColor White
Write-Host "Port:     5432" -ForegroundColor White
Write-Host "Database: proyecto_grado" -ForegroundColor White
Write-Host "Username: postgres" -ForegroundColor White
Write-Host "Password: postgres" -ForegroundColor White

Write-Host "`nHot Reload enabled:" -ForegroundColor Cyan
Write-Host "Backend:  Nodemon - automatic restart on .ts file changes" -ForegroundColor White
Write-Host "Frontend: Next.js Fast Refresh - real-time updates" -ForegroundColor White

if ($Logs) {
    Write-Host "`nShowing logs (Ctrl+C to exit):" -ForegroundColor Cyan
    docker-compose -f docker-compose.dev.yml logs -f
} else {
    Write-Host "`nUseful commands:" -ForegroundColor Cyan
    Write-Host "View logs:       docker-compose -f docker-compose.dev.yml logs -f" -ForegroundColor White
    Write-Host "Stop services:   .\scripts\stop-dev.ps1" -ForegroundColor White
    Write-Host "Restart:         .\scripts\start-dev.ps1 -Clean" -ForegroundColor White
    
    Write-Host "`nDevelopment environment ready!" -ForegroundColor Green
    Write-Host "Press any key to continue..." -ForegroundColor Yellow
    $null = Read-Host
}
