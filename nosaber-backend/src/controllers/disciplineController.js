const { Discipline, Content } = require('../models');
const { asyncHandler } = require('../middleware/errorHandler');

// GET /api/disciplines - Listar todas as disciplinas
const getDisciplines = asyncHandler(async (req, res) => {
  const disciplines = await Discipline.getAllActive();

  res.json({
    success: true,
    data: disciplines
  });
});

// GET /api/disciplines/popular - Disciplinas mais populares
const getPopularDisciplines = asyncHandler(async (req, res) => {
  const { limit = 10 } = req.query;

  const disciplines = await Discipline.getPopular(parseInt(limit, 10));

  res.json({
    success: true,
    data: disciplines
  });
});

// GET /api/disciplines/statistics - Estatísticas das disciplinas
const getDisciplineStatistics = asyncHandler(async (req, res) => {
  const statistics = await Discipline.getStatistics();

  res.json({
    success: true,
    data: statistics
  });
});

// GET /api/disciplines/:id - Obter disciplina específica
const getDiscipline = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const discipline = await Discipline.findByPk(id);

  if (!discipline || !discipline.is_active) {
    return res.status(404).json({
      success: false,
      message: 'Disciplina não encontrada'
    });
  }

  res.json({
    success: true,
    data: discipline
  });
});

// POST /api/disciplines - Criar nova disciplina (apenas para administradores)
const createDiscipline = asyncHandler(async (req, res) => {
  const disciplineData = req.body;

  const discipline = await Discipline.create(disciplineData);

  res.status(201).json({
    success: true,
    data: discipline,
    message: 'Disciplina criada com sucesso'
  });
});

// PUT /api/disciplines/:id - Atualizar disciplina
const updateDiscipline = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const updateData = req.body;

  const discipline = await Discipline.findByPk(id);

  if (!discipline) {
    return res.status(404).json({
      success: false,
      message: 'Disciplina não encontrada'
    });
  }

  await discipline.update(updateData);

  res.json({
    success: true,
    data: discipline,
    message: 'Disciplina atualizada com sucesso'
  });
});

// DELETE /api/disciplines/:id - Excluir disciplina (soft delete)
const deleteDiscipline = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const discipline = await Discipline.findByPk(id);

  if (!discipline) {
    return res.status(404).json({
      success: false,
      message: 'Disciplina não encontrada'
    });
  }

  // Verificar se há conteúdos associados
  const contentCount = await Content.count({
    where: {
      discipline: id,
      is_active: true
    }
  });

  if (contentCount > 0) {
    return res.status(400).json({
      success: false,
      message: 'Não é possível excluir disciplina com conteúdos associados'
    });
  }

  await discipline.update({ is_active: false });

  res.json({
    success: true,
    message: 'Disciplina excluída com sucesso'
  });
});

// GET /api/disciplines/:id/contents - Conteúdos de uma disciplina
const getDisciplineContents = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { page = 1, limit = 20 } = req.query;

  const discipline = await Discipline.findByPk(id);

  if (!discipline || !discipline.is_active) {
    return res.status(404).json({
      success: false,
      message: 'Disciplina não encontrada'
    });
  }

  const offset = (page - 1) * limit;

  const { count, rows: contents } = await Content.findAndCountAll({
    where: {
      discipline: id,
      is_active: true
    },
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

module.exports = {
  getDisciplines,
  getPopularDisciplines,
  getDisciplineStatistics,
  getDiscipline,
  createDiscipline,
  updateDiscipline,
  deleteDiscipline,
  getDisciplineContents
};
