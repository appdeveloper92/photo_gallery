
import 'package:flutter/material.dart';
import '../controllers/gallery_controller.dart';
import '../widgets/gallery_grid.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen>
    with WidgetsBindingObserver {

  late final GalleryController _controller;
  final ScrollController _scrollController = ScrollController();
  bool _isFetching = false;

  @override
  void initState() {
    super.initState();

    _controller = GalleryController();
    _controller.addListener(_onControllerUpdate);

    WidgetsBinding.instance.addObserver(this);

    // Post frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.addListener(() {
        if (!_scrollController.hasClients ||
            _isFetching ||
            _controller.isLoading ||
            !_controller.hasMore) return;

        if (_scrollController.position.extentAfter < 500) {
          print("📜 scroll triggered load more");
          _loadMoreWrapper();
        }
      });
    });

  }


  void _onControllerUpdate() {
    if (mounted && !_controller.isLoading && !_isFetching) {
      setState(() {});
    }
  }

  void _loadMoreWrapper() async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      await _controller.loadMore();
      print('📸 Loaded more images');
    } catch (e) {
      print('Error loading more images: $e');
    } finally {
      _isFetching = false; // always reset
    }
  }

  // 🔹 App reopen detect
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller.refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_controller.hasPermission) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.photo_library_outlined,
                  size: 100, color: Colors.grey),
              const Text('Gallery Access Required !',
                  style: TextStyle(fontSize: 20)),
              ElevatedButton(
                onPressed: _controller.refresh,
                child: const Text('Allow'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _controller.isSelectionMode
              ? '${_controller.selectedAssets.length} Selected'
              : 'Photo Gallery',
        ),
        actions: [
          if (_controller.isSelectionMode)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _showDeleteDialog(context),
            ),
          IconButton(
            icon: Icon(
                _controller.isSelectionMode ? Icons.close : Icons.refresh),
            onPressed: _controller.isSelectionMode
                ? _controller.clearSelection
                : _controller.refresh,
          ),
        ],
      ),

      body: _controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _controller.groupedImages.isEmpty
          ? Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Image loading or not found..."),
          const SizedBox(height: 16),
          if (!_controller.hasMore) const Text("No more pictures."),
        ],
      )
          : CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: _buildDateSections(),
      ),
    );
  }

  List<Widget> _buildDateSections() {
    List<Widget> slivers = [];
    int globalIndexOffset = 0;
    final groupedImages = _controller.groupedImages;

    final sortedDates = groupedImages.keys.toList()
      ..sort((a, b) {
        final dateA = _controller.parseDateKey(a);
        final dateB = _controller.parseDateKey(b);
        return dateB.compareTo(dateA);
      });
    for (var date in sortedDates) {
      final assets = groupedImages[date]!;
      // হেডার যোগ করা — sticky করতে চাইলে এভাবে করো
      // slivers.add(
      //   SliverPersistentHeader(
      //     pinned: true, // ← এটা দিলে হেডার স্ক্রল করলেও উপরে আটকে থাকবে
      //     delegate: DateHeaderDelegate(date: _controller.formatDateForHeader(date)), // ← date হচ্ছে String
      //   ),
      // );

      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '(${assets.length})',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      );

      slivers.add(
        GalleryGrid(
          assets: assets,
          isSelectionMode: _controller.isSelectionMode,
          selectedAssets: _controller.selectedAssets,
          startIndex: globalIndexOffset,
          onToggleSelection: (asset) {
            // if (!_controller.isSelectionMode) {
            //   _controller.isSelectionMode = true;
            // }
            _controller.toggleSelection(asset);
          },
            onTapImage: (relativeIndex) {
              _controller.openFullScreen(
                context,
                relativeIndex,
                assets,
              );
            }
        ),
      );
      globalIndexOffset += assets.length;
    }
    return slivers;
  }


  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm the delete.'),
        content:
        Text(' Want to delete ${_controller.selectedAssets.length} photo? '),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('NO')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _controller.deleteSelectedAssets(context);
            },
            child: const Text('YES', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}