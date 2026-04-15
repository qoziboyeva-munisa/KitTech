import 'package:boilerplate/core/navigation/main_navigation.dart';
import 'package:boilerplate/core/services/supabase_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  static const _bg = Color(0xFFF8F9FF);
  static const _blue = Color(0xFF2B7FFF);
  static const _primary = Color(0xFF030213);
  static const _muted = Color(0xFF707081);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await SupabaseService.signUp(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainNavigation()),
          (_) => false,
        );
      }
    } on AuthException catch (e) {
      _showError(_localizeAuthError(e.message));
    } catch (e) {
      _showError(tr('auth_error_generic'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _localizeAuthError(String message) {
    final m = message.toLowerCase();
    if (m.contains('user already registered') || m.contains('email already')) {
      return tr('auth_error_email_taken');
    }
    if (m.contains('email not confirmed')) {
      return tr('auth_error_email_not_confirmed');
    }
    if (m.contains('too many requests') || m.contains('rate limit')) {
      return tr('auth_error_too_many_requests');
    }
    if (m.contains('weak password') || m.contains('password should')) {
      return tr('auth_error_weak_password');
    }
    return tr('auth_error_generic');
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFFEF4444),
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
      backgroundColor: _bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 8.r,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16.sp,
                      color: _primary,
                    ),
                  ),
                ),
                SizedBox(height: 28.h),

                Text(
                  tr('auth_register_title'),
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  tr('auth_register_subtitle'),
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: _muted,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 36.h),

                // Name
                _FieldLabel(label: tr('auth_name')),
                SizedBox(height: 6.h),
                _AuthField(
                  controller: _nameController,
                  hint: tr('auth_name_hint'),
                  icon: Icons.person_outline_rounded,
                  validator: (v) =>
                      v == null || v.isEmpty ? tr('auth_name_required') : null,
                ),
                SizedBox(height: 18.h),

                // Email
                _FieldLabel(label: tr('auth_email')),
                SizedBox(height: 6.h),
                _AuthField(
                  controller: _emailController,
                  hint: tr('auth_email_hint'),
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return tr('auth_email_required');
                    if (!v.contains('@')) return tr('auth_email_invalid');
                    return null;
                  },
                ),
                SizedBox(height: 18.h),

                // Password
                _FieldLabel(label: tr('auth_password')),
                SizedBox(height: 6.h),
                _AuthField(
                  controller: _passwordController,
                  hint: tr('auth_password_hint'),
                  icon: Icons.lock_outline_rounded,
                  obscure: _obscure,
                  suffixIcon: GestureDetector(
                    onTap: () => setState(() => _obscure = !_obscure),
                    child: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20.sp,
                      color: _muted,
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return tr('auth_password_required');
                    if (v.length < 6) return tr('auth_password_short');
                    return null;
                  },
                ),
                SizedBox(height: 36.h),

                // Register button
                GestureDetector(
                  onTap: _loading ? null : _register,
                  child: Container(
                    width: double.infinity,
                    height: 54.h,
                    decoration: BoxDecoration(
                      color: _loading ? _blue.withValues(alpha: 0.6) : _blue,
                      borderRadius: BorderRadius.circular(14.r),
                      boxShadow: [
                        BoxShadow(
                          color: _blue.withValues(alpha: 0.3),
                          blurRadius: 12.r,
                          offset: Offset(0, 5.h),
                        ),
                      ],
                    ),
                    child: _loading
                        ? Center(
                            child: SizedBox(
                              width: 22.w,
                              height: 22.w,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                                strokeCap: StrokeCap.round,
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              tr('auth_register_btn'),
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                  ),
                ),
                SizedBox(height: 20.h),

                // Login link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tr('auth_has_account'),
                      style: TextStyle(fontSize: 14.sp, color: _muted),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        tr('auth_login_link'),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: _blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF030213),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const _AuthField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(fontSize: 14.sp, color: const Color(0xFF030213)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 14.sp, color: const Color(0xFF707081)),
        prefixIcon: Icon(icon, size: 18.sp, color: const Color(0xFF707081)),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFF2B7FFF), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
      ),
    );
  }
}
