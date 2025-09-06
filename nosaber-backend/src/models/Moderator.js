const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Moderator = sequelize.define('Moderator', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true
  },
  user_name: {
    type: DataTypes.STRING(100),
    allowNull: false,
    unique: true,
    validate: {
      notEmpty: true,
      len: [2, 100]
    }
  },
  is_active: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  },
  permissions: {
    type: DataTypes.JSON,
    defaultValue: {
      delete_content: true,
      moderate_comments: true,
      view_analytics: false
    }
  },
  added_by: {
    type: DataTypes.STRING(100),
    allowNull: true
  }
}, {
  tableName: 'moderators',
  indexes: [
    {
      fields: ['user_name'],
      unique: true
    },
    {
      fields: ['is_active']
    }
  ]
});

// Métodos de classe
Moderator.isModerator = function (userName) {
  return this.findOne({
    where: {
      user_name: userName,
      is_active: true
    }
  });
};

Moderator.addModerator = function (userName, addedBy = null) {
  return this.findOrCreate({
    where: { user_name: userName },
    defaults: {
      user_name: userName,
      added_by: addedBy,
      is_active: true
    }
  });
};

Moderator.removeModerator = function (userName) {
  return this.update(
    { is_active: false },
    { where: { user_name: userName } }
  );
};

Moderator.getAllModerators = function () {
  return this.findAll({
    where: { is_active: true },
    order: [['created_at', 'ASC']]
  });
};

Moderator.hasPermission = function (userName, permission) {
  return this.findOne({
    where: {
      user_name: userName,
      is_active: true
    }
  }).then(moderator => {
    if (!moderator) {
      return false;
    }
    return moderator.permissions[permission] === true;
  });
};

module.exports = Moderator;
