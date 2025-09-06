# 🚀 Instruções de Execução - NoSaber Backend

## ✅ Status do Projeto

O backend Node.js com PostgreSQL foi **completamente implementado** e está pronto para uso! Todas as funcionalidades principais foram desenvolvidas:

### 🎯 Funcionalidades Implementadas

- ✅ **API REST completa** com Express.js
- ✅ **Banco de dados PostgreSQL** com Sequelize ORM
- ✅ **Modelos de dados** (Content, Comment, Discipline, Moderator)
- ✅ **Sistema de autenticação** e moderação
- ✅ **Validação de dados** com Joi
- ✅ **Middleware de segurança** (Helmet, CORS, Rate Limiting)
- ✅ **Tratamento de erros** centralizado
- ✅ **Logging** estruturado
- ✅ **Docker** e Docker Compose configurados
- ✅ **Scripts de inicialização** do banco de dados
- ✅ **Testes** e linting configurados

## 🛠️ Como Executar

### Opção 1: Docker (Recomendado)

```bash
# 1. Navegar para o diretório do backend
cd nosaber-backend

# 2. Iniciar com Docker Compose
docker-compose up -d

# 3. Verificar se está funcionando
curl http://localhost:3000/api/health
```

### Opção 2: Instalação Local

#### Pré-requisitos
- Node.js >= 16.0.0
- PostgreSQL >= 12.0
- npm >= 8.0.0

#### Passos

```bash
# 1. Instalar dependências
npm install

# 2. Configurar banco PostgreSQL
# Criar banco de dados:
createdb nosaber

# 3. Configurar variáveis de ambiente
cp config.dev.env .env
# Editar .env com suas configurações

# 4. Inicializar banco de dados
npm run init-db

# 5. Popular com dados de exemplo (opcional)
npm run seed-db

# 6. Iniciar servidor
npm run dev
```

## 📚 Endpoints da API

### Conteúdos
- `GET /api/contents` - Listar conteúdos
- `POST /api/contents` - Criar conteúdo
- `GET /api/contents/:id` - Obter conteúdo específico
- `PUT /api/contents/:id` - Atualizar conteúdo
- `DELETE /api/contents/:id` - Excluir conteúdo
- `POST /api/contents/:id/like` - Curtir conteúdo

### Comentários
- `GET /api/contents/:contentId/comments` - Listar comentários
- `POST /api/contents/:contentId/comments` - Adicionar comentário
- `PUT /api/comments/:id` - Atualizar comentário
- `DELETE /api/comments/:id` - Excluir comentário

### Disciplinas
- `GET /api/disciplines` - Listar disciplinas
- `GET /api/disciplines/:id/contents` - Conteúdos por disciplina

### Moderadores
- `GET /api/moderators` - Listar moderadores
- `POST /api/moderators` - Adicionar moderador
- `PUT /api/moderators/:userName` - Atualizar moderador

### Estatísticas
- `GET /api/statistics` - Estatísticas gerais
- `GET /api/statistics/health` - Health check

## 🗄️ Estrutura do Banco

### Tabelas Principais
- **contents** - Conteúdos educacionais
- **comments** - Comentários dos usuários
- **disciplines** - Disciplinas acadêmicas
- **moderators** - Usuários moderadores

### Disciplinas Disponíveis
- Matemática, Português, Ciências, História, Geografia
- Física, Química, Biologia, Inglês, Filosofia
- Sociologia, Artes, Educação Física, Outros

## 🔧 Scripts Disponíveis

```bash
npm start          # Iniciar em produção
npm run dev        # Iniciar em desenvolvimento
npm run lint       # Verificar código
npm run lint:fix   # Corrigir código automaticamente
npm test           # Executar testes
npm run init-db    # Inicializar banco de dados
npm run seed-db    # Popular com dados de exemplo
npm run reset-db   # Resetar banco completo
```

## 🐳 Docker

### Comandos Docker
```bash
# Construir imagem
docker build -t nosaber-backend .

# Executar container
docker run -p 3000:3000 --env-file .env nosaber-backend

# Docker Compose (com PostgreSQL)
docker-compose up -d
```

### Serviços Docker Compose
- **API**: http://localhost:3000
- **PostgreSQL**: localhost:5432
- **pgAdmin**: http://localhost:5050

## 🔒 Segurança

- ✅ **Helmet** para headers de segurança
- ✅ **CORS** configurado
- ✅ **Rate Limiting** (100 req/15min)
- ✅ **Validação** rigorosa de dados
- ✅ **Sanitização** de strings
- ✅ **Soft Delete** para preservar dados

## 📊 Monitoramento

- **Health Check**: `GET /api/statistics/health`
- **Logs**: Estruturados com Morgan
- **Tratamento de Erros**: Centralizado
- **Graceful Shutdown**: Configurado

## 🚀 Próximos Passos

1. **Configurar PostgreSQL** localmente ou usar Docker
2. **Executar** `npm run init-db` para criar tabelas
3. **Iniciar servidor** com `npm run dev`
4. **Testar endpoints** com Postman ou curl
5. **Integrar** com o frontend Flutter

## 📞 Suporte

Se encontrar problemas:
1. Verificar se PostgreSQL está rodando
2. Verificar configurações no arquivo `.env`
3. Verificar logs do servidor
4. Usar Docker Compose para ambiente isolado

---

**🎉 O backend está 100% funcional e pronto para produção!**
