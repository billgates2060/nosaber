const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Discipline = sequelize.define('Discipline', {
  id: {
    type: DataTypes.STRING(50),
    primaryKey: true
  },
  name: {
    type: DataTypes.STRING(50),
    allowNull: false,
    unique: true
  },
  display_name: {
    type: DataTypes.STRING(100),
    allowNull: false
  },
  description: {
    type: DataTypes.TEXT,
    allowNull: true
  },
  color: {
    type: DataTypes.STRING(7),
    allowNull: false,
    defaultValue: '#3B82F6',
    validate: {
      is: /^#[0-9A-F]{6}$/i
    }
  },
  icon: {
    type: DataTypes.STRING(50),
    allowNull: false,
    defaultValue: 'school'
  },
  content_count: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
    validate: {
      min: 0
    }
  },
  is_active: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  }
}, {
  tableName: 'disciplines',
  indexes: [
    {
      fields: ['is_active']
    },
    {
      fields: ['content_count']
    }
  ]
});

// Métodos de classe
Discipline.getAllActive = function () {
  return this.findAll({
    where: { is_active: true },
    order: [['display_name', 'ASC']]
  });
};

Discipline.getPopular = function (limit = 10) {
  return this.findAll({
    where: { is_active: true },
    order: [['content_count', 'DESC']],
    limit
  });
};

Discipline.incrementContentCount = function (disciplineId) {
  return this.increment('content_count', {
    where: { id: disciplineId }
  });
};

Discipline.decrementContentCount = function (disciplineId) {
  return this.decrement('content_count', {
    where: { id: disciplineId }
  });
};

Discipline.getStatistics = function () {
  return this.findAll({
    where: { is_active: true },
    attributes: ['id', 'display_name', 'content_count'],
    order: [['content_count', 'DESC']]
  });
};

// Dados padrão das disciplinas
Discipline.initializeDefaults = async function () {
  const defaultDisciplines = [
    {
      id: 'matematica',
      name: 'matematica',
      display_name: 'Matemática',
      description: 'Álgebra, geometria, cálculo e estatística',
      color: '#FF6B6B',
      icon: 'calculate'
    },
    {
      id: 'portugues',
      name: 'portugues',
      display_name: 'Português',
      description: 'Gramática, literatura e redação',
      color: '#4ECDC4',
      icon: 'book'
    },
    {
      id: 'ciencias',
      name: 'ciencias',
      display_name: 'Ciências',
      description: 'Física, química e biologia',
      color: '#45B7D1',
      icon: 'science'
    },
    {
      id: 'historia',
      name: 'historia',
      display_name: 'História',
      description: 'História do Brasil e mundial',
      color: '#96CEB4',
      icon: 'history_edu'
    },
    {
      id: 'geografia',
      name: 'geografia',
      display_name: 'Geografia',
      description: 'Geografia física e humana',
      color: '#FFEAA7',
      icon: 'public'
    },
    {
      id: 'fisica',
      name: 'fisica',
      display_name: 'Física',
      description: 'Mecânica, termodinâmica e eletromagnetismo',
      color: '#DDA0DD',
      icon: 'speed'
    },
    {
      id: 'quimica',
      name: 'quimica',
      display_name: 'Química',
      description: 'Química orgânica e inorgânica',
      color: '#98D8C8',
      icon: 'biotech'
    },
    {
      id: 'biologia',
      name: 'biologia',
      display_name: 'Biologia',
      description: 'Biologia celular, genética e ecologia',
      color: '#F7DC6F',
      icon: 'eco'
    },
    {
      id: 'ingles',
      name: 'ingles',
      display_name: 'Inglês',
      description: 'Gramática e conversação em inglês',
      color: '#BB8FCE',
      icon: 'language'
    },
    {
      id: 'filosofia',
      name: 'filosofia',
      display_name: 'Filosofia',
      description: 'Ética, lógica e história da filosofia',
      color: '#85C1E9',
      icon: 'psychology'
    },
    {
      id: 'sociologia',
      name: 'sociologia',
      display_name: 'Sociologia',
      description: 'Sociedade, cultura e política',
      color: '#F8C471',
      icon: 'groups'
    },
    {
      id: 'artes',
      name: 'artes',
      display_name: 'Artes',
      description: 'História da arte e expressão artística',
      color: '#F1948A',
      icon: 'palette'
    },
    {
      id: 'educacao_fisica',
      name: 'educacao_fisica',
      display_name: 'Educação Física',
      description: 'Atividades físicas e esportes',
      color: '#82E0AA',
      icon: 'sports'
    },
    {
      id: 'outros',
      name: 'outros',
      display_name: 'Outros',
      description: 'Outras disciplinas e temas',
      color: '#D5DBDB',
      icon: 'category'
    }
  ];

  for (const discipline of defaultDisciplines) {
    await this.findOrCreate({
      where: { id: discipline.id },
      defaults: discipline
    });
  }
};

module.exports = Discipline;
