import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:file_picker/file_picker.dart' hide FileType;
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

class FileManagerPage extends ConsumerStatefulWidget {
  const FileManagerPage({super.key});
  @override
  ConsumerState<FileManagerPage> createState() => _FileManagerPageState();
}

class _FileManagerPageState extends ConsumerState<FileManagerPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<_FileItem> _recentFiles = [];
  List<_FileItem> _allFiles = [];
  bool _loading = false;
  String _searchQuery = '';
  bool _gridView = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    // In production, scan actual storage for PDF/DOC files
    setState(() {
      _allFiles = [
        _FileItem('Annual Report 2024.pdf', 2.4, DateTime.now().subtract(const Duration(hours: 2)), FileType.pdf),
        _FileItem('Contract_Draft_v2.pdf', 1.1, DateTime.now().subtract(const Duration(days: 1)), FileType.pdf),
        _FileItem('Invoice_March.pdf', 0.34, DateTime.now().subtract(const Duration(days: 3)), FileType.pdf),
        _FileItem('Resume_John_Doe.pdf', 0.8, DateTime.now().subtract(const Duration(days: 5)), FileType.pdf),
        _FileItem('Project_Proposal.docx', 1.2, DateTime.now().subtract(const Duration(days: 7)), FileType.word),
        _FileItem('Company_Logo.jpg', 0.5, DateTime.now().subtract(const Duration(days: 10)), FileType.image),
        _FileItem('Scanned_Document.pdf', 3.1, DateTime.now().subtract(const Duration(days: 12)), FileType.pdf),
      ];
      _recentFiles = _allFiles.take(4).toList();
      _loading = false;
    });
  }

  List<_FileItem> get _filteredFiles => _searchQuery.isEmpty
      ? _allFiles
      : _allFiles.where((f) => f.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

  @override
  void dispose() { _tabController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Files'),
        actions: [
          IconButton(icon: Icon(_gridView ? Icons.list_rounded : Icons.grid_view_rounded), onPressed: () => setState(() => _gridView = !_gridView)),
          IconButton(icon: const Icon(Icons.sort_rounded), onPressed: () {}),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'All Files'), Tab(text: 'Recent'), Tab(text: 'Favorites')],
          labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(children: [
        // Search Bar
        Padding(padding: const EdgeInsets.all(16), child: TextField(
          onChanged: (v) => setState(() => _searchQuery = v),
          decoration: InputDecoration(hintText: 'Search files...', prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () => setState(() => _searchQuery = '')) : null),
        )),
        Expanded(child: TabBarView(
          controller: _tabController,
          children: [
            _FileList(files: _filteredFiles, gridView: _gridView, loading: _loading),
            _FileList(files: _recentFiles, gridView: _gridView, loading: _loading),
            _EmptyFavorites(),
          ],
        )),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final r = await FilePicker.platform.pickFiles(allowMultiple: true);
          if (r != null) { await _loadFiles(); }
        },
        icon: const Icon(Icons.add_rounded),
        label: Text('Import', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _FileList extends StatelessWidget {
  final List<_FileItem> files;
  final bool gridView;
  final bool loading;
  const _FileList({required this.files, required this.gridView, required this.loading});

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (files.isEmpty) return Center(child: Text('No files', style: GoogleFonts.poppins(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4))));
    if (gridView) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.9),
        itemCount: files.length,
        itemBuilder: (context, i) => _FileGridCard(file: files[i]).animate().fadeIn(delay: (50*i).ms),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: files.length,
      itemBuilder: (context, i) => _FileListTile(file: files[i]).animate().fadeIn(delay: (40*i).ms),
    );
  }
}

class _FileListTile extends StatelessWidget {
  final _FileItem file;
  const _FileListTile({required this.file});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.dividerColor)),
      child: ListTile(
        leading: _FileIcon(type: file.type),
        title: Text(file.name, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${file.sizeMb.toStringAsFixed(1)} MB · ${_timeAgo(file.date)}', style: GoogleFonts.poppins(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5))),
        trailing: PopupMenuButton(itemBuilder: (_) => [
          const PopupMenuItem(value: 'open', child: Text('Open')),
          const PopupMenuItem(value: 'share', child: Text('Share')),
          const PopupMenuItem(value: 'favorite', child: Text('Add to Favorites')),
          const PopupMenuItem(value: 'delete', child: Text('Delete')),
        ]),
        onTap: () {},
      ),
    );
  }
}

class _FileGridCard extends StatelessWidget {
  final _FileItem file;
  const _FileGridCard({required this.file});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: theme.dividerColor)),
      child: Column(children: [
        Expanded(child: Center(child: _FileIcon(type: file.type, size: 40))),
        Padding(padding: const EdgeInsets.fromLTRB(8, 0, 8, 12), child: Column(children: [
          Text(file.name, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
          Text('${file.sizeMb.toStringAsFixed(1)} MB', style: GoogleFonts.poppins(fontSize: 10, color: theme.colorScheme.onSurface.withOpacity(0.5))),
        ])),
      ]),
    );
  }
}

class _FileIcon extends StatelessWidget {
  final FileType type; final double size;
  const _FileIcon({required this.type, this.size = 28});
  @override
  Widget build(BuildContext context) {
    Color color; IconData icon;
    switch (type) {
      case FileType.pdf: color = Colors.red; icon = Icons.picture_as_pdf_rounded; break;
      case FileType.word: color = Colors.blue; icon = Icons.description_rounded; break;
      case FileType.image: color = Colors.green; icon = Icons.image_rounded; break;
      default: color = Colors.grey; icon = Icons.insert_drive_file_rounded;
    }
    return Container(padding: EdgeInsets.all(size * 0.3), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: size));
  }
}

class _EmptyFavorites extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.star_border_rounded, size: 60, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2)),
    const SizedBox(height: 12),
    Text('No favorites yet', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
    Text('Long press any file to add to favorites', style: GoogleFonts.poppins(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4))),
  ]));
}

String _timeAgo(DateTime date) {
  final diff = DateTime.now().difference(date);
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${(diff.inDays / 7).floor()}w ago';
}

class _FileItem {
  final String name; final double sizeMb; final DateTime date; final FileType type;
  const _FileItem(this.name, this.sizeMb, this.date, this.type);
}
enum FileType { pdf, word, image, other }
