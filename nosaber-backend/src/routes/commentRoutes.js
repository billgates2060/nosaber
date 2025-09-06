const express = require('express');
const router = express.Router();
const commentController = require('../controllers/commentController');
const {
  validateComment,
  validatePagination,
  validateUUID
} = require('../middleware/validation');
const { validateUserData } = require('../middleware/auth');

// Rotas de comentários
router.get('/recent',
  validatePagination,
  commentController.getRecentComments
);

router.get('/user/:userName',
  validatePagination,
  commentController.getUserComments
);

router.get('/:id',
  validateUUID('id'),
  commentController.getComments
);

router.put('/:id',
  validateUUID('id'),
  validateComment,
  validateUserData,
  commentController.updateComment
);

router.delete('/:id',
  validateUUID('id'),
  validateUserData,
  commentController.deleteComment
);

module.exports = router;
