// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../core/api_client.dart';

class KnowledgeApp extends StatefulWidget {
  const KnowledgeApp({
    super.key,
    required this.apiBaseUrl,
    required this.onDispose,
  });

  final String apiBaseUrl;
  final Future<void> Function() onDispose;

  @override
  State<KnowledgeApp> createState() => _KnowledgeAppState();
}

class _KnowledgeAppState extends State<KnowledgeApp> {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF4F8C82),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.dark
          ? const Color(0xFF111416)
          : const Color(0xFFF6F7F7),
      appBarTheme: const AppBarTheme(centerTitle: false),
      cardTheme: CardThemeData(
        elevation: 0,
        color: brightness == Brightness.dark
            ? const Color(0xFF1A2022)
            : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KNOWLEDGE',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _themeMode,
      home: KnowledgeShell(
        apiBaseUrl: widget.apiBaseUrl,
        themeMode: _themeMode,
        onThemeChanged: (mode) => setState(() => _themeMode = mode),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(widget.onDispose());
    super.dispose();
  }
}

class KnowledgeShell extends StatefulWidget {
  const KnowledgeShell({
    super.key,
    required this.apiBaseUrl,
    required this.themeMode,
    required this.onThemeChanged,
  });

  final String apiBaseUrl;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<KnowledgeShell> createState() => _KnowledgeShellState();
}

class _KnowledgeShellState extends State<KnowledgeShell> {
  late final ApiClient api;
  int selectedIndex = 0;

  static const sections = [
    ('Visão geral', Icons.grid_view_rounded),
    ('Artigos', Icons.article_outlined),
    ('Categorias', Icons.folder_outlined),
    ('Referências', Icons.link_rounded),
  ];

  @override
  void initState() {
    super.initState();
    api = ApiClient(widget.apiBaseUrl);
  }

