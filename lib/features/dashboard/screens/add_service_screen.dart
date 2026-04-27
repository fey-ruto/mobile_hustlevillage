import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../models/service_model.dart';
import '../../../services/cloudinary_service.dart';
import '../../../services/firestore_service.dart';

class AddServiceScreen extends StatefulWidget {
  const AddServiceScreen({super.key});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {

  final _formKey                = GlobalKey<FormState>();
  final _titleController        = TextEditingController();
  final _descController         = TextEditingController();
  final _priceController        = TextEditingController();
  final _expressPriceController = TextEditingController();
  final _deliveryStdController  = TextEditingController();
  final _deliveryExpController  = TextEditingController();
  final _portfolioController    = TextEditingController();

  String? _selectedCategory;
  File?   _pickedImage;
  bool    _useImageUpload = true;
  bool    _isLoading      = false;

  static const List<String> _categories = [
    'Design & Creative',
    'Tutoring',
    'Tech & Dev',
    'Food & Baking',
    'Events & Music',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _expressPriceController.dispose();
    _deliveryStdController.dispose();
    _deliveryExpController.dispose();
    _portfolioController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source:       ImageSource.gallery,
      imageQuality: 70,
      maxWidth:     1200,
    );
    if (picked != null) setState(() => _pickedImage = File(picked.path));
  }

  Future<String> _uploadImage(File image) async {
    return CloudinaryService().uploadImage(image, folder: 'services');
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      _showSnack('Please select a category', isError: true);
      return;
    }
    setState(() => _isLoading = true);

    final uid        = FirebaseAuth.instance.currentUser?.uid ?? '';
    final userModel  = await FirestoreService().getUser(uid);
    final rawName    = userModel?.fullName ?? '';
    final sellerName = rawName.trim().isNotEmpty
        ? rawName
        : FirebaseAuth.instance.currentUser?.displayName ?? 'Hustler';
    final university = userModel?.university ?? 'Ashesi University';

    String? imageUrl;
    if (_useImageUpload && _pickedImage != null) {
      try {
        imageUrl = await _uploadImage(_pickedImage!);
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        _showSnack('Image upload failed: $e', isError: true);
        return;
      }
    }

    final portfolioLink = (!_useImageUpload && _portfolioController.text.trim().isNotEmpty)
        ? _portfolioController.text.trim()
        : null;

    final price        = int.tryParse(_priceController.text.trim()) ?? 0;
    final expressPrice = _expressPriceController.text.trim().isEmpty
        ? null
        : int.tryParse(_expressPriceController.text.trim());

    final service = ServiceModel(
      id:               '',
      title:            _titleController.text.trim(),
      description:      _descController.text.trim(),
      category:         _selectedCategory!,
      price:            price,
      expressPrice:     expressPrice,
      deliveryStandard: _deliveryStdController.text.trim(),
      deliveryExpress:  _deliveryExpController.text.trim().isEmpty
          ? null
          : _deliveryExpController.text.trim(),
      sellerId:         uid,
      sellerName:       sellerName,
      university:       university,
      rating:           0.0,
      reviews:          0,
      portfolio:        portfolioLink,
      imageUrl:         imageUrl,
      active:           true,
    );

