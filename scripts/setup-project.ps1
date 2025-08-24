# Proyecto de Grado - Project Setup Script
# PowerShell script to set up the entire development environment

param(
    [switch]$SkipInstall = $false,
    [switch]$SkipDocker = $false
)

Write-Host "🛠️ Configurando Proyecto de Grado - Entorno Completo" -ForegroundColor Cyan
Write-Host "=" * 60 -ForegroundColor Gray

# Navigate to project directory
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

Write-Host "📁 Directorio del proyecto: $ProjectRoot" -ForegroundColor White

# Check prerequisites
Write-Host "`n🔍 Verificando prerequisitos..." -ForegroundColor Cyan

# Check Node.js
try {
    $nodeVersion = node --version 2>$null
    Write-Host "✅ Node.js: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Node.js no encontrado. Instala Node.js 18+ desde https://nodejs.org" -ForegroundColor Red
    exit 1
}

# Check npm
try {
    $npmVersion = npm --version 2>$null
    Write-Host "✅ npm: $npmVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ npm no encontrado" -ForegroundColor Red
    exit 1
}

# Check Docker
if (-not $SkipDocker) {
    try {
        $dockerVersion = docker --version 2>$null
        Write-Host "✅ Docker: $dockerVersion" -ForegroundColor Green
        
        $composeVersion = docker-compose --version 2>$null
        Write-Host "✅ Docker Compose: $composeVersion" -ForegroundColor Green
    } catch {
        Write-Host "❌ Docker no encontrado. Instala Docker Desktop" -ForegroundColor Red
        Write-Host "   Descarga desde: https://docker.com/products/docker-desktop" -ForegroundColor Yellow
        exit 1
    }
}

# Install dependencies
if (-not $SkipInstall) {
    Write-Host "`n📦 Instalando dependencias..." -ForegroundColor Cyan
    
    # Backend dependencies
    Write-Host "🔧 Instalando dependencias del backend..." -ForegroundColor Yellow
    Set-Location "$ProjectRoot\backend"
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Error instalando dependencias del backend" -ForegroundColor Red
        exit 1
    }
    Write-Host "✅ Dependencias del backend instaladas" -ForegroundColor Green
    
    # Frontend dependencies
    Write-Host "⚛️ Instalando dependencias del frontend..." -ForegroundColor Yellow
    Set-Location "$ProjectRoot\frontend"
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Error instalando dependencias del frontend" -ForegroundColor Red
        exit 1
    }
    Write-Host "✅ Dependencias del frontend instaladas" -ForegroundColor Green
    
    Set-Location $ProjectRoot
}

# Create environment file
Write-Host "`n⚙️ Configurando variables de entorno..." -ForegroundColor Cyan
$envFile = "$ProjectRoot\backend\.env"
if (-not (Test-Path $envFile)) {
    Copy-Item "$ProjectRoot\backend\.env.example" $envFile
    Write-Host "✅ Archivo .env creado desde .env.example" -ForegroundColor Green
    Write-Host "⚠️ Revisa y actualiza las variables en backend\.env según sea necesario" -ForegroundColor Yellow
} else {
    Write-Host "ℹ️ Archivo .env ya existe" -ForegroundColor Yellow
}

# Set execution policy for scripts (if needed)
Write-Host "`n🔒 Verificando política de ejecución de scripts..." -ForegroundColor Cyan
$currentPolicy = Get-ExecutionPolicy -Scope CurrentUser
if ($currentPolicy -eq 'Restricted') {
    Write-Host "⚠️ La política de ejecución está restringida" -ForegroundColor Yellow
    Write-Host "   Ejecuta: Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser" -ForegroundColor White
    Write-Host "   ¿Quieres que lo configure automáticamente? (y/n): " -NoNewline -ForegroundColor Yellow
    $response = Read-Host
    if ($response -eq 'y' -or $response -eq 'Y') {
        Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
        Write-Host "✅ Política de ejecución configurada" -ForegroundColor Green
    }
} else {
    Write-Host "✅ Política de ejecución: $currentPolicy" -ForegroundColor Green
}

# Build initial Docker images (if Docker is available)
if (-not $SkipDocker) {
    Write-Host "`n🐳 Construyendo imágenes Docker iniciales..." -ForegroundColor Cyan
    docker-compose build
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Imágenes Docker construidas exitosamente" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Error construyendo algunas imágenes Docker" -ForegroundColor DarkYellow
    }
}

# Run type checks
Write-Host "`n🔍 Ejecutando verificaciones de tipos..." -ForegroundColor Cyan

Write-Host "🔧 Verificando tipos del backend..." -ForegroundColor Yellow
Set-Location "$ProjectRoot\backend"
npm run type-check
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Tipos del backend verificados" -ForegroundColor Green
} else {
    Write-Host "⚠️ Errores de tipos en el backend" -ForegroundColor DarkYellow
}

Write-Host "⚛️ Verificando tipos del frontend..." -ForegroundColor Yellow
Set-Location "$ProjectRoot\frontend"
npm run type-check
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Tipos del frontend verificados" -ForegroundColor Green
} else {
    Write-Host "⚠️ Errores de tipos en el frontend" -ForegroundColor DarkYellow
}

Set-Location $ProjectRoot

# Summary
Write-Host "`n✅ ¡Configuración completada!" -ForegroundColor Green
Write-Host "=" * 60 -ForegroundColor Gray

Write-Host "🚀 Para iniciar el entorno de desarrollo:" -ForegroundColor Cyan
Write-Host "   .\scripts\start-dev.ps1" -ForegroundColor White

Write-Host "`n🛑 Para parar el entorno:" -ForegroundColor Cyan
Write-Host "   .\scripts\stop-dev.ps1" -ForegroundColor White

Write-Host "`n📚 URLs importantes:" -ForegroundColor Cyan
Write-Host "   Frontend:     http://localhost:3000" -ForegroundColor White
Write-Host "   Backend API:  http://localhost:3001" -ForegroundColor White
Write-Host "   pgAdmin:      http://localhost:5050" -ForegroundColor White

Write-Host "`n💡 Scripts disponibles:" -ForegroundColor Cyan
Write-Host "   .\scripts\start-dev.ps1     - Iniciar entorno completo" -ForegroundColor White
Write-Host "   .\scripts\start-dev.ps1 -Clean -Build - Reinicio limpio" -ForegroundColor White
Write-Host "   .\scripts\stop-dev.ps1      - Parar servicios" -ForegroundColor White
Write-Host "   .\scripts\stop-dev.ps1 -Clean - Parar y limpiar sistema" -ForegroundColor White

Write-Host "`n   Presiona cualquier tecla para continuar..." -ForegroundColor Yellow
$null = Read-Host