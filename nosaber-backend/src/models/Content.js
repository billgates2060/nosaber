const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Content = sequelize.define('Content', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  title: {
    type: DataTypes.STRING(200),
    allowNull: false,
    validate: {
      notEmpty: true,
      len: [3, 200]
    }
  },
  description: {
    type: DataTypes.TEXT,
    allowNull: false,
    validate: {
      notEmpty: true,
      len: [10, 2000]
    }
  },
  discipline: {
    type: DataTypes.STRING(50),
    allowNull: false,
    validate: {
      notEmpty: true,
      isIn: [
        'matematica', 'portugues', 'ciencias', 'historia', 'geografia',
        'fisica', 'quimica', 'biologia', 'ingles', 'filosofia',
        'sociologia', 'artes', 'educacao_fisica', 'outros'
      ]
    }
  },
  file_url: {
    type: DataTypes.STRING(500),
    allowNull: true,
    validate: {
      isUrl: true
    }
  },
  file_name: {
    type: DataTypes.STRING(255),
    allowNull: true
  },
  file_type: {
    type: DataTypes.STRING(50),
    allowNull: true
  },
  file_size: {
    type: DataTypes.INTEGER,
    allowNull: true,
    validate: {
      min: 0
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
  class_group: {
    type: DataTypes.STRING(50),
    allowNull: true
  },
  likes: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
    validate: {
      min: 0
    }
  },
  liked_by: {
    type: DataTypes.JSON,
    defaultValue: []
  },
  is_active: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  }
}, {
  tableName: 'contents',
  indexes: [
    {
      fields: ['discipline']
    },
    {
      fields: ['user_name']
    },
    {
      fields: ['created_at']
    },
    {
      fields: ['title'],
      type: 'FULLTEXT'
    }
  ]
});

// Métodos de instância
Content.prototype.incrementLikes = function (userName) {
  if (!this.liked_by.includes(userName)) {
    this.liked_by.push(userName);
    this.likes += 1;
    return this.save();
  }
  return Promise.resolve(this);
};

Content.prototype.decrementLikes = function (userName) {
  const index = this.liked_by.indexOf(userName);
  if (index > -1) {
    this.liked_by.splice(index, 1);
    this.likes -= 1;
    return this.save();
  }
  return Promise.resolve(this);
};

Content.prototype.isLikedBy = function (userName) {
  return this.liked_by.includes(userName);
};

// Métodos de classe
Content.getPopularContents = function (limit = 10) {
  return this.findAll({
    where: { is_active: true },
    order: [['likes', 'DESC']],
    limit
  });
};

Content.getRecentContents = function (limit = 10) {
  return this.findAll({
    where: { is_active: true },
    order: [['created_at', 'DESC']],
    limit
  });
};

Content.searchContents = function (query, discipline = null) {
  const whereClause = {
    is_active: true,
    [sequelize.Op.or]: [
      { title: { [sequelize.Op.iLike]: `%${query}%` } },
      { description: { [sequelize.Op.iLike]: `%${query}%` } }
    ]
  };

  if (discipline) {
    whereClause.discipline = discipline;
  }

  return this.findAll({
    where: whereClause,
    order: [['created_at', 'DESC']]
  });
};

Content.getByDiscipline = function (discipline, limit = 20, offset = 0) {
  return this.findAndCountAll({
    where: {
      discipline,
      is_active: true
    },
    order: [['created_at', 'DESC']],
    limit,
    offset
  });
};

Content.getUserContents = function (userName) {
  return this.findAll({
    where: {
      user_name: userName,
      is_active: true
    },
    order: [['created_at', 'DESC']]
  });
};

module.exports = Content;
