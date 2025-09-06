# 🚀 Script de Configuração - NoSaber
# Execute como Administrador no PowerShell

Write-Host "🔧 Configurando ambiente NoSaber..." -ForegroundColor Green

# 1. Configurar variáveis de ambiente do Android
Write-Host "📱 Configurando Android SDK..." -ForegroundColor Yellow

# Verificar se o Android SDK existe
$androidSdkPath = "C:\android\Sdk"
if (Test-Path $androidSdkPath) {
    Write-Host "✅ Android SDK encontrado em: $androidSdkPath" -ForegroundColor Green
    
    # Configurar variáveis de ambiente
    [Environment]::SetEnvironmentVariable("ANDROID_HOME", $androidSdkPath, "User")
    [Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", $androidSdkPath, "User")
    
    # Adicionar ao PATH
    $currentPath = [Environment]::GetEnvironmentVariable("PATH", "User")
    $newPaths = @(
        "$androidSdkPath\platform-tools",
        "$androidSdkPath\tools",
        "$androidSdkPath\tools\bin"
    )
    
    foreach ($path in $newPaths) {
        if (Test-Path $path) {
            if ($currentPath -notlike "*$path*") {
                $currentPath += ";$path"
                Write-Host "✅ Adicionado ao PATH: $path" -ForegroundColor Green
            }
        }
    }
    
    [Environment]::SetEnvironmentVariable("PATH", $currentPath, "User")
    
    # Verificar ADB
    $adbPath = "$androidSdkPath\platform-tools\adb.exe"
    if (Test-Path $adbPath) {
        Write-Host "✅ ADB encontrado: $adbPath" -ForegroundColor Green
        
        # Reiniciar servidor ADB
        Write-Host "🔄 Reiniciando servidor ADB..." -ForegroundColor Yellow
        & $adbPath kill-server
        Start-Sleep 2
        & $adbPath start-server
        
        # Listar dispositivos
        Write-Host "📱 Dispositivos conectados:" -ForegroundColor Yellow
        & $adbPath devices
    } else {
        Write-Host "❌ ADB não encontrado. Instale Android SDK Platform-Tools" -ForegroundColor Red
    }
} else {
    Write-Host "❌ Android SDK não encontrado em: $androidSdkPath" -ForegroundColor Red
    Write-Host "💡 Instale o Android Studio e configure o SDK" -ForegroundColor Yellow
}

# 2. Configurar Node.js
Write-Host "`n🚀 Configurando Node.js..." -ForegroundColor Yellow

# Verificar Node.js
$nodeVersion = node --version 2>$null
if ($nodeVersion) {
    Write-Host "✅ Node.js encontrado: $nodeVersion" -ForegroundColor Green
} else {
    Write-Host "❌ Node.js não encontrado. Instale Node.js" -ForegroundColor Red
}

# 3. Configurar Flutter
Write-Host "`n📱 Configurando Flutter..." -ForegroundColor Yellow

# Verificar Flutter
$flutterVersion = flutter --version 2>$null
if ($flutterVersion) {
    Write-Host "✅ Flutter encontrado" -ForegroundColor Green
    
    # Configurar Flutter
    flutter doctor
} else {
    Write-Host "❌ Flutter não encontrado. Instale Flutter" -ForegroundColor Red
}

# 4. Instalar dependências do backend
Write-Host "`n📦 Instalando dependências do backend..." -ForegroundColor Yellow

if (Test-Path "nosaber-backend") {
    Set-Location "nosaber-backend"
    npm install
    Write-Host "✅ Dependências do backend instaladas" -ForegroundColor Green
    Set-Location ".."
} else {
    Write-Host "❌ Pasta nosaber-backend não encontrada" -ForegroundColor Red
}

# 5. Instalar dependências do Flutter
Write-Host "`n📦 Instalando dependências do Flutter..." -ForegroundColor Yellow

if (Test-Path "nosaber") {
    Set-Location "nosaber"
    flutter pub get
    Write-Host "✅ Dependências do Flutter instaladas" -ForegroundColor Green
    Set-Location ".."
} else {
    Write-Host "❌ Pasta nosaber não encontrada" -ForegroundColor Red
}

Write-Host "`n🎉 Configuração concluída!" -ForegroundColor Green
Write-Host "`n📋 Próximos passos:" -ForegroundColor Cyan
Write-Host "1. Feche e reabra o terminal" -ForegroundColor White
Write-Host "2. Execute: cd nosaber-backend && npm run dev" -ForegroundColor White
Write-Host "3. Execute: cd nosaber && flutter run -d chrome" -ForegroundColor White

Write-Host "`n💡 Dicas:" -ForegroundColor Yellow
Write-Host "- Para Flutter mobile: conecte um dispositivo ou inicie um emulador" -ForegroundColor White
Write-Host "- Para Flutter web: use 'flutter run -d chrome'" -ForegroundColor White
Write-Host "- Para backend: use 'npm run dev' no diretorio nosaber-backend" -ForegroundColor White
