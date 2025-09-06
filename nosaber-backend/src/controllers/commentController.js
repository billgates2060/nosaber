const { Comment, Content } = require('../models');
const { asyncHandler } = require('../middleware/errorHandler');

// POST /api/contents/:contentId/comments - Adicionar comentário
const addComment = asyncHandler(async (req, res) => {
  const { contentId } = req.params;
  const { text, userName } = req.body;

  // Verificar se o conteúdo existe
  const content = await Content.findOne({
    where: { id: contentId, is_active: true }
  });

  if (!content) {
    return res.status(404).json({
      success: false,
      message: 'Conteúdo não encontrado'
    });
  }

  const comment = await Comment.create({
    content_id: contentId,
    text,
    user_name: userName
  });

  res.status(201).json({
    success: true,
    data: comment,
    message: 'Comentário adicionado com sucesso'
  });
});

// GET /api/contents/:contentId/comments - Listar comentários de um conteúdo
const getComments = asyncHandler(async (req, res) => {
  const { contentId } = req.params;
  const { page = 1, limit = 20 } = req.query;

  // Verificar se o conteúdo existe
  const content = await Content.findOne({
    where: { id: contentId, is_active: true }
  });

  if (!content) {
    return res.status(404).json({
      success: false,
      message: 'Conteúdo não encontrado'
    });
  }

  const offset = (page - 1) * limit;

  const { count, rows: comments } = await Comment.findAndCountAll({
    where: {
      content_id: contentId,
      is_active: true
    },
    order: [['created_at', 'ASC']],
    limit: parseInt(limit, 10),
    offset: parseInt(offset, 10)
  });

  res.json({
    success: true,
    data: comments,
    pagination: {
      page: parseInt(page, 10),
      limit: parseInt(limit, 10),
      total: count,
      pages: Math.ceil(count / limit)
    }
  });
});

// PUT /api/comments/:id - Atualizar comentário
const updateComment = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { text, userName } = req.body;

  const comment = await Comment.findOne({
    where: { id, is_active: true }
  });

  if (!comment) {
    return res.status(404).json({
      success: false,
      message: 'Comentário não encontrado'
    });
  }

  // Verificar se o usuário pode editar
  if (comment.user_name !== userName) {
    return res.status(403).json({
      success: false,
      message: 'Você só pode editar seus próprios comentários'
    });
  }

  await comment.update({ text });

  res.json({
    success: true,
    data: comment,
    message: 'Comentário atualizado com sucesso'
  });
});

// DELETE /api/comments/:id - Excluir comentário
const deleteComment = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { userName } = req.body;

  const comment = await Comment.findOne({
    where: { id, is_active: true }
  });

  if (!comment) {
    return res.status(404).json({
      success: false,
      message: 'Comentário não encontrado'
    });
  }

  // Verificar se o usuário pode excluir
  if (comment.user_name !== userName) {
    return res.status(403).json({
      success: false,
      message: 'Você só pode excluir seus próprios comentários'
    });
  }

  // Soft delete
  await comment.update({ is_active: false });

  res.json({
    success: true,
    message: 'Comentário excluído com sucesso'
  });
});

// GET /api/comments/user/:userName - Comentários do usuário
const getUserComments = asyncHandler(async (req, res) => {
  const { userName } = req.params;
  const { page = 1, limit = 20 } = req.query;

  const offset = (page - 1) * limit;

  const { count, rows: comments } = await Comment.findAndCountAll({
    where: {
      user_name: userName,
      is_active: true
    },
    include: [
      {
        model: Content,
        as: 'content',
        attributes: ['id', 'title', 'discipline']
      }
    ],
    order: [['created_at', 'DESC']],
    limit: parseInt(limit, 10),
    offset: parseInt(offset, 10)
  });

  res.json({
    success: true,
    data: comments,
    pagination: {
      page: parseInt(page, 10),
      limit: parseInt(limit, 10),
      total: count,
      pages: Math.ceil(count / limit)
    }
  });
});

// GET /api/comments/recent - Comentários recentes
const getRecentComments = asyncHandler(async (req, res) => {
  const { limit = 10 } = req.query;

  const comments = await Comment.getRecentComments(parseInt(limit, 10));

  res.json({
    success: true,
    data: comments
  });
});

module.exports = {
  addComment,
  getComments,
  updateComment,
  deleteComment,
  getUserComments,
  getRecentComments
};
