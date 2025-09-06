const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Comment = sequelize.define('Comment', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  content_id: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: 'contents',
      key: 'id'
    },
    onDelete: 'CASCADE'
  },
  text: {
    type: DataTypes.TEXT,
    allowNull: false,
    validate: {
      notEmpty: true,
      len: [1, 1000]
    }
  },
  user_name: {
    type: DataTypes.STRING(100),
    allowNull: false,
    validate: {
      notEmpty: true,
      len: [2, 100]
    }
  },
  is_active: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  }
}, {
  tableName: 'comments',
  indexes: [
    {
      fields: ['content_id']
    },
    {
      fields: ['user_name']
    },
    {
      fields: ['created_at']
    }
  ]
});

// Associações
Comment.associate = function (models) {
  Comment.belongsTo(models.Content, {
    foreignKey: 'content_id',
    as: 'content'
  });
};

// Métodos de classe
Comment.getByContent = function (contentId) {
  return this.findAll({
    where: {
      content_id: contentId,
      is_active: true
    },
    order: [['created_at', 'ASC']]
  });
};

Comment.getUserComments = function (userName) {
  return this.findAll({
    where: {
      user_name: userName,
      is_active: true
    },
    order: [['created_at', 'DESC']]
  });
};

Comment.getRecentComments = function (limit = 10) {
  return this.findAll({
    where: { is_active: true },
    order: [['created_at', 'DESC']],
    limit
  });
};

module.exports = Comment;
