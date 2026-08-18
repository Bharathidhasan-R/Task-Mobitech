import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../widgets/skeleton/skeleton_loader.dart';

class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(width: 1, color: Color(0xFFEDF2F7)),
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.05,
            child: SkeletonBox(
              width: double.infinity,
              height: double.infinity,
              borderRadius: 0,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 140.w, height: 14.h, borderRadius: 4),
                SizedBox(height: 8.h),
                SkeletonBox(width: 80.w, height: 14.h, borderRadius: 4),
                SizedBox(height: 8.h),
                SkeletonBox(width: 100.w, height: 12.h, borderRadius: 4),
                SizedBox(height: 8.h),
                SkeletonBox(width: 160.w, height: 10.h, borderRadius: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProductListSkeleton extends StatelessWidget {
  final int itemCount;

  const ProductListSkeleton({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: Column(
        children: List.generate(
          itemCount,
              (index) => Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: const ProductCardSkeleton(),
          ),
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final double? price;
  final double? rating;
  final String description;
  final VoidCallback onTap;
  final VoidCallback? onMoreTap;

  const ProductCard({
    super.key,
    required this.title,
    required this.imagePath,
    this.price,
    this.rating,
    required this.description,
    required this.onTap,
    this.onMoreTap,
  });

  String _formatPrice(double? price) {
    if (price == null) return '₹0/-';
    final intPart = price.toInt().toString();
    final reversed = intPart.split('').reversed.toList();
    final buffer = StringBuffer();
    for (int i = 0; i < reversed.length; i++) {
      if (i == 3 || (i > 3 && (i - 3) % 2 == 0)) buffer.write(',');
      buffer.write(reversed[i]);
    }
    return '₹${buffer.toString().split('').reversed.join()}/-';
  }

  Widget _buildStars() {
    final r = rating ?? 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        IconData icon;
        if (index < r.floor()) {
          icon = Icons.star;
        } else if (index < r) {
          icon = Icons.star_half;
        } else {
          icon = Icons.star_border;
        }
        return Icon(icon, size: 15.sp, color: const Color(0xFFE8943A));
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: ShapeDecoration(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            side: const BorderSide(width: 1, color: Color(0xFFEDF2F7)),
            borderRadius: BorderRadius.circular(12.r),
          ),
          shadows: const [
            BoxShadow(
              color: Color(0x0C101828),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.05,
              child: Container(
                color: const Color(0xFFF7F4EE),
                child: Image.network(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: const Color(0xFFF7F4EE),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF183954),
                      fontSize: 16.sp,
                      fontFamily: 'Figtree-Medium',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    _formatPrice(price),
                    style: TextStyle(
                      color: const Color(0xFF183954),
                      fontSize: 15.sp,
                      fontFamily: 'Figtree-Medium',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  _buildStars(),
                  SizedBox(height: 6.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFF183954).withOpacity(0.6),
                            fontSize: 13.sp,
                            fontFamily: 'Figtree-Medium',
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      GestureDetector(
                        onTap: onMoreTap,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F4EE),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            'More',
                            style: TextStyle(
                              color: const Color(0xFF183954),
                              fontSize: 12.sp,
                              fontFamily: 'Figtree-Medium',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}