    try {
      await FirestoreService().addService(service);
      if (!mounted) return;
      _showSnack('Service listed successfully!', isError: false);
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack('Failed to save: $e', isError: true);
    }
  }

  void _showSnack(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: isError ? AppColors.error : AppColors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
        margin: const EdgeInsets.all(AppSizes.lg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        elevation:       0,
        title: const Text(
          'Add New Service',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: AppSizes.fontLg),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: AppSizes.sm),

              // ── Title ───────────────────────────────────────────────────
              const _FieldLabel(label: 'Service Title'),
              const SizedBox(height: AppSizes.xs),
              TextFormField(
                controller:         _titleController,
                textCapitalization: TextCapitalization.words,
                textInputAction:    TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'e.g. Logo Design, Math Tutoring',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Title is required';
                  if (v.trim().length < 5) return 'At least 5 characters';
                  return null;
                },
              ),

              const SizedBox(height: AppSizes.md),

              // ── Category ────────────────────────────────────────────────
              const _FieldLabel(label: 'Category'),
              const SizedBox(height: AppSizes.xs),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                hint:         const Text('Select a category'),
                decoration:   const InputDecoration(),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
                validator: (v) =>
                    v == null ? 'Please select a category' : null,
              ),

              const SizedBox(height: AppSizes.md),

              // ── Description ─────────────────────────────────────────────
              const _FieldLabel(label: 'Description'),
              const SizedBox(height: AppSizes.xs),
              TextFormField(
                controller:     _descController,
                maxLines:       4,
                keyboardType:   TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  hintText:           'Describe your service, experience, and what buyers get…',
                  alignLabelWithHint: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Description is required';
                  if (v.trim().length < 20) return 'At least 20 characters';
                  return null;
                },
              ),

              const SizedBox(height: AppSizes.md),

              // ── Price Row ───────────────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FieldLabel(label: 'Standard Price (GH₵)'),
                        const SizedBox(height: AppSizes.xs),
                        TextFormField(
                          controller:      _priceController,
                          keyboardType:    TextInputType.number,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(hintText: '0 = on request'),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Required';
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FieldLabel(label: 'Express Price (GH₵)'),
                        const SizedBox(height: AppSizes.xs),
                        TextFormField(
                          controller:      _expressPriceController,
                          keyboardType:    TextInputType.number,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(hintText: 'Optional'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSizes.md),

              // ── Delivery Row ────────────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FieldLabel(label: 'Standard Delivery'),
                        const SizedBox(height: AppSizes.xs),
                        TextFormField(
                          controller:     _deliveryStdController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(hintText: '5-10 days'),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Required';
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FieldLabel(label: 'Express Delivery'),
                        const SizedBox(height: AppSizes.xs),
                        TextFormField(
                          controller:     _deliveryExpController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(hintText: '1-2 days'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSizes.xl),

              // ── Portfolio / Image section ────────────────────────────────
              const _FieldLabel(label: 'Portfolio (choose one)'),
              const SizedBox(height: AppSizes.sm),

              // Toggle — plain Container, no animation
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _useImageUpload = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: AppSizes.sm),
                            color: _useImageUpload
                                ? AppColors.green
                                : AppColors.backgroundCard,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image_outlined,
                                    size:  16,
                                    color: _useImageUpload
                                        ? Colors.white
                                        : AppColors.textMuted),
                                const SizedBox(width: 6),
                                Text(
                                  'Upload Image',
                                  style: TextStyle(
                                    fontSize:   AppSizes.fontSm,
                                    fontWeight: FontWeight.w700,
                                    color: _useImageUpload
                                        ? Colors.white
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(width: 1, height: 40, color: AppColors.border),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _useImageUpload = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: AppSizes.sm),
                            color: !_useImageUpload
                                ? AppColors.green
                                : AppColors.backgroundCard,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.link_rounded,
                                    size:  16,
                                    color: !_useImageUpload
                                        ? Colors.white
                                        : AppColors.textMuted),
                                const SizedBox(width: 6),
                                Text(
                                  'Add Link',
                                  style: TextStyle(
                                    fontSize:   AppSizes.fontSm,
                                    fontWeight: FontWeight.w700,
                                    color: !_useImageUpload
                                        ? Colors.white
                                        : AppColors.textMuted,
                                  ),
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

              const SizedBox(height: AppSizes.md),

              // Upload section
              if (_useImageUpload) ...[
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width:  double.infinity,
                    height: 160,
                    decoration: BoxDecoration(
                      color:        AppColors.backgroundCard,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      border: Border.all(
                        color: AppColors.border,
                        width: 1.5,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: _pickedImage != null
                        ? Stack(
                            children: [
                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusMd),
                                child: Image.file(
                                  _pickedImage!,
                                  width:  double.infinity,
                                  height: 160,
                                  fit:    BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top:   8,
                                right: 8,
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _pickedImage = null),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close_rounded,
                                        color: Colors.white, size: 16),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 8,
                                right:  8,
                                child: GestureDetector(
                                  onTap: _pickImage,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: AppSizes.sm,
                                        vertical:   4),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(
                                          AppSizes.radiusSm),
                                    ),
                                    child: const Text(
                                      'Change',
                                      style: TextStyle(
                                          color:      Colors.white,
                                          fontSize:   AppSizes.fontXs,
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined,
                                  size:  40,
                                  color: AppColors.textMuted),
                              SizedBox(height: AppSizes.sm),
                              Text(
                                'Tap to upload a photo of your work',
                                style: TextStyle(
                                  fontSize: AppSizes.fontSm,
                                  color:    AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],

              // Link section
              if (!_useImageUpload) ...[
                TextFormField(
                  controller:   _portfolioController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText:   'https://your-portfolio.com',
                    prefixIcon: Icon(
                      Icons.link_rounded,
                      color: AppColors.textMuted,
                      size:  AppSizes.iconMd,
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Portfolio URL is required';
                    }
                    if (!v.trim().startsWith('http')) {
                      return 'Must start with http or https';
                    }
                    return null;
                  },
                ),
              ],

              const SizedBox(height: AppSizes.xxxl),

              // ── Submit ──────────────────────────────────────────────────
              _isLoading
                  ? Container(
                      width:  double.infinity,
                      height: AppSizes.buttonHeight,
                      decoration: BoxDecoration(
                        color: AppColors.orange.withValues(alpha: 0.7),
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusFull),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width:  22,
                          height: 22,
                          child:  CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color:       Colors.white,
                          ),
                        ),
                      ),
                    )
                  : ElevatedButton(
                      onPressed: _submit,
                      child: const Text('List My Service'),
                    ),

              const SizedBox(height: AppSizes.xl),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Field Label ───────────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize:   AppSizes.fontSm,
        fontWeight: FontWeight.w700,
        color:      AppColors.textBody,
      ),
    );
  }
}
