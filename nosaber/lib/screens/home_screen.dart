import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/content.dart';
import '../models/discipline.dart';
import 'content_detail_screen.dart';
import 'create_content_screen.dart';
import 'search_screen.dart';
import '../widgets/content_card.dart';
import '../widgets/discipline_filter.dart';
import '../widgets/connection_status.dart';
import '../widgets/sync_indicator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NoSaber'),
        elevation: 0,
        actions: [
          Consumer<AppProvider>(
            builder: (context, provider, child) {
              return Row(
                children: [
                  const ConnectionStatus(),
                  const SizedBox(width: 8),
                  const SyncIndicator(),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () => _navigateToSearch(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: provider.isLoading ? null : () => provider.refreshContents(),
                  ),
                ],
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Todos', icon: Icon(Icons.library_books)),
            Tab(text: 'Populares', icon: Icon(Icons.trending_up)),
            Tab(text: 'Recentes', icon: Icon(Icons.schedule)),
          ],
        ),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.contents.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return _buildErrorWidget(provider);
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildAllContentsTab(provider),
              _buildPopularContentsTab(provider),
              _buildRecentContentsTab(provider),
            ],
          );
        },
      ),
      floatingActionButton: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.currentUser == null) {
            return const SizedBox.shrink();
          }

          return FloatingActionButton(
            onPressed: () => _navigateToCreateContent(context),
            child: const Icon(Icons.add),
            tooltip: 'Adicionar Conteúdo',
          );
        },
      ),
    );
  }

  Widget _buildErrorWidget(AppProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            'Erro ao carregar conteúdos',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            provider.error!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => provider.refreshContents(),
            child: const Text('Tentar Novamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildAllContentsTab(AppProvider provider) {
    return Column(
      children: [
        const DisciplineFilter(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => provider.refreshContents(),
            child: _buildContentsList(provider.contents, provider),
          ),
        ),
      ],
    );
  }

  Widget _buildPopularContentsTab(AppProvider provider) {
    return FutureBuilder<List<Content>>(
      future: provider.getPopularContents(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Erro: ${snapshot.error}'),
          );
        }

        final contents = snapshot.data ?? [];
        return _buildContentsList(contents, provider);
      },
    );
  }

  Widget _buildRecentContentsTab(AppProvider provider) {
    return FutureBuilder<List<Content>>(
      future: provider.getRecentContents(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Erro: ${snapshot.error}'),
          );
        }

        final contents = snapshot.data ?? [];
        return _buildContentsList(contents, provider);
      },
    );
  }

  Widget _buildContentsList(List<Content> contents, AppProvider provider) {
    if (contents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.library_books_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'Nenhum conteúdo encontrado',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Seja o primeiro a compartilhar conhecimento!',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _navigateToCreateContent(context),
              child: const Text('Adicionar Conteúdo'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: contents.length,
      itemBuilder: (context, index) {
        final content = contents[index];
        return ContentCard(
          content: content,
          onTap: () => _navigateToContentDetail(context, content),
          onLike: () => _handleLike(content, provider),
          onComment: () => _navigateToContentDetail(context, content),
          onEdit: provider.canEditContent(content) 
              ? () => _navigateToEditContent(context, content)
              : null,
          onDelete: provider.canDeleteContent(content)
              ? () => _handleDelete(content, provider)
              : null,
        );
      },
    );
  }

  void _navigateToSearch(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SearchScreen(),
      ),
    );
  }

  void _navigateToCreateContent(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CreateContentScreen(),
      ),
    );
  }

  void _navigateToEditContent(BuildContext context, Content content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateContentScreen(content: content),
      ),
    );
  }

  void _navigateToContentDetail(BuildContext context, Content content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContentDetailScreen(content: content),
      ),
    );
  }

  void _handleLike(Content content, AppProvider provider) {
    if (provider.currentUser == null) return;

    if (provider.hasLikedContent(content)) {
      provider.unlikeContent(content.id);
    } else {
      provider.likeContent(content.id);
    }
  }

  void _handleDelete(Content content, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Conteúdo'),
        content: const Text('Tem certeza que deseja excluir este conteúdo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.deleteContent(content.id);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}
