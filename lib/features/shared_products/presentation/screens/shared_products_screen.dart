import 'dart:async';
import 'package:boilerplate/core/services/supabase_data_service.dart';
import 'package:boilerplate/core/utils/app_state_wrapper.dart';
import 'package:boilerplate/core/design_system/app_colors.dart';
import 'package:boilerplate/features/home/data/models/shared_product_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedProductsScreen extends StatefulWidget {
  const SharedProductsScreen({super.key});

  // Call this from anywhere to trigger a gallery refresh.
  static final _refreshStream = StreamController<void>.broadcast();
  static void triggerRefresh() => _refreshStream.add(null);

  @override
  State<SharedProductsScreen> createState() => _SharedProductsScreenState();
}

class _SharedProductsScreenState extends State<SharedProductsScreen> {
  final _supabase = SupabaseDataService.instance;
  List<SharedProductModel> _products = [];
  bool _isLoading = true;
  int? _selectedGradeFilter;
  Set<int> _likedIds = {};
  late StreamSubscription _refreshSub;

  List<(int?, String)> get _filters => [
        (null, tr('gallery_all')),
        (1, '1-sinf'),
        (2, '2-sinf'),
        (3, '3-sinf'),
        (4, '4-sinf'),
      ];

  @override
  void initState() {
    super.initState();
    _loadLikedIds();
    _loadProducts();
    _refreshSub = SharedProductsScreen._refreshStream.stream.listen((_) {
      _loadProducts();
    });
  }

  @override
  void dispose() {
    _refreshSub.cancel();
    super.dispose();
  }

