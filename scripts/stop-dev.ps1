# Proyecto de Grado - Development Environment Stopper
# PowerShell script to stop and clean up Docker services

param(
    [switch]$Clean = $false,
    [switch]$Volumes = $false
)

Write-Host "🛑 Parando entorno de desarrollo - Proyecto de Grado" -ForegroundColor Red
Write-Host "=" * 60 -ForegroundColor Gray

# Navigate to project directory
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

# Show current running services
Write-Host "📋 Servicios actualmente ejecutandose:" -ForegroundColor Cyan
$runningServices = docker-compose -f docker-compose.dev.yml ps --services --filter "status=running"
if ($runningServices) {
    $runningServices | ForEach-Object { Write-Host "   🟢 $_" -ForegroundColor Green }
} else {
    Write-Host "   ℹ️ No hay servicios ejecutandose" -ForegroundColor Yellow
}

Write-Host "`n⏹️ Parando servicios..." -ForegroundColor Yellow
docker-compose -f docker-compose.dev.yml stop

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Servicios parados exitosamente" -ForegroundColor Green
} else {
    Write-Host "⚠️ Algunos servicios pueden no haber parado correctamente" -ForegroundColor DarkYellow
}

# Remove containers
Write-Host "🗑️ Removiendo contenedores..." -ForegroundColor Yellow
if ($Volumes) {
    Write-Host "⚠️ También removiendo volumenes (datos de PostgreSQL se perderan)" -ForegroundColor Red
    docker-compose -f docker-compose.dev.yml down -v --remove-orphans
} else {
    docker-compose -f docker-compose.dev.yml down --remove-orphans
}

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Contenedores removidos exitosamente" -ForegroundColor Green
} else {
    Write-Host "⚠️ Error removiendo algunos contenedores" -ForegroundColor DarkYellow
}

# Clean up system if requested
if ($Clean) {
    Write-Host "🧹 Limpiando sistema Docker..." -ForegroundColor Yellow
    
    # Remove unused images
    Write-Host "   🖼️ Removiendo imagenes no utilizadas..." -ForegroundColor DarkYellow
    docker image prune -f
    
    # Remove unused networks
    Write-Host "   🌐 Removiendo redes no utilizadas..." -ForegroundColor DarkYellow
    docker network prune -f
    
    # Remove build cache
    Write-Host "   💾 Limpiando cache de construccion..." -ForegroundColor DarkYellow
    docker builder prune -f
    
    Write-Host "✅ Limpieza del sistema completada" -ForegroundColor Green
}

# Show Docker system status
Write-Host "`n📊 Estado del sistema Docker:" -ForegroundColor Cyan
Write-Host "=" * 60 -ForegroundColor Gray

$systemInfo = docker system df 2>$null
if ($systemInfo) {
    Write-Host $systemInfo
} else {
    Write-Host "   ℹ️ No se pudo obtener informacion del sistema Docker" -ForegroundColor Yellow
}

Write-Host "`n✅ Entorno de desarrollo detenido" -ForegroundColor Green

# Show restart options
Write-Host "💡 Para reiniciar:" -ForegroundColor Cyan
Write-Host "   Inicio normal:     .\scripts\start-dev.ps1" -ForegroundColor White
Write-Host "   Inicio limpio:     .\scripts\start-dev.ps1 -Clean" -ForegroundColor White
Write-Host "   Reconstruir todo:  .\scripts\start-dev.ps1 -Clean -Build" -ForegroundColor White

Write-Host "`n   Presiona cualquier tecla para continuar..." -ForegroundColor Yellow
$null = Read-Host