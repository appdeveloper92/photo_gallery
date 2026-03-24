import 'package:flutter/material.dart';
import '../../../core/theme/app_text_style.dart';
import '../../../core/theme/app_spacing.dart';

class DateHeader extends StatelessWidget {
  final String date;

  const DateHeader({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56.0,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: const [
          BoxShadow(
            blurRadius: 2,
            color: Colors.black12,
          )
        ],
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        date,
        style: AppTextStyle.dateHeader,
      ),
    );
  }
}

class DateHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String date;

  DateHeaderDelegate({required this.date});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return DateHeader(date: date);
  }

  @override
  double get maxExtent => 48.0; // ← এটা ঠিক রাখো বা 60.0 করো (যদি চাও বড় হোক)

  @override
  double get minExtent => 48.0; // ← এটাও 56.0 রাখো

  @override
  bool shouldRebuild(covariant DateHeaderDelegate oldDelegate) {
    return date != oldDelegate.date;
  }
}