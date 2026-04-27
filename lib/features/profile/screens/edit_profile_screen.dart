import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../services/firestore_service.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey         = GlobalKey<FormState>();
  final _firstNameCtrl   = TextEditingController();
  final _lastNameCtrl    = TextEditingController();
  final _phoneCtrl       = TextEditingController();
  final _universityCtrl  = TextEditingController();

  bool _isLoading  = false;
  bool _prefilled  = false;

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _universityCtrl.dispose();
    super.dispose();
  }

  void _prefill(Map<String, dynamic> data) {
    if (_prefilled) return;
    _prefilled = true;
    _firstNameCtrl.text  = data['firstName']  as String? ?? '';
    _lastNameCtrl.text   = data['lastName']   as String? ?? '';
    _phoneCtrl.text      = data['phone']      as String? ?? '';
    _universityCtrl.text = data['university'] as String? ?? '';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final uid       = FirebaseAuth.instance.currentUser!.uid;
      final firstName = _firstNameCtrl.text.trim();
      final lastName  = _lastNameCtrl.text.trim();
      await FirestoreService().updateUser(uid, {
        'firstName':  firstName,
        'lastName':   lastName,
        'fullName':   '$firstName $lastName',
        'phone':      _phoneCtrl.text.trim(),
        'university': _universityCtrl.text.trim(),
      });
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack('Profile updated successfully!', isError: false);
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack('Failed to save. Please try again.', isError: true);
    }
  }

  void _showSnack(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: isError ? AppColors.error : AppColors.green,
        behavior:        SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusMd)),
        ),
        margin: const EdgeInsets.all(AppSizes.lg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    if (userAsync.value != null) _prefill(userAsync.value!);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            // ── Top bar ──────────────────────────────────────────────────
            Container(
              color:   AppColors.green,
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSizes.md,
                AppSizes.screenPadding,
                AppSizes.xl,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width:  38,
                      height: 38,
                      decoration: BoxDecoration(
                        color:        Colors.white12,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size:  AppSizes.iconSm,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  const Expanded(
                    child: Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize:   AppSizes.fontLg,
                        fontWeight: FontWeight.w900,
                        color:      Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Form ─────────────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // Name row
                      Row(
                        children: [
                          Expanded(
                            child: _Field(
                              label:      'First Name',
                              controller: _firstNameCtrl,
                              hint:       'John',
                              validator:  (v) {
                                if (v == null || v.trim().isEmpty) return 'Required';
                                if (v.trim().length < 2) return 'Too short';
                                if (!RegExp(r"^[a-zA-Z\s'-]+$").hasMatch(v.trim())) return 'Letters only';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSizes.md),
                          Expanded(
                            child: _Field(
                              label:      'Last Name',
                              controller: _lastNameCtrl,
                              hint:       'Doe',
                              validator:  (v) {
                                if (v == null || v.trim().isEmpty) return 'Required';
                                if (v.trim().length < 2) return 'Too short';
                                if (!RegExp(r"^[a-zA-Z\s'-]+$").hasMatch(v.trim())) return 'Letters only';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSizes.md),

                      _Field(
                        label:       'Phone Number',
                        controller:  _phoneCtrl,
                        hint:        '0241234567',
                        keyboardType: TextInputType.phone,
                        validator:   (v) {
                          if (v == null || v.trim().isEmpty) return 'Phone number is required';
                          final digits = v.trim().replaceAll(RegExp(r'[\s\-()]'), '');
                          if (RegExp(r'^\+233\d{9}$').hasMatch(digits)) return null;
                          if (RegExp(r'^0\d{9}$').hasMatch(digits)) return null;
                          return 'Enter a valid Ghana number (e.g. 0241234567)';
                        },
                        prefixIcon: Icons.phone_outlined,
                      ),

                      const SizedBox(height: AppSizes.md),

                      _Field(
                        label:      'University',
                        controller: _universityCtrl,
                        hint:       'e.g. Ashesi University',
                        validator:  (v) {
                          if (v == null || v.trim().isEmpty) return 'University is required';
                          if (v.trim().length < 3) return 'Please enter your full university name';
                          return null;
                        },
                        prefixIcon: Icons.school_outlined,
                      ),

                      const SizedBox(height: AppSizes.xxxl),

                      // Save button
                      _isLoading
                          ? _LoadingButton()
                          : SizedBox(
                              width:  double.infinity,
                              height: AppSizes.buttonHeight,
                              child:  ElevatedButton(
                                onPressed: _save,
                                child: const Text('Save Changes'),
                              ),
                            ),

                      const SizedBox(height: AppSizes.lg),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sub Widgets ───────────────────────────────────────────────────────────────

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.hint,
    required this.validator,
    this.keyboardType,
    this.prefixIcon,
  });

  final String                  label;
  final TextEditingController   controller;
  final String                  hint;
  final String? Function(String?) validator;
  final TextInputType?           keyboardType;
  final IconData?                prefixIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize:   AppSizes.fontSm,
            fontWeight: FontWeight.w700,
            color:      AppColors.textBody,
          ),
        ),
        const SizedBox(height: AppSizes.xs),
        TextFormField(
          controller:        controller,
          keyboardType:      keyboardType,
          textCapitalization: TextCapitalization.words,
          validator:         validator,
          decoration: InputDecoration(
            hintText:   hint,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: AppColors.textMuted, size: AppSizes.iconMd)
                : null,
          ),
        ),
      ],
    );
  }
}

class _LoadingButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width:  double.infinity,
      height: AppSizes.buttonHeight,
      decoration: BoxDecoration(
        color:        AppColors.orange.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: const Center(
        child: SizedBox(
          width:  22,
          height: 22,
          child:  CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
        ),
      ),
    );
  }
}
