const { Content, Comment, Discipline, Moderator } = require('../models');
const { asyncHandler } = require('../middleware/errorHandler');
const { Op } = require('sequelize');

// GET /api/statistics - Estatísticas gerais
const getStatistics = asyncHandler(async (req, res) => {
  const [
    totalContents,
    totalComments,
    totalModerators,
    disciplineStats,
    recentActivity,
    topContributors
  ] = await Promise.all([
    // Total de conteúdos
    Content.count({ where: { is_active: true } }),

    // Total de comentários
    Comment.count({ where: { is_active: true } }),

    // Total de moderadores
    Moderator.count({ where: { is_active: true } }),

    // Estatísticas por disciplina
    Discipline.getStatistics(),

    // Atividade recente (últimos 7 dias)
    getRecentActivity(),

    // Top contribuidores
    getTopContributors()
  ]);

  // Calcular total de curtidas
  const contentsWithLikes = await Content.findAll({
    where: { is_active: true },
    attributes: ['likes']
  });

  const totalLikes = contentsWithLikes.reduce((sum, content) => sum + content.likes, 0);

  res.json({
    success: true,
    data: {
      overview: {
        totalContents,
        totalComments,
        totalLikes,
        totalModerators
      },
      disciplineCounts: disciplineStats.reduce((acc, discipline) => {
        acc[discipline.id] = discipline.content_count;
        return acc;
      }, {}),
      recentActivity,
      topContributors
    }
  });
});

// GET /api/statistics/contents - Estatísticas de conteúdos
const getContentStatistics = asyncHandler(async (req, res) => {
  const { period = '30' } = req.query; // dias
  const daysAgo = new Date();
  daysAgo.setDate(daysAgo.getDate() - parseInt(period, 10));

  const [
    totalContents,
    contentsThisPeriod,
    popularContents,
    recentContents
  ] = await Promise.all([
    Content.count({ where: { is_active: true } }),
    Content.count({
      where: {
        is_active: true,
        created_at: { [Op.gte]: daysAgo }
      }
    }),
    Content.getPopularContents(10),
    Content.getRecentContents(10)
  ]);

  res.json({
    success: true,
    data: {
      total: totalContents,
      thisPeriod: contentsThisPeriod,
      popular: popularContents,
      recent: recentContents
    }
  });
});

// GET /api/statistics/users - Estatísticas de usuários
const getUserStatistics = asyncHandler(async (req, res) => {
  const [
    topContributors,
    activeUsers,
    moderators
  ] = await Promise.all([
    getTopContributors(),
    getActiveUsers(),
    Moderator.getAllModerators()
  ]);

  res.json({
    success: true,
    data: {
      topContributors,
      activeUsers,
      moderators: moderators.map(mod => ({
        userName: mod.user_name,
        permissions: mod.permissions,
        addedAt: mod.created_at
      }))
    }
  });
});

// GET /api/statistics/disciplines - Estatísticas de disciplinas
const getDisciplineStatistics = asyncHandler(async (req, res) => {
  const disciplineStats = await Discipline.getStatistics();

  res.json({
    success: true,
    data: disciplineStats
  });
});

// Funções auxiliares
const getRecentActivity = async () => {
  const daysAgo = new Date();
  daysAgo.setDate(daysAgo.getDate() - 7);

  const [contents, comments] = await Promise.all([
    Content.count({
      where: {
        is_active: true,
        created_at: { [Op.gte]: daysAgo }
      }
    }),
    Comment.count({
      where: {
        is_active: true,
        created_at: { [Op.gte]: daysAgo }
      }
    })
  ]);

  return {
    contents,
    comments,
    period: '7 dias'
  };
};

const getTopContributors = async () => {
  const contributors = await Content.findAll({
    where: { is_active: true },
    attributes: [
      'user_name',
      [Content.sequelize.fn('COUNT', Content.sequelize.col('id')), 'content_count'],
      [Content.sequelize.fn('SUM', Content.sequelize.col('likes')), 'total_likes']
    ],
    group: ['user_name'],
    order: [[Content.sequelize.literal('content_count'), 'DESC']],
    limit: 10,
    raw: true
  });

  return contributors.map(contributor => ({
    userName: contributor.user_name,
    contentCount: parseInt(contributor.content_count, 10),
    totalLikes: parseInt(contributor.total_likes, 10) || 0
  }));
};

const getActiveUsers = async () => {
  const daysAgo = new Date();
  daysAgo.setDate(daysAgo.getDate() - 30);

  const activeUsers = await Content.findAll({
    where: {
      is_active: true,
      created_at: { [Op.gte]: daysAgo }
    },
    attributes: [
      'user_name',
      [Content.sequelize.fn('COUNT', Content.sequelize.col('id')), 'activity_count']
    ],
    group: ['user_name'],
    order: [[Content.sequelize.literal('activity_count'), 'DESC']],
    limit: 20,
    raw: true
  });

  return activeUsers.map(user => ({
    userName: user.user_name,
    activityCount: parseInt(user.activity_count, 10)
  }));
};

// GET /api/statistics/health - Health check
const getHealthCheck = asyncHandler(async (req, res) => {
  const startTime = Date.now();

  try {
    // Testar conexão com banco
    await Content.sequelize.authenticate();

    const responseTime = Date.now() - startTime;

    res.json({
      success: true,
      data: {
        status: 'healthy',
        timestamp: new Date().toISOString(),
        responseTime: `${responseTime}ms`,
        database: 'connected',
        version: process.env.npm_package_version || '1.0.0'
      }
    });
  } catch (error) {
    res.status(503).json({
      success: false,
      data: {
        status: 'unhealthy',
        timestamp: new Date().toISOString(),
        database: 'disconnected',
        error: error.message
      }
    });
  }
});

module.exports = {
  getStatistics,
  getContentStatistics,
  getUserStatistics,
  getDisciplineStatistics,
  getHealthCheck
};
