// import 'dart:collection';
// import 'package:flutter/material.dart';
// import 'package:photo_manager/photo_manager.dart';
// import 'package:share_plus/share_plus.dart';
// import '../screens/image_viewer_screen.dart';
//
// class GalleryController extends ChangeNotifier {
//   // 📦 Map of date → List of images
//   Map<String, List<AssetEntity>> groupedImages = LinkedHashMap();
//
//   AssetPathEntity? _mainAlbum;
//   bool _hasPermission = false;
//   bool _isLoading = true;
//   List<AssetEntity> selectedAssets = [];
//   bool isSelectionMode = false;
//
//   int _page = 0;
//   final int _pageSize = 60;
//   bool _isFetching = false;
//
//   bool get hasPermission => _hasPermission;
//   bool get isLoading => _isLoading;
//
//   GalleryController() {
//     _requestPermissionAndLoad();
//   }
//
//   /// 📌 Request permission & load first page
//   Future<void> _requestPermissionAndLoad() async {
//     _isLoading = true;
//     notifyListeners();
//
//     final PermissionState ps = await PhotoManager.requestPermissionExtend(
//       requestOption: const PermissionRequestOption(
//         androidPermission: AndroidPermission(
//           type: RequestType.image,
//           mediaLocation: true,
//         ),
//       ),
//     );
//
//     if (ps.isAuth || ps.hasAccess || ps.isLimited) {
//       _hasPermission = true;
//       try {
//         final albums = await PhotoManager.getAssetPathList(
//           type: RequestType.image,
//           filterOption: FilterOptionGroup(
//             orders: [
//               const OrderOption(type: OrderOptionType.createDate, asc: false),
//             ],
//           ),
//         );
//
//         // 🔹 Use "All Photos" if exists
//         _mainAlbum = albums.firstWhere(
//               (album) => album.isAll,
//           orElse: () => albums.first,
//         );
//
//         await loadMore(); // first page
//       } catch (e) {
//         print('Album load error: $e');
//       }
//     } else {
//       await PhotoManager.openSetting();
//     }
//
//     _isLoading = false;
//     notifyListeners();
//   }
//
//   /// 📌 Lazy load more images
//   Future<void> loadMore() async {
//     if (_isFetching || _mainAlbum == null) return;
//
//     _isFetching = true;
//
//     final newAssets = await _mainAlbum!.getAssetListPaged(
//       page: _page,
//       size: _pageSize,
//     );
//
//     if (newAssets.isNotEmpty) {
//       _page++;
//       _addToGroup(newAssets);
//     }
//
//     _isFetching = false;
//   }
//
//   /// 📌 Add assets to groupedImages
//   void _addToGroup(List<AssetEntity> assets) {
//     if (assets.isEmpty) return;
//
//     for (var asset in assets) {
//       final date = _formatDate(asset.createDateTime);
//       groupedImages.putIfAbsent(date, () => []);
//
//       bool exists = groupedImages[date]!.any((e) => e.id == asset.id);
//       if (!exists) {
//         groupedImages[date]!.add(asset);
//       }
//     }
//
//     // Sort each date group newest first
//     groupedImages.forEach((key, value) {
//       value.sort((a, b) => b.createDateTime.compareTo(a.createDateTime));
//     });
//
//     notifyListeners();
//   }
//
//   /// 📌 Format date for grouping
//   String _formatDate(DateTime date) {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final yesterday = today.subtract(const Duration(days: 1));
//     final checkDate = DateTime(date.year, date.month, date.day);
//
//     if (checkDate == today) return "আজ";
//     if (checkDate == yesterday) return "গতকাল";
//
//     return "${date.day}/${date.month}/${date.year}";
//   }
//
//   /// 📌 Refresh gallery
//   Future<void> refresh() async {
//     groupedImages.clear();
//     _page = 0;
//     notifyListeners();
//
//     if (_mainAlbum != null) {
//       await loadMore();
//     } else {
//       await _requestPermissionAndLoad();
//     }
//   }
//
//   /// 📌 Toggle selection mode
//   void toggleSelectionMode() {
//     isSelectionMode = !isSelectionMode;
//     if (!isSelectionMode) selectedAssets.clear();
//     notifyListeners();
//   }
//
//   void toggleSelection(AssetEntity asset) {
//     if (selectedAssets.contains(asset)) {
//       selectedAssets.remove(asset);
//     } else {
//       selectedAssets.add(asset);
//     }
//     if (selectedAssets.isEmpty) isSelectionMode = false;
//     notifyListeners();
//   }
//
//   void clearSelection() {
//     selectedAssets.clear();
//     isSelectionMode = false;
//     notifyListeners();
//   }
//
//   /// 📌 Delete selected images
//   Future<void> deleteSelectedAssets(BuildContext context) async {
//     try {
//       final result = await PhotoManager.editor.deleteWithIds(
//         selectedAssets.map((e) => e.id).toList(),
//       );
//
//       if (result.isNotEmpty) {
//         for (var asset in selectedAssets) {
//           final date = _formatDate(asset.createDateTime);
//           groupedImages[date]?.removeWhere((item) => item.id == asset.id);
//           if (groupedImages[date]?.isEmpty ?? false) groupedImages.remove(date);
//         }
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('${result.length}টি ছবি ডিলিট করা হয়েছে')),
//         );
//
//         clearSelection();
//       }
//     } catch (e) {
//       print("Delete error: $e");
//     }
//   }
//
//   /// 📌 Open fullscreen viewer
//   void openFullScreen(BuildContext context, int initialIndex) {
//     final allImages = groupedImages.values.expand((e) => e).toList();
//     if (allImages.isEmpty) return;
//
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ImageViewerScreen(
//           images: allImages,
//           initialIndex: initialIndex,
//         ),
//       ),
//     );
//   }
//
//   /// 📌 Share image
//   Future<void> shareImage(AssetEntity asset) async {
//     final file = await asset.file;
//     if (file != null) await Share.shareXFiles([XFile(file.path)]);
//   }
// }
import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:share_plus/share_plus.dart';
import '../screens/image_viewer_screen.dart';

class GalleryController extends ChangeNotifier {
  Map<String, List<AssetEntity>> groupedImages = LinkedHashMap();
  AssetPathEntity? _mainAlbum;
  bool _hasPermission = false;
  bool _isLoading = true;
  List<AssetEntity> selectedAssets = [];
  bool isSelectionMode = false;

  int _page = 0;
  final int _pageSize = 60;
  bool _isFetching = false; // 🔹 single fetching flag

  bool get hasPermission => _hasPermission;
  bool get isLoading => _isLoading;
  bool get isFetching => _isFetching; // expose to screen
  bool _hasMore = true;
  bool get hasMore => _hasMore;
  int totalAssetsCount = 0;


  GalleryController() {
    _requestPermissionAndLoad();
  }

  Future<void> _requestPermissionAndLoad() async {
    _isLoading = true;
    notifyListeners();
    final PermissionState ps = await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        androidPermission: AndroidPermission(
          type: RequestType.image,
          mediaLocation: true,
        ),
      ),
    );
    if (ps.isAuth || ps.hasAccess || ps.isLimited) {
      _hasPermission = true;

      try {
        final albums = await PhotoManager.getAssetPathList(
          type: RequestType.image,
          filterOption: FilterOptionGroup(
            includeHiddenAssets: true,
          ),
        );
        _mainAlbum = albums.firstWhere(
              (album) => album.isAll,
          orElse: () => albums.first,
        );

        final total = await _mainAlbum!.assetCountAsync;
        print("🔥 REAL TOTAL: $total");
        final assets = await _mainAlbum!.getAssetListRange(
          start: 0,
          end: total,
        );
        print("🔥 LOADED: ${assets.length}");
        _addToGroup(assets);
        _sortGroupedImages();
        notifyListeners();
        _hasMore = false;
      } catch (e) {
        print('Album load error: $e');
      }
    } else {
      await PhotoManager.openSetting();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load next page
  Future<void> loadMore() async {
    if (_isFetching || _mainAlbum == null) return;
    _isFetching = true;
    print("🔥 loadMore called, page=$_page");
    try {
      final newAssets = await _mainAlbum!.getAssetListPaged(
        page: _page,
        size: _pageSize,
      );
      print("📸 Loaded: ${newAssets.length}");
      if (newAssets.isNotEmpty) {
        _page++;
        _addToGroup(newAssets);
      }
    } catch (e) {
      print("❌ loadMore error: $e");
    } finally {
      _isFetching = false;
    }
  }
  // Future<void> loadMore() async {
  //   print("No more loading needed - all assets already loaded");
  //   _hasMore = false;
  // }

  void toggleSelectionMode() {
    isSelectionMode = !isSelectionMode;
    if (!isSelectionMode) selectedAssets.clear();
    notifyListeners();
  }

  void toggleSelection(AssetEntity asset) {
    if (!isSelectionMode) {
      isSelectionMode = true;
    }
    if (selectedAssets.contains(asset)) {
      selectedAssets.remove(asset);
    } else {
      selectedAssets.add(asset);
    }
    if (selectedAssets.isEmpty) {
      isSelectionMode = false;
    }
    notifyListeners();
  }

  void clearSelection() {
    selectedAssets.clear();
    isSelectionMode = false;
    notifyListeners();
  }

  Future<void> deleteSelectedAssets(BuildContext context) async {
    try {
      final List<String> result = await PhotoManager.editor.deleteWithIds(
        selectedAssets.map((e) => e.id).toList(),
      );

      if (result.isNotEmpty) {
        for (var asset in selectedAssets) {
          final date = _formatDate(asset.createDateTime);
          groupedImages[date]?.removeWhere((item) => item.id == asset.id);
          if (groupedImages[date]?.isEmpty ?? false) groupedImages.remove(date);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${result.length} photo deleted')),
        );
        clearSelection();
      }
    } catch (e) {
      print("Delete error: $e");
    }
  }

  void _addToGroup(List<AssetEntity> assets) {
    for (var asset in assets) {
      final date = _formatDate(asset.createDateTime);
      groupedImages.putIfAbsent(date, () => []);

      bool exists = groupedImages[date]!.any((e) => e.id == asset.id);
      if (!exists) groupedImages[date]!.add(asset);
    }
  }

// Public wrapper — অন্য ফাইল থেকে কল করা যাবে
  DateTime parseDateKey(String dateKey) {
    return _parseDate(dateKey);
  }

  void _sortGroupedImages() {
    print("🔄 sorting called");
    final sortedKeys = groupedImages.keys.toList()
      ..sort((a, b) {
        DateTime dateA = _parseDate(a);
        DateTime dateB = _parseDate(b);
        return dateB.compareTo(dateA); // newest first
      });

    final sortedMap = LinkedHashMap<String, List<AssetEntity>>();

    for (var key in sortedKeys) {
      sortedMap[key] = groupedImages[key]!;
    }

    groupedImages = sortedMap;
  }

  // Inside _GalleryScreenState class
  DateTime _parseDate(String dateKey) {
    final now = DateTime.now();
    if (dateKey == "Today") {
      return DateTime(now.year, now.month, now.day);
    }
    if (dateKey == "Yesterday") {
      final y = now.subtract(const Duration(days: 1));
      return DateTime(y.year, y.month, y.day);
    }

    final parts = dateKey.split(' ');
    final day = int.parse(parts[0]);
    final year = int.parse(parts[2]);

    const months = {'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6, 'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12,};
    final month = months[parts[1]] ?? 1;
    return DateTime(year, month, day);
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final checkDate = DateTime(date.year, date.month, date.day);

    if (checkDate == today) return "Today";
    if (checkDate == yesterday) return "Yesterday";

    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> refresh() async {
    if (_isLoading || _isFetching) return;
    print("♻️ REFRESH CALLED");
    groupedImages.clear();
    _page = 0;
    notifyListeners();

    await _requestPermissionAndLoad();
  }

  void openFullScreen(BuildContext context, int initialIndex, List<AssetEntity> currentAssets) {
    try {
      if (initialIndex < 0 || initialIndex >= currentAssets.length) return;
      final AssetEntity selectedAsset = currentAssets[initialIndex];

      final List<AssetEntity> allImages = groupedImages.values.expand((e) => e).toList();

      final int globalIndex = allImages.indexOf(selectedAsset);

      if (globalIndex != -1) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ImageViewerScreen(
              images: allImages,
              initialIndex: globalIndex,
            ),
          ),
        );
      }
    } catch (e) {
      print("Error opening full screen: $e");
    }
  }



  Future<void> shareImage(AssetEntity asset) async {
    final file = await asset.file;
    if (file != null) await Share.shareXFiles([XFile(file.path)]);
  }
}