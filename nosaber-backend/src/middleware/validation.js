const Joi = require('joi');

// Esquemas de validação
const schemas = {
  content: Joi.object({
    title: Joi.string().min(3).max(200).required().messages({
      'string.min': 'Título deve ter pelo menos 3 caracteres',
      'string.max': 'Título deve ter no máximo 200 caracteres',
      'any.required': 'Título é obrigatório'
    }),
    description: Joi.string().min(10).max(2000).required().messages({
      'string.min': 'Descrição deve ter pelo menos 10 caracteres',
      'string.max': 'Descrição deve ter no máximo 2000 caracteres',
      'any.required': 'Descrição é obrigatória'
    }),
    discipline: Joi.string().valid(
      'matematica', 'portugues', 'ciencias', 'historia', 'geografia',
      'fisica', 'quimica', 'biologia', 'ingles', 'filosofia',
      'sociologia', 'artes', 'educacao_fisica', 'outros'
    ).required().messages({
      'any.only': 'Disciplina inválida',
      'any.required': 'Disciplina é obrigatória'
    }),
    fileUrl: Joi.string().uri().optional().messages({
      'string.uri': 'URL do arquivo inválida'
    }),
    fileName: Joi.string().max(255).optional(),
    fileType: Joi.string().max(50).optional(),
    fileSize: Joi.number().integer().min(0).optional(),
    userName: Joi.string().min(2).max(100).required().messages({
      'string.min': 'Nome de usuário deve ter pelo menos 2 caracteres',
      'string.max': 'Nome de usuário deve ter no máximo 100 caracteres',
      'any.required': 'Nome de usuário é obrigatório'
    }),
    classGroup: Joi.string().max(50).optional()
  }),

  comment: Joi.object({
    text: Joi.string().min(1).max(1000).required().messages({
      'string.min': 'Comentário não pode estar vazio',
      'string.max': 'Comentário deve ter no máximo 1000 caracteres',
      'any.required': 'Texto do comentário é obrigatório'
    }),
    userName: Joi.string().min(2).max(100).required().messages({
      'string.min': 'Nome de usuário deve ter pelo menos 2 caracteres',
      'string.max': 'Nome de usuário deve ter no máximo 100 caracteres',
      'any.required': 'Nome de usuário é obrigatório'
    })
  }),

  like: Joi.object({
    userName: Joi.string().min(2).max(100).required().messages({
      'string.min': 'Nome de usuário deve ter pelo menos 2 caracteres',
      'string.max': 'Nome de usuário deve ter no máximo 100 caracteres',
      'any.required': 'Nome de usuário é obrigatório'
    })
  }),

  moderator: Joi.object({
    userName: Joi.string().min(2).max(100).required().messages({
      'string.min': 'Nome de usuário deve ter pelo menos 2 caracteres',
      'string.max': 'Nome de usuário deve ter no máximo 100 caracteres',
      'any.required': 'Nome de usuário é obrigatório'
    }),
    permissions: Joi.object({
      delete_content: Joi.boolean().optional(),
      moderate_comments: Joi.boolean().optional(),
      view_analytics: Joi.boolean().optional()
    }).optional()
  }),

  search: Joi.object({
    query: Joi.string().min(1).max(100).optional(),
    discipline: Joi.string().valid(
      'matematica', 'portugues', 'ciencias', 'historia', 'geografia',
      'fisica', 'quimica', 'biologia', 'ingles', 'filosofia',
      'sociologia', 'artes', 'educacao_fisica', 'outros'
    ).optional(),
    page: Joi.number().integer().min(1).default(1),
    limit: Joi.number().integer().min(1).max(100).default(20)
  }),

  pagination: Joi.object({
    page: Joi.number().integer().min(1).default(1),
    limit: Joi.number().integer().min(1).max(100).default(20)
  })
};

// Middleware de validação genérico
const validate = (schema, property = 'body') => {
  return (req, res, next) => {
    const { error, value } = schema.validate(req[property], {
      abortEarly: false,
      stripUnknown: true
    });

    if (error) {
      const errors = error.details.map(detail => ({
        field: detail.path.join('.'),
        message: detail.message
      }));

      return res.status(400).json({
        success: false,
        message: 'Dados de entrada inválidos',
        errors
      });
    }

    // Substituir dados validados
    req[property] = value;
    next();
  };
};

// Middlewares específicos
const validateContent = validate(schemas.content);
const validateComment = validate(schemas.comment);
const validateLike = validate(schemas.like);
const validateModerator = validate(schemas.moderator);
const validateSearch = validate(schemas.search, 'query');
const validatePagination = validate(schemas.pagination, 'query');

// Middleware para validar UUID
const validateUUID = (paramName = 'id') => {
  return (req, res, next) => {
    const uuid = req.params[paramName];
    const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

    if (!uuid || !uuidRegex.test(uuid)) {
      return res.status(400).json({
        success: false,
        message: `ID inválido: ${paramName}`
      });
    }

    next();
  };
};

// Middleware para sanitizar strings
const sanitizeStrings = (req, res, next) => {
  const sanitize = (obj) => {
    if (typeof obj === 'string') {
      return obj.trim().replace(/[<>]/g, '');
    }
    if (typeof obj === 'object' && obj !== null) {
      for (const key in obj) {
        if (typeof obj[key] === 'string') {
          obj[key] = sanitize(obj[key]);
        } else if (typeof obj[key] === 'object') {
          sanitize(obj[key]);
        }
      }
    }
    return obj;
  };

  if (req.body) {
    req.body = sanitize(req.body);
  }
  if (req.query) {
    req.query = sanitize(req.query);
  }

  next();
};

module.exports = {
  schemas,
  validate,
  validateContent,
  validateComment,
  validateLike,
  validateModerator,
  validateSearch,
  validatePagination,
  validateUUID,
  sanitizeStrings
};
