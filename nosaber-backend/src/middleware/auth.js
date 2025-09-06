// const jwt = require('jsonwebtoken');
const { Moderator } = require('../models');

// Middleware para verificar se o usuário é moderador
const isModerator = async (req, res, next) => {
  try {
    const userName = req.body.userName || req.params.userName || req.query.userName;

    if (!userName) {
      return res.status(400).json({
        success: false,
        message: 'Nome de usuário é obrigatório'
      });
    }

    const moderator = await Moderator.isModerator(userName);

    if (!moderator) {
      return res.status(403).json({
        success: false,
        message: 'Acesso negado. Usuário não é moderador.'
      });
    }

    req.moderator = moderator;
    next();
  } catch (error) {
    console.error('Erro no middleware de moderação:', error);
    res.status(500).json({
      success: false,
      message: 'Erro interno do servidor'
    });
  }
};

// Middleware para verificar permissões específicas
const hasPermission = (permission) => {
  return async (req, res, next) => {
    try {
      const userName = req.body.userName || req.params.userName || req.query.userName;

      if (!userName) {
        return res.status(400).json({
          success: false,
          message: 'Nome de usuário é obrigatório'
        });
      }

      const hasPermissionResult = await Moderator.hasPermission(userName, permission);

      if (!hasPermissionResult) {
        return res.status(403).json({
          success: false,
          message: `Acesso negado. Permissão '${permission}' necessária.`
        });
      }

      next();
    } catch (error) {
      console.error('Erro no middleware de permissão:', error);
      res.status(500).json({
        success: false,
        message: 'Erro interno do servidor'
      });
    }
  };
};

// Middleware para validar dados de entrada
const validateUserData = (req, res, next) => {
  const { userName } = req.body;

  if (!userName || userName.trim().length < 2) {
    return res.status(400).json({
      success: false,
      message: 'Nome de usuário deve ter pelo menos 2 caracteres'
    });
  }

  // Sanitizar nome de usuário
  req.body.userName = userName.trim();
  next();
};

// Middleware para rate limiting por usuário
const userRateLimit = (maxRequests = 100, windowMs = 15 * 60 * 1000) => {
  const requests = new Map();

  return (req, res, next) => {
    const userName = req.body.userName || req.params.userName || req.query.userName;

    if (!userName) {
      return next();
    }

    const now = Date.now();
    const userRequests = requests.get(userName) || [];

    // Remover requisições antigas
    const validRequests = userRequests.filter(time => now - time < windowMs);

    if (validRequests.length >= maxRequests) {
      return res.status(429).json({
        success: false,
        message: 'Muitas requisições. Tente novamente mais tarde.'
      });
    }

    validRequests.push(now);
    requests.set(userName, validRequests);

    next();
  };
};

module.exports = {
  isModerator,
  hasPermission,
  validateUserData,
  userRateLimit
};
