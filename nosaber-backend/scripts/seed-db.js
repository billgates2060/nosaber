const { Content, Comment, Discipline } = require('../src/models');

const sampleContents = [
  {
    title: 'Equações do Segundo Grau',
    description: 'Material completo sobre resolução de equações quadráticas, incluindo fórmula de Bhaskara e exemplos práticos.',
    discipline: 'matematica',
    user_name: 'Prof. João Silva',
    class_group: '9º Ano A',
    likes: 15,
    liked_by: ['aluno1', 'aluno2', 'aluno3']
  },
  {
    title: 'Literatura Brasileira - Romantismo',
    description: 'Análise das principais características do Romantismo brasileiro e seus autores mais importantes.',
    discipline: 'portugues',
    user_name: 'Prof. Maria Santos',
    class_group: '2º Ano EM',
    likes: 8,
    liked_by: ['aluno4', 'aluno5']
  },
  {
    title: 'Fotosíntese e Respiração Celular',
    description: 'Processos fundamentais da biologia celular com diagramas e explicações detalhadas.',
    discipline: 'biologia',
    user_name: 'Prof. Carlos Oliveira',
    class_group: '1º Ano EM',
    likes: 12,
    liked_by: ['aluno6', 'aluno7', 'aluno8']
  },
  {
    title: 'Revolução Francesa',
    description: 'Contexto histórico, causas, desenvolvimento e consequências da Revolução Francesa.',
    discipline: 'historia',
    user_name: 'Prof. Ana Costa',
    class_group: '8º Ano B',
    likes: 6,
    liked_by: ['aluno9']
  },
  {
    title: 'Geometria Espacial - Prismas',
    description: 'Conceitos básicos de prismas, cálculo de área e volume com exercícios resolvidos.',
    discipline: 'matematica',
    user_name: 'Prof. João Silva',
    class_group: '3º Ano EM',
    likes: 20,
    liked_by: ['aluno1', 'aluno2', 'aluno3', 'aluno4', 'aluno5']
  }
];

const sampleComments = [
  {
    content_id: null, // Será definido após criar os conteúdos
    text: 'Muito bom material! Me ajudou bastante na prova.',
    user_name: 'aluno1'
  },
  {
    content_id: null,
    text: 'Poderia ter mais exemplos práticos.',
    user_name: 'aluno2'
  },
  {
    content_id: null,
    text: 'Excelente explicação! Obrigado professor.',
    user_name: 'aluno3'
  },
  {
    content_id: null,
    text: 'Material muito completo e bem organizado.',
    user_name: 'aluno4'
  },
  {
    content_id: null,
    text: 'Vou usar este material para estudar para o vestibular.',
    user_name: 'aluno5'
  }
];

async function seedDatabase() {
  try {
    console.log('🌱 Iniciando seed do banco de dados...');
    
    // Criar conteúdos
    console.log('📚 Criando conteúdos de exemplo...');
    const createdContents = [];
    
    for (const contentData of sampleContents) {
      const content = await Content.create(contentData);
      createdContents.push(content);
      console.log(`✅ Conteúdo criado: ${content.title}`);
    }
    
    // Criar comentários
    console.log('💬 Criando comentários de exemplo...');
    
    for (let i = 0; i < sampleComments.length; i++) {
      const commentData = {
        ...sampleComments[i],
        content_id: createdContents[i % createdContents.length].id
      };
      
      const comment = await Comment.create(commentData);
      console.log(`✅ Comentário criado para: ${createdContents[i % createdContents.length].title}`);
    }
    
    // Atualizar contadores de disciplinas
    console.log('📊 Atualizando contadores de disciplinas...');
    
    for (const content of createdContents) {
      await Discipline.incrementContentCount(content.discipline);
    }
    
    console.log('✅ Seed do banco de dados concluído com sucesso!');
    console.log(`📚 ${createdContents.length} conteúdos criados`);
    console.log(`💬 ${sampleComments.length} comentários criados`);
    console.log('📊 Contadores de disciplinas atualizados');
    
    process.exit(0);
  } catch (error) {
    console.error('❌ Erro ao fazer seed do banco de dados:', error);
    process.exit(1);
  }
}

// Executar se chamado diretamente
if (require.main === module) {
  seedDatabase();
}

module.exports = seedDatabase;
