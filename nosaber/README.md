# 📚 NoSaber - Aplicativo Colaborativo de Conhecimento Educacional

<div align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Node.js-43853D?style=for-the-badge&logo=node.js&logoColor=white" alt="Node.js">
  <img src="https://img.shields.io/badge/MongoDB-4EA94B?style=for-the-badge&logo=mongodb&logoColor=white" alt="MongoDB">
</div>

## 🎯 Visão Geral

O **NoSaber** é um aplicativo móvel colaborativo que permite que alunos compartilhem, consultem e comentem conteúdos educacionais de forma descentralizada. O aplicativo prioriza o funcionamento offline, garantindo que o conhecimento seja acessível mesmo em áreas com conectividade limitada.

### ✨ Características Principais

- 🔄 **Funcionamento Offline-First**: Operações completas sem internet
- 📱 **Multiplataforma**: Android e iOS
- 🎨 **Design Moderno**: Interface intuitiva e acessível
- 🔄 **Sincronização Automática**: Dados sincronizados quando online
- 📁 **Múltiplos Formatos**: Suporte a texto, imagens, vídeos, áudios e PDFs
- 👥 **Colaborativo**: Sistema de comentários e curtidas
- 🏷️ **Organizado**: Categorização por disciplinas
- 🔍 **Busca Inteligente**: Pesquisa local e remota

## 🏗️ Arquitetura

### Frontend (Flutter)
- **Framework**: Flutter 3.7.2+
- **Linguagem**: Dart
- **Gerenciamento de Estado**: Provider
- **Armazenamento Local**: Hive
- **HTTP Client**: Dio
- **UI Framework**: Material Design 3

### Backend (Node.js)
- **Runtime**: Node.js
- **Framework**: Express.js
- **Banco de Dados**: MongoDB
- **Armazenamento de Arquivos**: AWS S3 / Cloudinary
- **Autenticação**: JWT (sessões anônimas)

## 📱 Funcionalidades

### 🏠 Tela Principal
- Lista de conteúdos organizados por disciplina
- Filtros por categoria
- Busca em tempo real
- Indicadores de status online/offline

### ➕ Criação de Conteúdo
- Formulário intuitivo para adicionar conteúdo
- Upload de arquivos (PDF, imagens, vídeos, áudios)
- Categorização por disciplina
- Preview de arquivos

### 💬 Interação Social
- Sistema de curtidas
- Comentários em conteúdos
- Perfil de usuário simples
- Estatísticas de contribuição

### 🔄 Sincronização
- Enfileiramento de ações offline
- Sincronização automática quando online
- Resolução de conflitos
- Indicadores de progresso

### ⚙️ Configurações
- Alternância de tema (claro/escuro)
- Configuração de perfil
- Gerenciamento de armazenamento
- Estatísticas de uso

## 🚀 Instalação e Configuração

### Pré-requisitos

- Flutter SDK 3.7.2 ou superior
- Dart SDK 3.0.0 ou superior
- Android Studio / Xcode
- Node.js 16+ (para backend)
- MongoDB (local ou cloud)

### 1. Clone o Repositório

```bash
git clone https://github.com/seu-usuario/nosaber.git
cd nosaber
```

### 2. Configuração do Frontend

```bash
cd nosaber
flutter pub get
flutter pub run build_runner build
```

### 3. Configuração do Backend

```bash
cd nosaber-backend
npm install
```

### 4. Configuração do Banco de Dados

```bash
# MongoDB local
mongod

# Ou configure uma string de conexão para MongoDB Atlas
```

### 5. Variáveis de Ambiente

Crie um arquivo `.env` no diretório `nosaber-backend`:

```env
MONGODB_URI=mongodb://localhost:27017/nosaber
JWT_SECRET=seu_jwt_secret_aqui
PORT=3000
AWS_ACCESS_KEY_ID=sua_chave_aws
AWS_SECRET_ACCESS_KEY=sua_chave_secreta_aws
AWS_BUCKET_NAME=seu_bucket_s3
```

### 6. Executar o Projeto

```bash
# Terminal 1 - Backend
cd nosaber-backend
npm start

# Terminal 2 - Frontend
cd nosaber
flutter run
```

## 📁 Estrutura do Projeto

```
nosaber/
├── lib/
│   ├── models/           # Modelos de dados
│   ├── services/         # Serviços (API, armazenamento, sincronização)
│   ├── repositories/     # Repositórios de dados
│   ├── providers/        # Gerenciamento de estado
│   ├── screens/          # Telas da aplicação
│   ├── widgets/          # Componentes reutilizáveis
│   ├── theme/            # Sistema de design
│   └── utils/            # Utilitários
├── assets/               # Recursos (imagens, ícones)
└── test/                 # Testes

nosaber-backend/
├── src/
│   ├── controllers/      # Controladores da API
│   ├── models/          # Modelos do banco de dados
│   ├── routes/          # Rotas da API
│   ├── middleware/      # Middlewares
│   └── utils/           # Utilitários
├── uploads/             # Arquivos temporários
└── config/              # Configurações
```

