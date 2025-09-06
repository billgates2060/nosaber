const { initializeDatabase } = require('../src/models');
const { testConnection } = require('../src/config/database');

async function initDatabase() {
  try {
    console.log('🔄 Inicializando banco de dados...');
    
    // Testar conexão
    await testConnection();
    
    // Inicializar modelos e dados padrão
    await initializeDatabase();
    
    console.log('✅ Banco de dados inicializado com sucesso!');
    console.log('📊 Disciplinas padrão criadas');
    console.log('🗄️ Tabelas sincronizadas');
    
    process.exit(0);
  } catch (error) {
    console.error('❌ Erro ao inicializar banco de dados:', error);
    process.exit(1);
  }
}

// Executar se chamado diretamente
if (require.main === module) {
  initDatabase();
}

module.exports = initDatabase;
