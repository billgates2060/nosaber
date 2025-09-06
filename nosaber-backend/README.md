# NoSaber Backend API

Backend da plataforma NoSaber - Sistema colaborativo de compartilhamento de conhecimento educacional.

## 🚀 Tecnologias

- **Node.js** - Runtime JavaScript
- **Express.js** - Framework web
- **PostgreSQL** - Banco de dados relacional
- **Sequelize** - ORM para PostgreSQL
- **Joi** - Validação de dados
- **Helmet** - Segurança HTTP
- **CORS** - Cross-Origin Resource Sharing
- **Morgan** - Logging de requisições

## 📋 Pré-requisitos

- Node.js >= 16.0.0
- PostgreSQL >= 12.0
- npm >= 8.0.0

## 🛠️ Instalação

1. **Clone o repositório**
   ```bash
   git clone <repository-url>
   cd nosaber-backend
   ```

2. **Instale as dependências**
   ```bash
   npm install
   ```

3. **Configure o banco de dados PostgreSQL**
   ```sql
   CREATE DATABASE nosaber;
   CREATE USER nosaber_user WITH PASSWORD 'your_password';
   GRANT ALL PRIVILEGES ON DATABASE nosaber TO nosaber_user;
   ```

4. **Configure as variáveis de ambiente**
   ```bash
   cp config.example.env .env
   # Edite o arquivo .env com suas configurações
   ```

5. **Execute as migrações**
   ```bash
   npm run dev
   # As tabelas serão criadas automaticamente
   ```

## 🏃‍♂️ Executando

### Desenvolvimento
```bash
npm run dev
```

### Produção
```bash
npm start
```

### Testes
```bash
npm test
```

### Linting
```bash
npm run lint
npm run lint:fix
```

## 📚 API Endpoints

### Conteúdos
- `GET /api/contents` - Listar conteúdos
- `GET /api/contents/:id` - Obter conteúdo específico
- `POST /api/contents` - Criar novo conteúdo
- `PUT /api/contents/:id` - Atualizar conteúdo
- `DELETE /api/contents/:id` - Excluir conteúdo
- `POST /api/contents/:id/like` - Curtir conteúdo
- `DELETE /api/contents/:id/like` - Descurtir conteúdo

### Comentários
- `GET /api/contents/:contentId/comments` - Listar comentários
- `POST /api/contents/:contentId/comments` - Adicionar comentário
- `PUT /api/comments/:id` - Atualizar comentário
- `DELETE /api/comments/:id` - Excluir comentário

### Disciplinas
- `GET /api/disciplines` - Listar disciplinas
- `GET /api/disciplines/:id` - Obter disciplina específica
- `GET /api/disciplines/:id/contents` - Conteúdos por disciplina

### Moderadores
- `GET /api/moderators` - Listar moderadores
- `POST /api/moderators` - Adicionar moderador
- `PUT /api/moderators/:userName` - Atualizar moderador
- `DELETE /api/moderators/:userName` - Remover moderador

### Estatísticas
- `GET /api/statistics` - Estatísticas gerais
- `GET /api/statistics/health` - Health check
- `GET /api/statistics/contents` - Estatísticas de conteúdos
- `GET /api/statistics/users` - Estatísticas de usuários

## 🗄️ Estrutura do Banco de Dados

### Tabelas Principais

#### contents
- `id` (UUID) - Chave primária
- `title` (VARCHAR) - Título do conteúdo
- `description` (TEXT) - Descrição
- `discipline` (VARCHAR) - Disciplina
- `file_url` (VARCHAR) - URL do arquivo
- `file_name` (VARCHAR) - Nome do arquivo
- `file_type` (VARCHAR) - Tipo do arquivo
- `file_size` (INTEGER) - Tamanho do arquivo
- `user_name` (VARCHAR) - Nome do usuário
- `class_group` (VARCHAR) - Grupo/turma
- `likes` (INTEGER) - Número de curtidas
- `liked_by` (JSON) - Lista de usuários que curtiram
- `is_active` (BOOLEAN) - Status ativo
- `created_at` (TIMESTAMP) - Data de criação
- `updated_at` (TIMESTAMP) - Data de atualização

#### comments
- `id` (UUID) - Chave primária
- `content_id` (UUID) - Referência ao conteúdo
- `text` (TEXT) - Texto do comentário
- `user_name` (VARCHAR) - Nome do usuário
- `is_active` (BOOLEAN) - Status ativo
- `created_at` (TIMESTAMP) - Data de criação
- `updated_at` (TIMESTAMP) - Data de atualização

#### disciplines
- `id` (VARCHAR) - Chave primária
- `name` (VARCHAR) - Nome da disciplina
- `display_name` (VARCHAR) - Nome para exibição
- `description` (TEXT) - Descrição
- `color` (VARCHAR) - Cor da disciplina
- `icon` (VARCHAR) - Ícone
- `content_count` (INTEGER) - Contador de conteúdos
- `is_active` (BOOLEAN) - Status ativo
- `created_at` (TIMESTAMP) - Data de criação
- `updated_at` (TIMESTAMP) - Data de atualização

#### moderators
- `id` (UUID) - Chave primária
- `user_name` (VARCHAR) - Nome do usuário
- `is_active` (BOOLEAN) - Status ativo
- `permissions` (JSON) - Permissões
- `added_by` (VARCHAR) - Adicionado por
- `created_at` (TIMESTAMP) - Data de criação
- `updated_at` (TIMESTAMP) - Data de atualização

## 🔒 Segurança

- **Helmet** para headers de segurança
- **CORS** configurado para origens específicas
- **Rate Limiting** para prevenir abuso
- **Validação** rigorosa de dados de entrada
- **Sanitização** de strings para prevenir XSS
- **Soft Delete** para preservar dados

## 📊 Monitoramento

- **Health Check** em `/api/statistics/health`
- **Logging** estruturado com Morgan
- **Tratamento de erros** centralizado
- **Graceful Shutdown** para produção

## 🚀 Deploy

### Docker (Recomendado)
```bash
docker build -t nosaber-backend .
docker run -p 3000:3000 --env-file .env nosaber-backend
```

### PM2
```bash
npm install -g pm2
pm2 start src/server.js --name nosaber-backend
pm2 startup
pm2 save
```

## 🤝 Contribuição

1. Fork o projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

## 📞 Suporte

Para suporte, envie um email para suporte@nosaber.com ou abra uma issue no GitHub.
