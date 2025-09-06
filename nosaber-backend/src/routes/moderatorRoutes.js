const express = require('express');
const router = express.Router();
const moderatorController = require('../controllers/moderatorController');
const {
  validateModerator,
  sanitizeStrings
} = require('../middleware/validation');
const { isModerator } = require('../middleware/auth');

// Rotas de moderadores
router.get('/',
  isModerator,
  moderatorController.getModerators
);

router.get('/:userName',
  sanitizeStrings,
  moderatorController.isModerator
);

router.get('/:userName/permissions',
  sanitizeStrings,
  moderatorController.checkPermissions
);

router.post('/',
  isModerator,
  validateModerator,
  sanitizeStrings,
  moderatorController.addModerator
);

router.put('/:userName',
  isModerator,
  validateModerator,
  sanitizeStrings,
  moderatorController.updateModerator
);

router.put('/:userName/permissions',
  isModerator,
  sanitizeStrings,
  moderatorController.setPermissions
);

router.delete('/:userName',
  isModerator,
  moderatorController.removeModerator
);

module.exports = router;
