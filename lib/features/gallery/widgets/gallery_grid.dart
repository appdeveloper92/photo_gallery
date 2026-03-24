import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'image_tile.dart';

class GalleryGrid extends StatelessWidget {
  final List<AssetEntity> assets;        // ওই নির্দিষ্ট তারিখের ছবিগুলোর লিস্ট
  final bool isSelectionMode;            // সিলেকশন মোড চালু আছে কি না
  final List<AssetEntity> selectedAssets; // বর্তমানে কতগুলো ছবি সিলেক্টেড
  final Function(AssetEntity) onToggleSelection; // সিলেক্ট/আনসিলেক্ট করার ফাংশন
  final Function(int) onTapImage;        // ছবিতে ট্যাপ করলে ফুল স্ক্রিন ওপেন করার ফাংশন
  final int startIndex;                  // ওই সেকশনের প্রথম ছবির মেইন ইনডেক্স

  const GalleryGrid({
    super.key,
    required this.assets,
    required this.isSelectionMode,
    required this.selectedAssets,
    required this.onToggleSelection,
    required this.onTapImage,
    required this.startIndex,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,         // প্রতি সারিতে ৩টি ছবি (১ম ছবির মতো)
          mainAxisSpacing: 4,        // ছবির মাঝে উপর-নিচ গ্যাপ
          crossAxisSpacing: 4,       // ছবির মাঝে ডানে-বামে গ্যাপ
          childAspectRatio: 1.0,     // ছবিগুলো বর্গাকার হবে
        ),
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final asset = assets[index];
            final isSelected = selectedAssets.contains(asset);

            return GestureDetector(
              onLongPress: () => onToggleSelection(asset),
              onTap: () {
                if (isSelectionMode) {
                  onToggleSelection(asset);
                } else {
                  onTapImage(index);
                }
              },
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ImageTile(image: asset),
                  ),

                  if (isSelectionMode)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Icon(
                        isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: isSelected ? Colors.blue : Colors.white70,
                        size: 24,
                      ),
                    ),

                  if (isSelected)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
            );
          },
          childCount: assets.length,
        ),
      ),
    );
  }
}