## 🎨 Sistema de Design

### Paleta de Cores
- **Primária**: Azul (#1E3A8A)
- **Secundária**: Laranja (#F97316)
- **Sucesso**: Verde (#10B981)
- **Aviso**: Amarelo (#F59E0B)
- **Erro**: Vermelho (#EF4444)

### Tipografia
- **Fonte Principal**: Inter (Google Fonts)
- **Tamanhos**: 12px - 32px
- **Pesos**: Normal, Medium, SemiBold, Bold

### Componentes
- **Cards**: Bordas arredondadas (16px)
- **Botões**: Cantos arredondados (12px)
- **Inputs**: Bordas arredondadas (12px)
- **Elevação**: Sombras sutis

## 🔧 Desenvolvimento

### Comandos Úteis

```bash
# Gerar código do Hive
flutter packages pub run build_runner build

# Limpar e reinstalar dependências
flutter clean && flutter pub get

# Executar testes
flutter test

# Análise de código
flutter analyze

# Build para produção
flutter build apk --release
flutter build ios --release
```

### Padrões de Código

- **Nomenclatura**: camelCase para variáveis, PascalCase para classes
- **Estrutura**: Clean Architecture
- **Documentação**: Comentários em português
- **Testes**: Cobertura mínima de 80%

## 📊 Funcionalidades Offline

### Armazenamento Local
- **Hive**: Banco NoSQL local para metadados
- **Path Provider**: Armazenamento de arquivos
- **Shared Preferences**: Configurações do usuário

### Sincronização
- **WorkManager**: Sincronização em background
- **Connectivity Plus**: Monitoramento de conexão
- **Dio**: Cliente HTTP com retry automático

### Enfileiramento
- **Ações Pendentes**: CRUD, curtidas, comentários
- **Retry Logic**: Tentativas automáticas
- **Resolução de Conflitos**: Last-write-wins

## 🔒 Segurança e Privacidade

### Autenticação
- **Sessões Anônimas**: Sem login obrigatório
- **JWT**: Tokens temporários
- **Moderação**: Sistema de moderadores

### Dados
- **Validação**: Sanitização de entrada
- **Rate Limiting**: Proteção contra spam
- **Criptografia**: Dados sensíveis protegidos

## 📈 Performance

### Otimizações
- **Lazy Loading**: Carregamento sob demanda
- **Caching**: Cache inteligente de dados
- **Compressão**: Imagens otimizadas
- **Pagination**: Listas paginadas

### Métricas
- **Tempo de Abertura**: < 2 segundos
- **Uso de Memória**: < 100MB
- **Tamanho do App**: < 50MB
- **Bateria**: Otimizado para baixo consumo

## 🧪 Testes

### Estratégia de Testes
- **Unit Tests**: Lógica de negócio
- **Widget Tests**: Componentes de UI
- **Integration Tests**: Fluxos completos
- **Golden Tests**: Comparação visual

### Executar Testes
```bash
# Todos os testes
flutter test

# Testes específicos
flutter test test/models/content_test.dart

# Testes com cobertura
flutter test --coverage
```

## 🚀 Deploy

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Backend
```bash
# Heroku
git push heroku main

# Docker
docker build -t nosaber-backend .
docker run -p 3000:3000 nosaber-backend
```

## 🤝 Contribuição

### Como Contribuir
1. Fork o projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

### Padrões de Commit
```
feat: adiciona nova funcionalidade
fix: corrige bug
docs: atualiza documentação
style: formatação de código
refactor: refatoração de código
test: adiciona testes
chore: tarefas de manutenção
```

## 📄 Licença

Este projeto está licenciado sob a Licença MIT - veja o arquivo [LICENSE](LICENSE) para detalhes.

## 👥 Equipe

- **Desenvolvedor Principal**: [Seu Nome]
- **Designer**: [Nome do Designer]
- **Contribuidores**: [Lista de contribuidores]

## 📞 Suporte

- **Email**: suporte@nosaber.com
- **Issues**: [GitHub Issues](https://github.com/seu-usuario/nosaber/issues)
- **Documentação**: [Wiki do Projeto](https://github.com/seu-usuario/nosaber/wiki)

## 🗺️ Roadmap

### Versão 1.1
- [ ] Sistema de notificações push
- [ ] Modo de estudo em grupo
- [ ] Integração com professores
- [ ] Exportação de conteúdos

### Versão 1.2
- [ ] IA para recomendação de conteúdos
- [ ] Sistema de badges e gamificação
- [ ] Análise de progresso
- [ ] Integração com calendário

### Versão 2.0
- [ ] Versão web
- [ ] API pública
- [ ] Marketplace de conteúdos
- [ ] Integração com LMS

---

<div align="center">
  <p>Feito com ❤️ para democratizar o acesso ao conhecimento educacional</p>
  <p>⭐ Se este projeto te ajudou, considere dar uma estrela!</p>
</div>