  @override
  void dispose() {
    api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              extended: true,
              minExtendedWidth: 220,
              selectedIndex: selectedIndex,
              onDestinationSelected: (value) => setState(() => selectedIndex = value),
              leading: const Padding(
                padding: EdgeInsets.fromLTRB(16, 24, 16, 28),
                child: Row(
                  children: [
                    Icon(Icons.auto_stories_rounded, size: 27),
                    SizedBox(width: 12),
                    Text('KNOWLEDGE', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.1)),
                  ],
                ),
              ),
              destinations: [
                for (final section in sections)
                  NavigationRailDestination(
                    icon: Icon(section.$2),
                    label: Text(section.$1),
                  ),
              ],
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _ThemeButton(
                      themeMode: widget.themeMode,
                      onChanged: widget.onThemeChanged,
                    ),
                  ),
                ),
              ),
            ),
          if (isWide) const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                if (!isWide)
                  Material(
                    color: Theme.of(context).colorScheme.surface,
                    child: SafeArea(
                      bottom: false,
                      child: Row(
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('KNOWLEDGE', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                          ),
                          const Spacer(),
                          _ThemeButton(themeMode: widget.themeMode, onChanged: widget.onThemeChanged),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: IndexedStack(
                    index: selectedIndex,
                    children: [
                      DashboardPage(api: api),
                      RecordsPage(key: const ValueKey('articles'), api: api, resource: 'articles'),
                      RecordsPage(key: const ValueKey('categories'), api: api, resource: 'categories'),
                      RecordsPage(key: const ValueKey('references'), api: api, resource: 'references'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (value) => setState(() => selectedIndex = value),
              destinations: [
                for (final section in sections)
                  NavigationDestination(icon: Icon(section.$2), label: section.$1),
              ],
            ),
    );
  }
}

class _ThemeButton extends StatelessWidget {
  const _ThemeButton({required this.themeMode, required this.onChanged});

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ThemeMode>(
      tooltip: 'Aparência',
      initialValue: themeMode,
      onSelected: onChanged,
      itemBuilder: (context) => const [
        PopupMenuItem(value: ThemeMode.system, child: Text('Usar tema do sistema')),
        PopupMenuItem(value: ThemeMode.light, child: Text('Tema claro')),
        PopupMenuItem(value: ThemeMode.dark, child: Text('Tema escuro')),
      ],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(themeMode == ThemeMode.light
            ? Icons.light_mode_outlined
            : themeMode == ThemeMode.dark
                ? Icons.dark_mode_outlined
                : Icons.brightness_auto_outlined),
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.api});
  final ApiClient api;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<List<List<Map<String, dynamic>>>> data;

  @override
  void initState() {
    super.initState();
    data = _load();
  }

  Future<List<List<Map<String, dynamic>>>> _load() => Future.wait([
    widget.api.list('articles'),
    widget.api.list('categories'),
    widget.api.list('references'),
  ]);

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          data = _load();
        });
      },
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          const _PageHeading(
            eyebrow: 'ESPAÇO PESSOAL',
            title: 'Visão geral',
            subtitle: 'Sua biblioteca de conhecimento em um só lugar.',
          ),
          const SizedBox(height: 24),
          FutureBuilder<List<List<Map<String, dynamic>>>>(
            future: data,
            builder: (context, snapshot) {
              if (snapshot.hasError) return _ErrorPanel(message: snapshot.error.toString(), onRetry: () {
                setState(() {
                  data = _load();
                });
              });
              if (!snapshot.hasData) return const Center(child: Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator()));
              final values = snapshot.data!;
              final counts = [values[0].length, values[1].length, values[2].length];
              final labels = ['Artigos', 'Categorias', 'Referências'];
              final icons = [Icons.article_outlined, Icons.folder_outlined, Icons.link_rounded];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(builder: (context, constraints) {
                    final columns = constraints.maxWidth > 900 ? 3 : constraints.maxWidth > 560 ? 2 : 1;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 3,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 118,
                      ),
                      itemBuilder: (context, index) => _StatCard(
                        label: labels[index],
                        value: counts[index].toString(),
                        icon: icons[index],
                      ),
                    );
                  }),
                  const SizedBox(height: 28),
                  Text('Artigos recentes', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  if (values[0].isEmpty)
                    const _EmptyPanel(message: 'Seus artigos aparecerão aqui.')
                  else
                    ...values[0].take(5).map((article) => Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.article_outlined)),
                        title: Text(article['title']?.toString() ?? ''),
                        subtitle: Text(article['category_name']?.toString() ?? 'Sem categoria'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showArticle(context, article),
                      ),
                    )),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _showArticle(BuildContext context, Map<String, dynamic> article) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(article['title']?.toString() ?? ''),
        content: SizedBox(
          width: 650,
          child: SingleChildScrollView(
            child: MarkdownBody(data: article['content']?.toString() ?? ''),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar'))],
      ),
    );
  }
}

class RecordsPage extends StatefulWidget {
  const RecordsPage({
    super.key,
    required this.api,
    required this.resource,
  });

  final ApiClient api;
  final String resource;

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  late Future<List<Map<String, dynamic>>> records;

  String get title => switch (widget.resource) {
    'articles' => 'Artigos',
    'categories' => 'Categorias',
    _ => 'Referências',
  };

  String get description => switch (widget.resource) {
    'articles' => 'Escreva e organize suas anotações em Markdown.',
    'categories' => 'Agrupe seus conhecimentos por assunto.',
    _ => 'Guarde links e materiais úteis relacionados aos artigos.',
  };

  @override
  void initState() {
    super.initState();
    records = widget.api.list(widget.resource);
  }

