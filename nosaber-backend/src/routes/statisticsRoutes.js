const express = require('express');
const router = express.Router();
const statisticsController = require('../controllers/statisticsController');
const { sanitizeStrings } = require('../middleware/validation');

// Rotas de estatísticas
router.get('/',
  sanitizeStrings,
  statisticsController.getStatistics
);

router.get('/health',
  statisticsController.getHealthCheck
);

router.get('/contents',
  sanitizeStrings,
  statisticsController.getContentStatistics
);

router.get('/users',
  sanitizeStrings,
  statisticsController.getUserStatistics
);

router.get('/disciplines',
  sanitizeStrings,
  statisticsController.getDisciplineStatistics
);

module.exports = router;
