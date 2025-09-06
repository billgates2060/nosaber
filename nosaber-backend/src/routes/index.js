const express = require('express');
const router = express.Router();

// Importar todas as rotas
const contentRoutes = require('./contentRoutes');
const commentRoutes = require('./commentRoutes');
const disciplineRoutes = require('./disciplineRoutes');
const moderatorRoutes = require('./moderatorRoutes');
const statisticsRoutes = require('./statisticsRoutes');

// Rota de health check básico
router.get('/health', (req, res) => {
  res.json({
    success: true,
    message: 'NoSaber API está funcionando',
    timestamp: new Date().toISOString(),
    version: process.env.npm_package_version || '1.0.0'
  });
});

// Rota de informações da API
router.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'NoSaber API - Plataforma colaborativa de conhecimento educacional',
    version: process.env.npm_package_version || '1.0.0',
    endpoints: {
      contents: '/api/contents',
      comments: '/api/comments',
      disciplines: '/api/disciplines',
      moderators: '/api/moderators',
      statistics: '/api/statistics'
    },
    documentation: 'https://github.com/nosaber/api-docs'
  });
});

// Configurar rotas
router.use('/contents', contentRoutes);
router.use('/comments', commentRoutes);
router.use('/disciplines', disciplineRoutes);
router.use('/moderators', moderatorRoutes);
router.use('/statistics', statisticsRoutes);

module.exports = router;