  Future<void> _reload() async {
    setState(() {
      records = widget.api.list(widget.resource);
    });
    await records;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(28),
      children: [
        _PageHeading(
          eyebrow: 'BIBLIOTECA',
          title: title,
          subtitle: description,
          action: FilledButton.icon(
            onPressed: () => _edit(),
            icon: const Icon(Icons.add),
            label: const Text('Novo registro'),
          ),
        ),
        const SizedBox(height: 22),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: records,
          builder: (context, snapshot) {
            if (snapshot.hasError) return _ErrorPanel(message: snapshot.error.toString(), onRetry: _reload);
            if (!snapshot.hasData) return const Center(child: Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator()));
            if (snapshot.data!.isEmpty) {
              return _EmptyPanel(message: 'Nenhum registro cadastrado.', action: FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('Criar primeiro registro')));
            }
            return Column(
              children: snapshot.data!.map((record) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  leading: CircleAvatar(child: Icon(_recordIcon)),
                  title: Text(_recordTitle(record), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(_recordSubtitle(record), maxLines: 2, overflow: TextOverflow.ellipsis),
                  onTap: widget.resource == 'articles' ? () => _preview(record) : null,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') _edit(record);
                      if (value == 'delete') _delete(record);
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Editar')),
                      PopupMenuItem(value: 'delete', child: Text('Excluir')),
                    ],
                  ),
                ),
              )).toList(),
            );
          },
        ),
      ],
    );
  }

  IconData get _recordIcon => switch (widget.resource) {
    'articles' => Icons.article_outlined,
    'categories' => Icons.folder_outlined,
    _ => Icons.link_rounded,
  };

  String _recordTitle(Map<String, dynamic> record) =>
      (record['title'] ?? record['name'] ?? 'Sem título').toString();

  String _recordSubtitle(Map<String, dynamic> record) {
    if (widget.resource == 'articles') return (record['category_name'] ?? 'Sem categoria').toString();
    if (widget.resource == 'categories') return (record['description'] ?? '').toString();
    return (record['url'] ?? '').toString();
  }

  Future<void> _preview(Map<String, dynamic> record) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_recordTitle(record)),
        content: SizedBox(
          width: 700,
          child: SingleChildScrollView(child: MarkdownBody(data: record['content']?.toString() ?? '')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
          FilledButton(onPressed: () { Navigator.pop(context); _edit(record); }, child: const Text('Editar')),
        ],
      ),
    );
  }

  Future<void> _edit([Map<String, dynamic>? record]) async {
    List<Map<String, dynamic>> categories = [];
    List<Map<String, dynamic>> articles = [];
    if (widget.resource == 'articles') {
      categories = await widget.api.list('categories');
    } else if (widget.resource == 'references') {
      articles = await widget.api.list('articles');
    }
    if (!mounted) return;
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => RecordEditorDialog(
        resource: widget.resource,
        initial: record,
        categories: categories,
        articles: articles,
      ),
    );
    if (result == null) return;
    try {
      if (record == null) {
        await widget.api.create(widget.resource, result);
      } else {
        await widget.api.update(widget.resource, record['id'] as int, result);
      }
      await _reload();
      if (mounted) _message(record == null ? 'Registro criado.' : 'Registro atualizado.');
    } catch (error) {
      if (mounted) _message(error.toString(), isError: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir registro?'),
        content: Text('Deseja excluir “${_recordTitle(record)}”? Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton.tonal(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.api.delete(widget.resource, record['id'] as int);
      await _reload();
      if (mounted) _message('Registro excluído.');
    } catch (error) {
      if (mounted) _message(error.toString(), isError: true);
    }
  }

  void _message(String value, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(value),
      backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
    ));
  }
}

class RecordEditorDialog extends StatefulWidget {
  const RecordEditorDialog({
    super.key,
    required this.resource,
    required this.initial,
    required this.categories,
    required this.articles,
  });

  final String resource;
  final Map<String, dynamic>? initial;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> articles;

  @override
  State<RecordEditorDialog> createState() => _RecordEditorDialogState();
}

