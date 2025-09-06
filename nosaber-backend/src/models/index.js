const { sequelize } = require('../config/database');

// Importar todos os modelos
const Content = require('./Content');
const Comment = require('./Comment');
const Moderator = require('./Moderator');
const Discipline = require('./Discipline');

// Configurar associações
const models = {
  Content,
  Comment,
  Moderator,
  Discipline
};

// Definir associações
Object.keys(models).forEach(modelName => {
  if (models[modelName].associate) {
    models[modelName].associate(models);
  }
});

// Associações manuais
Content.hasMany(Comment, {
  foreignKey: 'content_id',
  as: 'comments',
  onDelete: 'CASCADE'
});

// Função para inicializar o banco de dados
const initializeDatabase = async () => {
  try {
    // Sincronizar modelos
    await sequelize.sync({ alter: true });

    // Inicializar disciplinas padrão
    await Discipline.initializeDefaults();

    console.log('✅ Modelos sincronizados e dados padrão inicializados.');
  } catch (error) {
    console.error('❌ Erro ao inicializar banco de dados:', error);
    throw error;
  }
};

module.exports = {
  sequelize,
  ...models,
  initializeDatabase
};