  Future<void> _loadLikedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('liked_product_ids') ?? [];
    if (mounted) setState(() => _likedIds = ids.map(int.parse).toSet());
  }

  Future<void> _loadProducts() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final products = _selectedGradeFilter != null
        ? await _supabase.getSharedProductsByGrade(_selectedGradeFilter!)
        : await _supabase.getAllSharedProducts();
    if (mounted) setState(() { _products = products; _isLoading = false; });
  }

  Future<void> _toggleLike(SharedProductModel product) async {
    final isLiked = _likedIds.contains(product.id);
    final prefs = await SharedPreferences.getInstance();

    // Optimistic update
    setState(() {
      if (isLiked) {
        _likedIds.remove(product.id);
      } else {
        _likedIds.add(product.id);
      }
      final idx = _products.indexWhere((p) => p.id == product.id);
      if (idx != -1) {
        final p = _products[idx];
        _products[idx] = SharedProductModel(
          id: p.id,
          uploaderName: p.uploaderName,
          gradeId: p.gradeId,
          gradeName: p.gradeName,
          title: p.title,
          description: p.description,
          imageUrl: p.imageUrl,
          createdAt: p.createdAt,
          likes: isLiked ? (p.likes - 1).clamp(0, 99999) : p.likes + 1,
        );
      }
    });

    // Persist locally
    await prefs.setStringList(
      'liked_product_ids',
      _likedIds.map((e) => e.toString()).toList(),
    );

    // Update Supabase
    try {
      if (isLiked) {
        await _supabase.decrementLike(product.id);
      } else {
        await _supabase.incrementLike(product.id);
      }
    } catch (_) {
      // Revert on failure
      await _loadProducts();
    }
  }

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Hozir';
    if (diff.inMinutes < 60) return '${diff.inMinutes} daqiqa avval';
    if (diff.inHours < 24) return '${diff.inHours} soat avval';
    return '${diff.inDays} kun avval';
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AppStateWrapper(
        builder: (colors, texts, colorScheme) => SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SharedAppBar(title: tr('gallery_title'), colors: colors),
              Expanded(
                child: RefreshIndicator(
                  color: colors.blue,
                  onRefresh: _loadProducts,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('gallery_heading'),
                          style: TextStyle(
                            fontSize: 26.sp,
                            fontWeight: FontWeight.bold,
                            color: colors.primaryLight,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          tr('gallery_subtitle'),
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: colors.mutedForegroundLight,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 18.h),
                        // Filter chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _filters.map((f) {
                              final isSelected = _selectedGradeFilter == f.$1;
                              return Padding(
                                padding: EdgeInsets.only(right: 10.w),
                                child: _FilterChip(
                                  label: f.$2,
                                  isSelected: isSelected,
                                  colors: colors,
                                  onTap: () {
                                    setState(() => _selectedGradeFilter = f.$1);
                                    _loadProducts();
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        SizedBox(height: 20.h),
                        _isLoading
                            ? Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 60.h),
                                  child: CircularProgressIndicator(
                                    color: colors.blue,
                                    strokeCap: StrokeCap.round,
                                  ),
                                ),
                              )
                            : _products.isEmpty
                                ? _EmptyState(colors: colors)
                                : Column(
                                    children: _products
                                        .map(
                                          (p) => Padding(
                                            padding: EdgeInsets.only(bottom: 20.h),
                                            child: _ProductCard(
                                              product: p,
                                              colors: colors,
                                              initials: _initials(p.uploaderName),
                                              relativeTime: _relativeTime(p.createdAt),
                                              isLiked: _likedIds.contains(p.id),
                                              onLikeTap: () => _toggleLike(p),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Filter Chip ──────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final AppColors colors;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: isSelected ? colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: isSelected ? colors.blue : colors.borderLight,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: colors.blue.withValues(alpha: 0.25),
                    blurRadius: 8.r,
                    offset: Offset(0, 3.h),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : colors.primaryLight,
          ),
        ),
      ),
    );
  }
}

// ─── Product Card ─────────────────────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final SharedProductModel product;
  final AppColors colors;
  final String initials;
  final String relativeTime;
  final bool isLiked;
  final VoidCallback onLikeTap;

  const _ProductCard({
    required this.product,
    required this.colors,
    required this.initials,
    required this.relativeTime,
    required this.isLiked,
    required this.onLikeTap,
  });

  @override
  Widget build(BuildContext context) {
    final gradeDotColor = product.gradeId == 1
        ? const Color(0xFFEF4444)
        : product.gradeId == 2
            ? const Color(0xFFF97316)
            : product.gradeId == 3
                ? const Color(0xFF2B7FFF)
                : const Color(0xFF7B61FF);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                child: CachedNetworkImage(
                  imageUrl: product.imageUrl,
                  width: double.infinity,
                  height: 220.h,
                  fit: BoxFit.cover,
                  placeholder: (c, u) => Container(
                    height: 220.h,
                    color: colors.lightBlue,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: colors.blue,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                  ),
                  errorWidget: (c, u, e) => Container(
                    height: 220.h,
                    color: colors.lightBlue,
                    child: Icon(
                      Icons.image_outlined,
                      size: 40.sp,
                      color: colors.mutedForegroundLight,
                    ),
                  ),
                ),
              ),
              // Grade badge
              Positioned(
                top: 12.h,
                left: 12.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7.w,
                        height: 7.w,
                        decoration: BoxDecoration(
                          color: gradeDotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        product.gradeName.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: colors.primaryLight,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Content
          Padding(
            padding: EdgeInsets.all(14.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  product.title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: colors.primaryLight,
                  ),
                ),
                if (product.description.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    product.description,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: colors.mutedForegroundLight,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                SizedBox(height: 12.h),
                // Uploader row
                Row(
                  children: [
                    Container(
                      width: 34.w,
                      height: 34.w,
                      decoration: BoxDecoration(
                        color: colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.uploaderName,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                            color: colors.primaryLight,
                          ),
                        ),
                        Text(
                          relativeTime,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: colors.mutedForegroundLight,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Like button
                    GestureDetector(
                      onTap: onLikeTap,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 7.h,
                        ),
                        decoration: BoxDecoration(
                          color: isLiked
                              ? const Color(0xFFEF4444).withValues(alpha: 0.1)
                              : colors.lightBlue,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isLiked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 16.sp,
                              color: isLiked
                                  ? const Color(0xFFEF4444)
                                  : colors.mutedForegroundLight,
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              '${product.likes}',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: isLiked
                                    ? const Color(0xFFEF4444)
                                    : colors.mutedForegroundLight,
                              ),
                            ),
                          ],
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
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final AppColors colors;
  const _EmptyState({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 60.h),
        child: Column(
          children: [
            Container(
              width: 100.w,
              height: 100.w,
              decoration: BoxDecoration(
                color: colors.lightBlue,
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Icon(
                Icons.photo_library_rounded,
                size: 52.sp,
                color: colors.blue,
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              tr('gallery_empty_title'),
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: colors.primaryLight,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              tr('gallery_empty_subtitle'),
              style: TextStyle(
                fontSize: 14.sp,
                color: colors.mutedForegroundLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── App Bar ──────────────────────────────────────────────────────────────────

class _SharedAppBar extends StatelessWidget {
  final String title;
  final AppColors colors;
  const _SharedAppBar({required this.title, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Row(
        children: [
          SizedBox(width: 24.w),
          Expanded(
            child: Center(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: colors.blue,
                ),
              ),
            ),
          ),
          SizedBox(width: 24.w),
        ],
      ),
    );
  }
}
