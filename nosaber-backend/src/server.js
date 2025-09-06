const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const compression = require('compression');
const rateLimit = require('express-rate-limit');
require('dotenv').config();

// Importar configurações e middlewares
const { testConnection, syncDatabase, closeConnection } = require('./config/database');
const { errorHandler, notFound, errorLogger } = require('./middleware/errorHandler');
const { sanitizeStrings } = require('./middleware/validation');

// Importar rotas
const routes = require('./routes');

// Criar aplicação Express
const app = express();

// Configurações de segurança
app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ['\'self\''],
      styleSrc: ['\'self\'', '\'unsafe-inline\''],
      scriptSrc: ['\'self\''],
      imgSrc: ['\'self\'', 'data:', 'https:']
    }
  },
  crossOriginEmbedderPolicy: false
}));

// Configurações de CORS
app.use(cors({
  origin: process.env.ALLOWED_ORIGINS?.split(',') || ['http://localhost:3000', 'http://localhost:8080'],
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With']
}));

// Middleware de compressão
app.use(compression());

// Middleware de logging
if (process.env.NODE_ENV === 'development') {
  app.use(morgan('dev'));
} else {
  app.use(morgan('combined'));
}

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutos
  max: process.env.RATE_LIMIT_MAX || 100, // limite de requisições por IP
  message: {
    success: false,
    message: 'Muitas requisições deste IP, tente novamente em 15 minutos.'
  },
  standardHeaders: true,
  legacyHeaders: false
});

app.use('/api/', limiter);

// Middleware para parsing de JSON
app.use(express.json({
  limit: '10mb',
  verify: (req, res, buf) => {
    try {
      JSON.parse(buf);
    } catch (e) {
      res.status(400).json({
        success: false,
        message: 'JSON inválido'
      });
      throw new Error('Invalid JSON');
    }
  }
}));

// Middleware para parsing de URL encoded
app.use(express.urlencoded({
  extended: true,
  limit: '10mb'
}));

// Middleware de sanitização
app.use(sanitizeStrings);

// Middleware para servir arquivos estáticos
app.use('/uploads', express.static('uploads'));

// Configurar rotas
app.use('/api', routes);

// Middleware para rotas não encontradas
app.use(notFound);

// Middleware de tratamento de erros
app.use(errorLogger);
app.use(errorHandler);

// Configurações do servidor
const PORT = process.env.PORT || 3000;
const HOST = process.env.HOST || '0.0.0.0';

// Função para inicializar o servidor
const startServer = async () => {
  try {
    // Testar conexão com banco de dados
    await testConnection();

    // Sincronizar modelos
    await syncDatabase();

    // Iniciar servidor
    const server = app.listen(PORT, HOST, () => {
      console.log(`🚀 Servidor NoSaber rodando em http://${HOST}:${PORT}`);
      console.log(`📚 API disponível em http://${HOST}:${PORT}/api`);
      console.log(`🏥 Health check em http://${HOST}:${PORT}/api/health`);
      console.log(`🌍 Ambiente: ${process.env.NODE_ENV || 'development'}`);
    });

    // Configurar graceful shutdown
    const gracefulShutdown = async (signal) => {
      console.log(`\n${signal} recebido. Iniciando shutdown graceful...`);

      server.close(async () => {
        console.log('🔌 Servidor HTTP fechado.');

        try {
          await closeConnection();
          console.log('✅ Shutdown concluído.');
          process.exit(0);
        } catch (error) {
          console.error('❌ Erro durante shutdown:', error);
          process.exit(1);
        }
      });
    };

    // Capturar sinais de shutdown
    process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
    process.on('SIGINT', () => gracefulShutdown('SIGINT'));

    // Capturar erros não tratados
    process.on('uncaughtException', (error) => {
      console.error('❌ Erro não capturado:', error);
      process.exit(1);
    });

    process.on('unhandledRejection', (reason, _promise) => {
      console.error('❌ Promise rejeitada não tratada:', reason);
      process.exit(1);
    });

  } catch (error) {
    console.error('❌ Erro ao iniciar servidor:', error);
    process.exit(1);
  }
};

// Iniciar servidor apenas se este arquivo for executado diretamente
if (require.main === module) {
  startServer();
}

module.exports = app;
