import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../data/models/product_list_model.dart';

class ProductDetailsPage extends StatelessWidget {
  final String? categoryId;
  final String? title;
  final double? price;
  final String? description;
  final String? category;
  final String? image;
  final Rating? rating;

  const ProductDetailsPage({
    super.key,
    this.categoryId,
    this.title,
    this.price,
    this.description,
    this.image,
    this.category,
    this.rating,
  });

  String _formatPrice(double? price) {
    if (price == null) return '';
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
    final r = rating?.rate ?? 0;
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
        return Icon(icon, size: 18.sp, color: const Color(0xFFE8943A));
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF7FAFC),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: const Color(0xFFF7F4EE),
          elevation: 0,
          titleSpacing: 0,
          title: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
            child: Row(
              children: [
                InkWell(
                  onTap: () => context.pop(),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Color(0xFF1A1A1A),
                    size: 25,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    title.toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF183954),
                      fontSize: 18.sp,
                      fontFamily: 'Figtree-Bold',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 160.w,
                  height: 160.h,
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F4EE),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: (image != null && image!.isNotEmpty)
                      ? Image.network(
                    image!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.category,
                        size: 40, color: Color(0xFF183954)),
                  )
                      : const Icon(Icons.category,
                      size: 40, color: Color(0xFF183954)),
                ),
              ),
              SizedBox(height: 20.h),
              Center(
                child: Text(
                  title.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF183954),
                    fontSize: 20.sp,
                    fontFamily: 'Figtree-Bold',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (category != null && category!.isNotEmpty) ...[
                SizedBox(height: 6.h),
                Center(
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
                      category!,
                      style: TextStyle(
                        color: const Color(0xFF183954).withOpacity(0.7),
                        fontSize: 12.sp,
                        fontFamily: 'Figtree-Medium',
                      ),
                    ),
                  ),
                ),
              ],
              SizedBox(height: 12.h),
              Center(
                child: Text(
                  _formatPrice(price),
                  style: TextStyle(
                    color: const Color(0xFF183954),
                    fontSize: 22.sp,
                    fontFamily: 'Figtree-Bold',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (rating != null) ...[
                SizedBox(height: 8.h),
                Center(
                  child: Column(
                    children: [
                      _buildStars(),
                      SizedBox(height: 4.h),
                      Text(
                        '${rating!.rate?.toStringAsFixed(1) ?? '0.0'} · ${rating!.count ?? 0} ratings',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12.sp,
                          fontFamily: 'Figtree-Medium',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: 24.h),
              Text(
                'About',
                style: TextStyle(
                  color: AppConfig.primaryColor,
                  fontSize: 16.sp,
                  fontFamily: 'Figtree-Bold',
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                description.toString(),
                style: TextStyle(
                  color: const Color(0xFF183954),
                  fontSize: 14.sp,
                  fontFamily: 'Figtree-Medium',
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}