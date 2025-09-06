const { Content, Comment, Discipline } = require('../models');
const { asyncHandler } = require('../middleware/errorHandler');

// GET /api/contents - Listar conteúdos
const getContents = asyncHandler(async (req, res) => {
  const { page = 1, limit = 20, discipline, search } = req.query;
  const offset = (page - 1) * limit;

  let whereClause = { is_active: true };

  // Filtro por disciplina
  if (discipline) {
    whereClause.discipline = discipline;
  }

  // Busca por texto
  if (search) {
    whereClause = {
      ...whereClause,
      [require('sequelize').Op.or]: [
        { title: { [require('sequelize').Op.iLike]: `%${search}%` } },
        { description: { [require('sequelize').Op.iLike]: `%${search}%` } }
      ]
    };
  }

  const { count, rows: contents } = await Content.findAndCountAll({
    where: whereClause,
    include: [
      {
        model: Comment,
        as: 'comments',
        where: { is_active: true },
        required: false
      }
    ],
    order: [['created_at', 'DESC']],
    limit: parseInt(limit, 10),
    offset: parseInt(offset, 10)
  });

  res.json({
    success: true,
    data: contents,
    pagination: {
      page: parseInt(page, 10),
      limit: parseInt(limit, 10),
      total: count,
      pages: Math.ceil(count / limit)
    }
  });
});

// GET /api/contents/:id - Obter conteúdo específico
const getContent = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const content = await Content.findOne({
    where: { id, is_active: true },
    include: [
      {
        model: Comment,
        as: 'comments',
        where: { is_active: true },
        required: false,
        order: [['created_at', 'ASC']]
      }
    ]
  });

  if (!content) {
    return res.status(404).json({
      success: false,
      message: 'Conteúdo não encontrado'
    });
  }

  res.json({
    success: true,
    data: content
  });
});

// POST /api/contents - Criar novo conteúdo
const createContent = asyncHandler(async (req, res) => {
  const contentData = req.body;

  const content = await Content.create(contentData);

  // Incrementar contador de disciplina
  await Discipline.incrementContentCount(contentData.discipline);

  res.status(201).json({
    success: true,
    data: content,
    message: 'Conteúdo criado com sucesso'
  });
});

// PUT /api/contents/:id - Atualizar conteúdo
const updateContent = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const updateData = req.body;

  const content = await Content.findOne({
    where: { id, is_active: true }
  });

  if (!content) {
    return res.status(404).json({
      success: false,
      message: 'Conteúdo não encontrado'
    });
  }

  // Verificar se o usuário pode editar
  if (content.user_name !== updateData.userName) {
    return res.status(403).json({
      success: false,
      message: 'Você só pode editar seus próprios conteúdos'
    });
  }

  await content.update(updateData);

  res.json({
    success: true,
    data: content,
    message: 'Conteúdo atualizado com sucesso'
  });
});

// DELETE /api/contents/:id - Excluir conteúdo
const deleteContent = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { userName } = req.body;

  const content = await Content.findOne({
    where: { id, is_active: true }
  });

  if (!content) {
    return res.status(404).json({
      success: false,
      message: 'Conteúdo não encontrado'
    });
  }

  // Verificar se o usuário pode excluir
  if (content.user_name !== userName) {
    return res.status(403).json({
      success: false,
      message: 'Você só pode excluir seus próprios conteúdos'
    });
  }

  // Soft delete
  await content.update({ is_active: false });

  // Decrementar contador de disciplina
  await Discipline.decrementContentCount(content.discipline);

  res.json({
    success: true,
    message: 'Conteúdo excluído com sucesso'
  });
});

// POST /api/contents/:id/like - Curtir conteúdo
const likeContent = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { userName } = req.body;

  const content = await Content.findOne({
    where: { id, is_active: true }
  });

  if (!content) {
    return res.status(404).json({
      success: false,
      message: 'Conteúdo não encontrado'
    });
  }

  if (content.isLikedBy(userName)) {
    return res.status(400).json({
      success: false,
      message: 'Você já curtiu este conteúdo'
    });
  }

  await content.incrementLikes(userName);

  res.json({
    success: true,
    data: content,
    message: 'Conteúdo curtido com sucesso'
  });
});

// DELETE /api/contents/:id/like - Descurtir conteúdo
const unlikeContent = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { userName } = req.body;

  const content = await Content.findOne({
    where: { id, is_active: true }
  });

  if (!content) {
    return res.status(404).json({
      success: false,
      message: 'Conteúdo não encontrado'
    });
  }

  if (!content.isLikedBy(userName)) {
    return res.status(400).json({
      success: false,
      message: 'Você não curtiu este conteúdo'
    });
  }

  await content.decrementLikes(userName);

  res.json({
    success: true,
    data: content,
    message: 'Curtida removida com sucesso'
  });
});

// GET /api/contents/popular - Conteúdos populares
const getPopularContents = asyncHandler(async (req, res) => {
  const { limit = 10 } = req.query;

  const contents = await Content.getPopularContents(parseInt(limit, 10));

  res.json({
    success: true,
    data: contents
  });
});

// GET /api/contents/recent - Conteúdos recentes
const getRecentContents = asyncHandler(async (req, res) => {
  const { limit = 10 } = req.query;

  const contents = await Content.getRecentContents(parseInt(limit, 10));

  res.json({
    success: true,
    data: contents
  });
});

// GET /api/contents/user/:userName - Conteúdos do usuário
const getUserContents = asyncHandler(async (req, res) => {
  const { userName } = req.params;

  const contents = await Content.getUserContents(userName);

  res.json({
    success: true,
    data: contents
  });
});

// GET /api/contents/discipline/:discipline - Conteúdos por disciplina
const getContentsByDiscipline = asyncHandler(async (req, res) => {
  const { discipline } = req.params;
  const { page = 1, limit = 20 } = req.query;

  const result = await Content.getByDiscipline(
    discipline,
    parseInt(limit, 10),
    (parseInt(page, 10) - 1) * parseInt(limit, 10)
  );

  res.json({
    success: true,
    data: result.rows,
    pagination: {
      page: parseInt(page, 10),
      limit: parseInt(limit, 10),
      total: result.count,
      pages: Math.ceil(result.count / limit)
    }
  });
});

module.exports = {
  getContents,
  getContent,
  createContent,
  updateContent,
  deleteContent,
  likeContent,
  unlikeContent,
  getPopularContents,
  getRecentContents,
  getUserContents,
  getContentsByDiscipline
};
