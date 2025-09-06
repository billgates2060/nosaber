const express = require('express');
const router = express.Router();
const disciplineController = require('../controllers/disciplineController');
const {
  validatePagination,
  sanitizeStrings
} = require('../middleware/validation');
const { isModerator } = require('../middleware/auth');

// Rotas públicas de disciplinas
router.get('/',
  sanitizeStrings,
  disciplineController.getDisciplines
);

router.get('/popular',
  validatePagination,
  disciplineController.getPopularDisciplines
);

router.get('/statistics',
  disciplineController.getDisciplineStatistics
);

router.get('/:id',
  sanitizeStrings,
  disciplineController.getDiscipline
);

router.get('/:id/contents',
  validatePagination,
  disciplineController.getDisciplineContents
);

// Rotas protegidas (apenas moderadores)
router.post('/',
  isModerator,
  sanitizeStrings,
  disciplineController.createDiscipline
);

router.put('/:id',
  isModerator,
  sanitizeStrings,
  disciplineController.updateDiscipline
);

router.delete('/:id',
  isModerator,
  disciplineController.deleteDiscipline
);

module.exports = router;
