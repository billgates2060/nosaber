# 🐘 Configurar PostgreSQL - NoSaber

## 📋 Pré-requisitos
- PostgreSQL instalado no Windows
- Usuário `postgres` configurado
- Senha definida para o usuário `postgres`

## 🛠️ Instalação do PostgreSQL

### Opção 1: Download Oficial
1. Acesse: https://www.postgresql.org/download/windows/
2. Baixe o instalador para Windows
3. Execute o instalador
4. **IMPORTANTE**: Anote a senha do usuário `postgres`

### Opção 2: Chocolatey (Recomendado)
```powershell
# Instalar Chocolatey (se não tiver)
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Instalar PostgreSQL
choco install postgresql --params '/Password:passar'
```

## 🔧 Configuração do Banco

### 1. Criar Banco de Dados
```sql
-- Conectar como postgres
psql -U postgres

-- Criar banco
CREATE DATABASE nosaber;

-- Criar usuário (opcional)
CREATE USER nosaber_user WITH PASSWORD 'passar';
GRANT ALL PRIVILEGES ON DATABASE nosaber TO nosaber_user;

-- Sair
\q
```

### 2. Configurar Variáveis de Ambiente
```powershell
# Criar arquivo .env no diretório nosaber-backend
cd nosaber-backend

# Copiar arquivo de exemplo
copy config.dev.env .env

# Editar .env com suas configurações
notepad .env
```

### 3. Conteúdo do arquivo .env
```env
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
```

## 🚀 Executar o Projeto

### 1. Inicializar Banco de Dados
```powershell
cd nosaber-backend
npm run init-db
```

### 2. Popular com Dados de Exemplo (Opcional)
```powershell
npm run seed-db
```

### 3. Iniciar Servidor
```powershell
npm run dev
```

## 🔍 Verificar se Está Funcionando

### 1. Testar Conexão
```powershell
# Verificar se PostgreSQL está rodando
psql -U postgres -c "SELECT version();"
```

### 2. Testar API
```powershell
# Health check
curl http://localhost:3000/api/health

# Listar conteúdos
curl http://localhost:3000/api/contents
```

### 3. Verificar Banco
```sql
-- Conectar ao banco
psql -U postgres -d nosaber

-- Listar tabelas
\dt

-- Ver dados
SELECT * FROM contents;
SELECT * FROM disciplines;

-- Sair
\q
```

## 🛠️ Comandos Úteis

### PostgreSQL
```powershell
# Iniciar serviço
net start postgresql-x64-14

# Parar serviço
net stop postgresql-x64-14

# Conectar ao banco
psql -U postgres -d nosaber

# Backup do banco
pg_dump -U postgres nosaber > backup.sql

# Restaurar banco
psql -U postgres nosaber < backup.sql
```

### Node.js
```powershell
# Instalar dependências
npm install

# Inicializar banco
npm run init-db

# Popular dados
npm run seed-db

# Desenvolvimento
npm run dev

# Produção
npm start

# Testes
npm test
```

## 🐳 Alternativa: Docker

Se preferir usar Docker:

```powershell
# Executar PostgreSQL com Docker
docker run --name nosaber-postgres -e POSTGRES_PASSWORD=passar -e POSTGRES_DB=nosaber -p 5432:5432 -d postgres:15

# Verificar se está rodando
docker ps

# Conectar ao banco
docker exec -it nosaber-postgres psql -U postgres -d nosaber
```

## 🔧 Solução de Problemas

### Erro: "password authentication failed"
```powershell
# Verificar senha do usuário postgres
psql -U postgres -c "ALTER USER postgres PASSWORD 'passar';"
```

### Erro: "database does not exist"
```sql
-- Criar banco
CREATE DATABASE nosaber;
```

### Erro: "connection refused"
```powershell
# Verificar se PostgreSQL está rodando
net start postgresql-x64-14

# Verificar porta
netstat -an | findstr 5432
```

### Erro: "permission denied"
```sql
-- Dar permissões
GRANT ALL PRIVILEGES ON DATABASE nosaber TO postgres;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO postgres;
```

---

**🎉 Com PostgreSQL configurado, o projeto NoSaber estará 100% funcional!**
