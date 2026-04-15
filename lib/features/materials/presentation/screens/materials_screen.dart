import 'package:boilerplate/core/services/local_materials_service.dart';
import 'package:boilerplate/core/utils/app_state_wrapper.dart';
import 'package:boilerplate/core/design_system/app_colors.dart';
import 'package:boilerplate/features/home/data/models/material_model.dart';
import 'package:boilerplate/features/materials/presentation/screens/material_detail_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MaterialsScreen extends StatefulWidget {
  const MaterialsScreen({super.key});

  @override
  State<MaterialsScreen> createState() => _MaterialsScreenState();
}

class _MaterialsScreenState extends State<MaterialsScreen> {
  List<MaterialModel> _allMaterials = [];
  List<MaterialModel> _filtered = [];
  bool _isLoading = true;
  String _selectedCategory = 'all';
  String _lastLang = '';

  List<(String, String, IconData)> get _categories => [
    ('all', tr('materials_all'), Icons.grid_view_rounded),
    ('qog', tr('materials_paper'), Icons.description_rounded),
    ('qaychi', tr('materials_scissors'), Icons.content_cut_rounded),
    ('yelim', tr('materials_glue'), Icons.water_drop_rounded),
    ('qalam', tr('materials_pencils'), Icons.edit_rounded),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.locale.languageCode;
    if (lang != _lastLang) {
      _lastLang = lang;
      _loadMaterials(lang);
    }
  }

  Future<void> _loadMaterials(String lang) async {
    setState(() => _isLoading = true);
    final all = await LocalMaterialsService.instance.load(lang);
    if (mounted) {
      setState(() {
        _allMaterials = all;
        _applyFilter();
        _isLoading = false;
      });
    }
  }

  void _applyFilter() {
    if (_selectedCategory == 'all') {
      _filtered = List.from(_allMaterials);
    } else {
      _filtered = _allMaterials
          .where((m) => m.categoryId == _selectedCategory)
          .toList();
    }
  }

  void _selectCategory(String cat) {
    setState(() {
      _selectedCategory = cat;
      _applyFilter();
    });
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
              _AppBar(title: tr('app_name'), colors: colors),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('materials_title'),
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.bold,
                          color: colors.primaryLight,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        tr('materials_subtitle'),
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: colors.mutedForegroundLight,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      // Filter chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _categories.map((cat) {
                            final isSelected = _selectedCategory == cat.$1;
                            return Padding(
                              padding: EdgeInsets.only(right: 10.w),
                              child: _CategoryChip(
                                label: cat.$2,
                                icon: cat.$3,
                                isSelected: isSelected,
                                colors: colors,
                                onTap: () => _selectCategory(cat.$1),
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
                          : _filtered.isEmpty
                              ? _EmptyState(colors: colors)
                              : GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 14.w,
                                    mainAxisSpacing: 14.h,
                                    childAspectRatio: 0.88,
                                  ),
                                  itemCount: _filtered.length,
                                  itemBuilder: (c, i) => _MaterialCard(
                                    material: _filtered[i],
                                    colors: colors,
                                  ),
                                ),
                    ],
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

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final AppColors colors;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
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
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15.sp,
              color: isSelected ? Colors.white : colors.mutedForegroundLight,
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : colors.primaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MaterialCard extends StatelessWidget {
  final MaterialModel material;
  final AppColors colors;

  const _MaterialCard({required this.material, required this.colors});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MaterialDetailScreen(material: material),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 12.r,
              offset: Offset(0, 3.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                child: Image.asset(
                  material.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    color: colors.lightBlue,
                    child: Icon(
                      Icons.inventory_2_rounded,
                      size: 40.sp,
                      color: colors.mutedForegroundLight,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    material.name,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: colors.primaryLight,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    material.description,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: colors.mutedForegroundLight,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
                Icons.inventory_2_rounded,
                size: 52.sp,
                color: colors.blue,
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              tr('materials_empty_title'),
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: colors.primaryLight,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              tr('materials_empty_subtitle'),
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

class _AppBar extends StatelessWidget {
  final String title;
  final AppColors colors;
  const _AppBar({required this.title, required this.colors});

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
