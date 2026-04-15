import 'dart:io';
import 'package:boilerplate/core/navigation/main_navigation.dart';
import 'package:boilerplate/core/services/supabase_data_service.dart';
import 'package:boilerplate/core/utils/app_state_wrapper.dart';
import 'package:boilerplate/core/design_system/app_colors.dart';
import 'package:boilerplate/features/home/data/models/grade_model.dart';
import 'package:boilerplate/features/home/data/models/shared_product_model.dart';
import 'package:boilerplate/features/shared_products/presentation/screens/shared_products_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class ShareProductScreen extends StatefulWidget {
  const ShareProductScreen({super.key});

  @override
  State<ShareProductScreen> createState() => _ShareProductScreenState();
}

class _ShareProductScreenState extends State<ShareProductScreen> {
  final _supabase = SupabaseDataService.instance;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  List<GradeModel> _grades = [];
  int? _selectedGradeId;
  File? _selectedImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadGrades();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadGrades() async {
    final grades = await _supabase.getAllGrades();
    setState(() {
      _grades = grades;
      if (grades.isNotEmpty) _selectedGradeId = grades.first.id;
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _selectedImage = File(image.path));
    }
  }

  Future<void> _submitProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImage == null) {
      _showSnack(tr('create_err_photo'), isError: true);
      return;
    }
    if (_selectedGradeId == null) {
      _showSnack(tr('create_err_grade'), isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final grade = _grades.firstWhere((g) => g.id == _selectedGradeId);
      // Upload image to Supabase Storage and get public URL
      final imageUrl = await _supabase.uploadProductImage(_selectedImage!);
      final product = SharedProductModel(
        id: 0,
        uploaderName: _nameController.text.trim(),
        gradeId: _selectedGradeId!,
        gradeName: grade.name,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
      );
      await _supabase.insertSharedProduct(product);
      if (mounted) {
        _showSnack(tr('create_success'));
        _nameController.clear();
        _titleController.clear();
        _descriptionController.clear();
        setState(() {
          _selectedImage = null;
          _selectedGradeId = _grades.isNotEmpty ? _grades.first.id : null;
        });
        // Refresh gallery and switch to it
        SharedProductsScreen.triggerRefresh();
        MainNavigation.switchTab.value = 2;
      }
    } catch (e) {
      if (mounted) _showSnack(tr('create_err_generic', namedArgs: {'error': e.toString()}), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AppStateWrapper(
        builder: (colors, texts, colorScheme) => SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── App Bar ─────────────────────────────────────────────
                _ShareAppBar(colors: colors),
                // ── Content ─────────────────────────────────────────────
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
                          tr('create_heading'),
                          style: TextStyle(
                            fontSize: 28.sp,
                            fontWeight: FontWeight.bold,
                            color: colors.primaryLight,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          tr('create_subheading'),
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: colors.mutedForegroundLight,
                          ),
                        ),
                        SizedBox(height: 24.h),

                        // ── Image Picker ──────────────────────────────
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            height: 180.h,
                            decoration: BoxDecoration(
                              color: colors.lightBlue,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: colors.blue.withValues(alpha: 0.4),
                                width: 2,
                                strokeAlign: BorderSide.strokeAlignOutside,
                              ),
                            ),
                            child: _selectedImage != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(14.r),
                                    child: Image.file(
                                      _selectedImage!,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: EdgeInsets.all(14.r),
                                        decoration: BoxDecoration(
                                          color: colors.white,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: colors.blue
                                                  .withValues(alpha: 0.15),
                                              blurRadius: 12.r,
                                              offset: Offset(0, 4.h),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          Icons.add_a_photo_rounded,
                                          size: 28.sp,
                                          color: colors.blue,
                                        ),
                                      ),
                                      SizedBox(height: 12.h),
                                      Text(
                                        tr('create_add_photo'),
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.bold,
                                          color: colors.blue,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        tr('create_photo_hint'),
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: colors.mutedForegroundLight,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // ── Form Fields ───────────────────────────────
                        _FormLabel(label: tr('create_name_label'), colors: colors),
                        SizedBox(height: 6.h),
                        _StyledTextField(
                          controller: _nameController,
                          hint: tr('create_name_hint'),
                          icon: Icons.person_rounded,
                          colors: colors,
                          validator: (v) =>
                              v == null || v.isEmpty ? tr('create_err_name') : null,
                        ),
                        SizedBox(height: 16.h),

                        _FormLabel(label: tr('create_grade_label'), colors: colors),
                        SizedBox(height: 6.h),
                        _StyledDropdown(
                          key: ValueKey(_selectedGradeId),
                          grades: _grades,
                          selectedId: _selectedGradeId,
                          colors: colors,
                          onChanged: (v) => setState(() => _selectedGradeId = v),
                        ),
                        SizedBox(height: 16.h),

                        _FormLabel(label: tr('create_title_label'), colors: colors),
                        SizedBox(height: 6.h),
                        _StyledTextField(
                          controller: _titleController,
                          hint: tr('create_title_hint'),
                          icon: Icons.edit_rounded,
                          colors: colors,
                          validator: (v) =>
                              v == null || v.isEmpty ? tr('create_err_title') : null,
                        ),
                        SizedBox(height: 16.h),

                        _FormLabel(label: tr('create_desc_label'), colors: colors),
                        SizedBox(height: 6.h),
                        _StyledTextField(
                          controller: _descriptionController,
                          hint: tr('create_desc_hint'),
                          icon: Icons.description_rounded,
                          colors: colors,
                          maxLines: 4,
                          validator: (v) =>
                              v == null || v.isEmpty ? tr('create_err_desc') : null,
                        ),
                        SizedBox(height: 28.h),

                        // ── Submit Button ─────────────────────────────
                        GestureDetector(
                          onTap: _isLoading ? null : _submitProduct,
                          child: Container(
                            width: double.infinity,
                            height: 54.h,
                            decoration: BoxDecoration(
                              color: _isLoading
                                  ? colors.primaryLight.withValues(alpha: 0.6)
                                  : colors.primaryLight,
                              borderRadius: BorderRadius.circular(14.r),
                              boxShadow: [
                                BoxShadow(
                                  color: colors.primaryLight
                                      .withValues(alpha: 0.3),
                                  blurRadius: 12.r,
                                  offset: Offset(0, 5.h),
                                ),
                              ],
                            ),
                            child: _isLoading
                                ? Center(
                                    child: SizedBox(
                                      width: 24.w,
                                      height: 24.w,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                        strokeCap: StrokeCap.round,
                                      ),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.rocket_launch_rounded,
                                        color: Colors.white,
                                        size: 20.sp,
                                      ),
                                      SizedBox(width: 10.w),
                                      Text(
                                        tr('create_submit'),
                                        style: TextStyle(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Form Label ───────────────────────────────────────────────────────────────

class _FormLabel extends StatelessWidget {
  final String label;
  final AppColors colors;
  const _FormLabel({required this.label, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: colors.primaryLight,
      ),
    );
  }
}

// ─── Styled TextField ─────────────────────────────────────────────────────────

class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final AppColors colors;
  final int maxLines;
  final String? Function(String?)? validator;

  const _StyledTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    required this.colors,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: TextStyle(fontSize: 14.sp, color: colors.primaryLight),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 14.sp,
          color: colors.mutedForegroundLight,
        ),
        prefixIcon: Icon(icon, size: 18.sp, color: colors.mutedForegroundLight),
        filled: true,
        fillColor: const Color(0xFFF8F9FF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: colors.borderLight, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: colors.borderLight, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: colors.blue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: colors.redError, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: colors.redError, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: maxLines > 1 ? 14.h : 0,
        ),
      ),
    );
  }
}

// ─── Styled Dropdown ──────────────────────────────────────────────────────────

class _StyledDropdown extends StatelessWidget {
  final List<GradeModel> grades;
  final int? selectedId;
  final AppColors colors;
  final ValueChanged<int?> onChanged;

  const _StyledDropdown({
    super.key,
    required this.grades,
    required this.selectedId,
    required this.colors,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: selectedId,
      decoration: InputDecoration(
        prefixIcon: Icon(
          Icons.school_rounded,
          size: 18.sp,
          color: colors.mutedForegroundLight,
        ),
        filled: true,
        fillColor: const Color(0xFFF8F9FF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: colors.borderLight, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: colors.borderLight, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: colors.blue, width: 2),
        ),
      ),
      style: TextStyle(fontSize: 14.sp, color: colors.primaryLight),
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: colors.mutedForegroundLight,
      ),
      items: grades
          .map(
            (g) => DropdownMenuItem(
              value: g.id,
              child: Text(g.name),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: (v) => v == null ? tr('create_err_grade') : null,
    );
  }
}

// ─── App Bar ──────────────────────────────────────────────────────────────────

class _ShareAppBar extends StatelessWidget {
  final AppColors colors;
  const _ShareAppBar({required this.colors});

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
                tr('create_title'),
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
