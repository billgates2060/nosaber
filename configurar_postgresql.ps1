# 🐘 Script de Configuração PostgreSQL - NoSaber
# Execute como Administrador no PowerShell

Write-Host "🐘 Configurando PostgreSQL para NoSaber..." -ForegroundColor Green

# 1. Verificar se PostgreSQL está instalado
Write-Host "`n🔍 Verificando PostgreSQL..." -ForegroundColor Yellow

$postgresPath = "C:\Program Files\PostgreSQL"
if (Test-Path $postgresPath) {
    Write-Host "✅ PostgreSQL encontrado em: $postgresPath" -ForegroundColor Green
    
    # Encontrar versão instalada
    $versions = Get-ChildItem $postgresPath -Directory | Where-Object { $_.Name -match "^\d+$" }
    if ($versions) {
        $latestVersion = $versions | Sort-Object Name -Descending | Select-Object -First 1
        $psqlPath = "$postgresPath\$($latestVersion.Name)\bin\psql.exe"
        $pgCtlPath = "$postgresPath\$($latestVersion.Name)\bin\pg_ctl.exe"
        
        Write-Host "✅ Versão encontrada: $($latestVersion.Name)" -ForegroundColor Green
        Write-Host "✅ psql encontrado: $psqlPath" -ForegroundColor Green
    } else {
        Write-Host "❌ Nenhuma versão do PostgreSQL encontrada" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "❌ PostgreSQL não encontrado. Instalando..." -ForegroundColor Red
    
    # Instalar PostgreSQL via Chocolatey
    if (Get-Command choco -ErrorAction SilentlyContinue) {
        Write-Host "📦 Instalando PostgreSQL via Chocolatey..." -ForegroundColor Yellow
        choco install postgresql --params '/Password:passar' -y
    } else {
        Write-Host "❌ Chocolatey não encontrado. Instale PostgreSQL manualmente:" -ForegroundColor Red
        Write-Host "   https://www.postgresql.org/download/windows/" -ForegroundColor Yellow
        exit 1
    }
}

# 2. Verificar se o serviço está rodando
Write-Host "`n🔄 Verificando serviço PostgreSQL..." -ForegroundColor Yellow

$service = Get-Service -Name "postgresql*" -ErrorAction SilentlyContinue
if ($service) {
    if ($service.Status -eq "Running") {
        Write-Host "✅ Serviço PostgreSQL está rodando" -ForegroundColor Green
    } else {
        Write-Host "🔄 Iniciando serviço PostgreSQL..." -ForegroundColor Yellow
        Start-Service $service.Name
        Start-Sleep 5
    }
} else {
    Write-Host "❌ Serviço PostgreSQL não encontrado" -ForegroundColor Red
}

# 3. Criar banco de dados
Write-Host "`n🗄️ Configurando banco de dados..." -ForegroundColor Yellow

try {
    # Criar banco nosaber
    Write-Host "📝 Criando banco 'nosaber'..." -ForegroundColor Yellow
    & $psqlPath -U postgres -c "CREATE DATABASE nosaber;" 2>$null
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Banco 'nosaber' criado com sucesso" -ForegroundColor Green
    } else {
        Write-Host "ℹ️ Banco 'nosaber' já existe ou erro na criação" -ForegroundColor Yellow
    }
    
    # Verificar conexão
    Write-Host "🔍 Testando conexão..." -ForegroundColor Yellow
    $result = & $psqlPath -U postgres -d nosaber -c "SELECT version();" 2>$null
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Conexão com PostgreSQL estabelecida" -ForegroundColor Green
    } else {
        Write-Host "❌ Erro na conexão. Verifique a senha do usuário postgres" -ForegroundColor Red
        Write-Host "💡 Execute: psql -U postgres -c \"ALTER USER postgres PASSWORD 'passar';\"" -ForegroundColor Yellow
    }
    
} catch {
    Write-Host "❌ Erro ao configurar banco: $($_.Exception.Message)" -ForegroundColor Red
}

# 4. Configurar arquivo .env
Write-Host "`n⚙️ Configurando arquivo .env..." -ForegroundColor Yellow

$envContent = @"
# Configurações do Servidor
NODE_ENV=development
PORT=3000
HOST=0.0.0.0

# Configurações do Banco de Dados PostgreSQL
DB_HOST=localhost
DB_PORT=5432
DB_NAME=nosaber
DB_USER=postgres
DB_PASSWORD=passar

# Configurações de Segurança
JWT_SECRET=nosaber-super-secret-jwt-key-2024
RATE_LIMIT_MAX=100

# Configurações de CORS
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:8080

# Configurações de Upload
MAX_FILE_SIZE=10485760
UPLOAD_PATH=./uploads

# Configurações de Log
LOG_LEVEL=info
"@

$envPath = "nosaber-backend\.env"
if (Test-Path "nosaber-backend") {
    $envContent | Out-File -FilePath $envPath -Encoding UTF8
    Write-Host "✅ Arquivo .env criado em: $envPath" -ForegroundColor Green
} else {
    Write-Host "❌ Pasta nosaber-backend não encontrada" -ForegroundColor Red
}

# 5. Instalar dependências do Node.js
Write-Host "`n📦 Instalando dependências do Node.js..." -ForegroundColor Yellow

if (Test-Path "nosaber-backend") {
    Set-Location "nosaber-backend"
    
    if (Test-Path "package.json") {
        npm install
        Write-Host "✅ Dependências instaladas" -ForegroundColor Green
    } else {
        Write-Host "❌ package.json não encontrado" -ForegroundColor Red
    }
    
    Set-Location ".."
} else {
    Write-Host "❌ Pasta nosaber-backend não encontrada" -ForegroundColor Red
}

# 6. Inicializar banco de dados
Write-Host "`n🗄️ Inicializando banco de dados..." -ForegroundColor Yellow

if (Test-Path "nosaber-backend") {
    Set-Location "nosaber-backend"
    
    try {
        npm run init-db
        Write-Host "✅ Banco de dados inicializado" -ForegroundColor Green
    } catch {
        Write-Host "❌ Erro ao inicializar banco: $($_.Exception.Message)" -ForegroundColor Red
    }
    
    Set-Location ".."
}

Write-Host "`n🎉 Configuração PostgreSQL concluída!" -ForegroundColor Green
Write-Host "`n📋 Próximos passos:" -ForegroundColor Cyan
Write-Host "1. cd nosaber-backend" -ForegroundColor White
Write-Host "2. npm run dev" -ForegroundColor White
Write-Host "3. Teste: curl http://localhost:3000/api/health" -ForegroundColor White

Write-Host "`n💡 Comandos úteis:" -ForegroundColor Yellow
Write-Host "- Conectar ao banco: psql -U postgres -d nosaber" -ForegroundColor White
Write-Host "- Ver tabelas: \dt" -ForegroundColor White
Write-Host "- Sair: \q" -ForegroundColor White
