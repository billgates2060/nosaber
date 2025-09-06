const { Moderator } = require('../models');
const { asyncHandler } = require('../middleware/errorHandler');

// GET /api/moderators - Listar todos os moderadores
const getModerators = asyncHandler(async (req, res) => {
  const moderators = await Moderator.getAllModerators();

  res.json({
    success: true,
    data: moderators
  });
});

// GET /api/moderators/:userName - Verificar se usuário é moderador
const isModerator = asyncHandler(async (req, res) => {
  const { userName } = req.params;

  const moderator = await Moderator.isModerator(userName);

  res.json({
    success: true,
    data: {
      userName,
      isModerator: !!moderator,
      permissions: moderator?.permissions || null
    }
  });
});

// POST /api/moderators - Adicionar moderador
const addModerator = asyncHandler(async (req, res) => {
  const { userName, permissions, addedBy } = req.body;

  const [moderator, created] = await Moderator.addModerator(userName, addedBy);

  if (!created) {
    // Se já existe, reativar
    await moderator.update({
      is_active: true,
      permissions: permissions || moderator.permissions
    });
  } else {
    // Se é novo, definir permissões
    if (permissions) {
      await moderator.update({ permissions });
    }
  }

  res.status(201).json({
    success: true,
    data: moderator,
    message: 'Moderador adicionado com sucesso'
  });
});

// PUT /api/moderators/:userName - Atualizar permissões do moderador
const updateModerator = asyncHandler(async (req, res) => {
  const { userName } = req.params;
  const { permissions } = req.body;

  const moderator = await Moderator.findOne({
    where: { user_name: userName }
  });

  if (!moderator) {
    return res.status(404).json({
      success: false,
      message: 'Moderador não encontrado'
    });
  }

  await moderator.update({ permissions });

  res.json({
    success: true,
    data: moderator,
    message: 'Permissões atualizadas com sucesso'
  });
});

// DELETE /api/moderators/:userName - Remover moderador
const removeModerator = asyncHandler(async (req, res) => {
  const { userName } = req.params;

  const moderator = await Moderator.findOne({
    where: { user_name: userName }
  });

  if (!moderator) {
    return res.status(404).json({
      success: false,
      message: 'Moderador não encontrado'
    });
  }

  await Moderator.removeModerator(userName);

  res.json({
    success: true,
    message: 'Moderador removido com sucesso'
  });
});

// GET /api/moderators/:userName/permissions - Verificar permissões específicas
const checkPermissions = asyncHandler(async (req, res) => {
  const { userName } = req.params;
  const { permission } = req.query;

  if (!permission) {
    return res.status(400).json({
      success: false,
      message: 'Permissão é obrigatória'
    });
  }

  const hasPermission = await Moderator.hasPermission(userName, permission);

  res.json({
    success: true,
    data: {
      userName,
      permission,
      hasPermission
    }
  });
});

// POST /api/moderators/:userName/permissions - Definir permissões específicas
const setPermissions = asyncHandler(async (req, res) => {
  const { userName } = req.params;
  const { permissions } = req.body;

  const moderator = await Moderator.findOne({
    where: { user_name: userName }
  });

  if (!moderator) {
    return res.status(404).json({
      success: false,
      message: 'Moderador não encontrado'
    });
  }

  const currentPermissions = moderator.permissions || {};
  const updatedPermissions = { ...currentPermissions, ...permissions };

  await moderator.update({ permissions: updatedPermissions });

  res.json({
    success: true,
    data: moderator,
    message: 'Permissões atualizadas com sucesso'
  });
});

module.exports = {
  getModerators,
  isModerator,
  addModerator,
  updateModerator,
  removeModerator,
  checkPermissions,
  setPermissions
};
