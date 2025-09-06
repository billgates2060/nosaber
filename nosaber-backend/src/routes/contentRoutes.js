const express = require('express');
const router = express.Router();
const contentController = require('../controllers/contentController');
const commentController = require('../controllers/commentController');
const {
  validateContent,
  validateComment,
  validateLike,
  validateSearch,
  validatePagination,
  validateUUID,
  sanitizeStrings
} = require('../middleware/validation');
const { validateUserData } = require('../middleware/auth');

// Rotas de conteúdos
router.get('/',
  validateSearch,
  validatePagination,
  sanitizeStrings,
  contentController.getContents
);

router.get('/popular',
  validatePagination,
  contentController.getPopularContents
);

router.get('/recent',
  validatePagination,
  contentController.getRecentContents
);

router.get('/search',
  validateSearch,
  contentController.getContents
);

router.get('/discipline/:discipline',
  validatePagination,
  contentController.getContentsByDiscipline
);

router.get('/user/:userName',
  validatePagination,
  contentController.getUserContents
);

router.get('/:id',
  validateUUID('id'),
  contentController.getContent
);

router.post('/',
  validateContent,
  validateUserData,
  contentController.createContent
);

router.put('/:id',
  validateUUID('id'),
  validateContent,
  validateUserData,
  contentController.updateContent
);

router.delete('/:id',
  validateUUID('id'),
  validateUserData,
  contentController.deleteContent
);

// Rotas de curtidas
router.post('/:id/like',
  validateUUID('id'),
  validateLike,
  validateUserData,
  contentController.likeContent
);

router.delete('/:id/like',
  validateUUID('id'),
  validateLike,
  validateUserData,
  contentController.unlikeContent
);

// Rotas de comentários
router.get('/:contentId/comments',
  validateUUID('contentId'),
  validatePagination,
  commentController.getComments
);

router.post('/:contentId/comments',
  validateUUID('contentId'),
  validateComment,
  validateUserData,
  commentController.addComment
);

module.exports = router;