class _RecordEditorDialogState extends State<RecordEditorDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late final TextEditingController contentController;
  late final TextEditingController urlController;
  int? selectedRelation;
  bool showPreview = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial ?? {};
    titleController = TextEditingController(text: (initial['title'] ?? initial['name'] ?? '').toString());
    descriptionController = TextEditingController(text: (initial['description'] ?? '').toString());
    contentController = TextEditingController(text: (initial['content'] ?? '').toString());
    urlController = TextEditingController(text: (initial['url'] ?? '').toString());
    selectedRelation = (initial[widget.resource == 'articles' ? 'category_id' : 'article_id'] as num?)?.toInt();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    contentController.dispose();
    urlController.dispose();
    super.dispose();
  }

  String get heading => widget.initial == null ? 'Novo registro' : 'Editar registro';

  @override
  Widget build(BuildContext context) {
    final isArticle = widget.resource == 'articles';
    final isCategory = widget.resource == 'categories';
    return AlertDialog(
      title: Text(heading),
      content: SizedBox(
        width: 620,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  autofocus: true,
                  decoration: InputDecoration(labelText: isCategory ? 'Nome' : 'Título'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Este campo é obrigatório.' : null,
                ),
                const SizedBox(height: 14),
                if (isCategory || !isArticle)
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Descrição'),
                    minLines: 2,
                    maxLines: 4,
                  ),
                if (isArticle) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setState(() => showPreview = !showPreview),
                      icon: Icon(showPreview ? Icons.edit_outlined : Icons.visibility_outlined),
                      label: Text(showPreview ? 'Voltar ao editor' : 'Visualizar Markdown'),
                    ),
                  ),
                  if (showPreview)
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 180, maxHeight: 300),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Theme.of(context).dividerColor),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: SingleChildScrollView(child: MarkdownBody(data: contentController.text)),
                    )
                  else
                    TextFormField(
                      controller: contentController,
                      decoration: const InputDecoration(
                        labelText: 'Conteúdo (Markdown)',
                        hintText: '# Título\n\nEscreva seu conhecimento aqui...',
                        alignLabelWithHint: true,
                      ),
                      minLines: 8,
                      maxLines: 14,
                    ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int?>(
                    initialValue: selectedRelation,
                    decoration: const InputDecoration(labelText: 'Categoria'),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('Sem categoria')),
                      ...widget.categories.map((item) => DropdownMenuItem<int?>(
                        value: item['id'] as int,
                        child: Text(item['name'].toString()),
                      )),
                    ],
                    onChanged: (value) => setState(() => selectedRelation = value),
                  ),
                ],
                if (!isArticle && !isCategory) ...[
                  TextFormField(
                    controller: urlController,
                    decoration: const InputDecoration(labelText: 'URL', hintText: 'https://exemplo.com'),
                    validator: (value) {
                      final uri = Uri.tryParse(value ?? '');
                      return uri != null && ['http', 'https'].contains(uri.scheme) && uri.host.isNotEmpty
                          ? null
                          : 'Informe uma URL http ou https válida.';
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int?>(
                    initialValue: selectedRelation,
                    decoration: const InputDecoration(labelText: 'Artigo relacionado'),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('Nenhum artigo')),
                      ...widget.articles.map((item) => DropdownMenuItem<int?>(
                        value: item['id'] as int,
                        child: Text(item['title'].toString(), overflow: TextOverflow.ellipsis),
                      )),
                    ],
                    onChanged: (value) => setState(() => selectedRelation = value),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _save, child: const Text('Salvar')),
      ],
    );
  }

  void _save() {
    if (!formKey.currentState!.validate()) return;
    final data = <String, dynamic>{};
    if (widget.resource == 'categories') {
      data['name'] = titleController.text.trim();
      data['description'] = descriptionController.text.trim();
    } else if (widget.resource == 'articles') {
      data['title'] = titleController.text.trim();
      data['content'] = contentController.text;
      data['category_id'] = selectedRelation;
    } else {
      data['title'] = titleController.text.trim();
      data['url'] = urlController.text.trim();
      data['description'] = descriptionController.text.trim();
      data['article_id'] = selectedRelation;
    }
    Navigator.pop(context, data);
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow, style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.5, color: Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 7),
              Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        if (action != null) action!,
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(width: 10),
                Padding(padding: const EdgeInsets.only(bottom: 5), child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 36, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 10),
            Text(message),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 32),
            const SizedBox(height: 8),
            const Text('Não foi possível carregar os dados.'),
            const SizedBox(height: 4),
            Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Tentar novamente')),
          ],
        ),
      ),
    );
  }
}
