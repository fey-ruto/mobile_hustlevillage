import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../navigation/app_router.dart';

class PaymentSuccessScreen extends StatefulWidget {
  const PaymentSuccessScreen({super.key, required this.receiptData});
  final Map<String, dynamic> receiptData;

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _animController;
  late Animation<double>   _scaleAnim;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 900),
    );
    _scaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve:  const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve:  const Interval(0.4, 1.0, curve: Curves.easeIn),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end:   Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve:  const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // Pull receipt data with fallbacks
  String get _serviceName =>
      widget.receiptData['serviceName'] as String? ?? 'Graphic Design';
  String get _sellerName =>
      widget.receiptData['sellerName'] as String? ?? 'Nana Kojo';
  double get _amount =>
      widget.receiptData['amount'] as double? ?? 55.0;
  String get _method =>
      widget.receiptData['method'] as String? ?? 'MTN Mobile Money';
  String get _orderId =>
      widget.receiptData['orderId'] as String? ?? '#HV-00421';
  String get _txnId =>
      widget.receiptData['txnId'] as String? ?? '#TXN-8820XK';
  String get _date {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            children: [

              const SizedBox(height: AppSizes.xxxl),

              // ── Success Icon ────────────────────────────────────────────
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width:  88,
                  height: 88,
                  decoration: const BoxDecoration(
                    color: AppColors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size:  44,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSizes.xl),

              // ── Title and subtitle ──────────────────────────────────────
              FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Column(
                    children: [
                      const Text(
                        AppStrings.paymentSuccess,
                        style: TextStyle(
                          fontSize:   AppSizes.fontXxl,
                          fontWeight: FontWeight.w900,
                          color:      AppColors.green,
                        ),
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        '${AppStrings.currency}${_amount.toStringAsFixed(2)} '
                        'received. $_sellerName has been\n'
                        'notified to begin your order.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: AppSizes.fontBase,
                          color:    AppColors.textMuted,
                          height:   1.5,
                        ),
                      ),

                      const SizedBox(height: AppSizes.xl),

                      // ── Amount Badge ──────────────────────────────────
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.xl,
                          vertical:   AppSizes.md,
                        ),
                        decoration: BoxDecoration(
                          color:        AppColors.orangeLight,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusFull,
                          ),
                        ),
                        child: Text(
                          '${AppStrings.currency}${_amount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize:   AppSizes.fontXxl,
                            fontWeight: FontWeight.w900,
                            color:      AppColors.orange,
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSizes.xl),

                      // ── Receipt Card ──────────────────────────────────
                      Container(
                        width:   double.infinity,
                        padding: const EdgeInsets.all(AppSizes.lg),
                        decoration: BoxDecoration(
                          color:        AppColors.backgroundCard,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusLg,
                          ),
                          border: Border.all(
                            color: AppColors.border,
                            width: .5,
                          ),
                        ),
                        child: Column(
                          children: [
                            _ReceiptRow(
                              label: 'Transaction ID',
                              value: _txnId,
                            ),
                            _ReceiptRow(
                              label: 'Order ID',
                              value: _orderId,
                            ),
                            _ReceiptRow(
                              label: 'Service',
                              value: _serviceName,
                            ),
                            _ReceiptRow(
                              label: 'Hustler',
                              value: _sellerName,
                            ),
                            _ReceiptRow(
                              label: 'Method',
                              value: _method,
                            ),
                            _ReceiptRow(
                              label: 'Date',
                              value: _date,
                            ),
                            _ReceiptRow(
                              label:      'Amount Paid',
                              value:      '${AppStrings.currency}'
                                  '${_amount.toStringAsFixed(2)}',
                              valueColor: AppColors.orange,
                              bold:       true,
                              isLast:     true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSizes.xl),

                      // ── Action Buttons ────────────────────────────────
                      ElevatedButton.icon(
                        onPressed: () {
                          final orderId = widget.receiptData['orderId'] as String? ?? '';
                          if (orderId.isNotEmpty) {
                            context.push('/track-order/$orderId');
                          } else {
                            context.go(AppRoutes.home);
                          }
                        },
                        icon:  const Icon(
                          Icons.track_changes_rounded,
                          size: AppSizes.iconSm,
                        ),
                        label: const Text(AppStrings.trackOrder),
                      ),

                      const SizedBox(height: AppSizes.sm),

                      OutlinedButton.icon(
                        onPressed: () => _showDownloadSnack(),
                        icon:  const Icon(
                          Icons.download_rounded,
                          size: AppSizes.iconSm,
                        ),
                        label: const Text(AppStrings.downloadReceipt),
                      ),

                      const SizedBox(height: AppSizes.xl),

                      // ── Go Home Link ──────────────────────────────────
                      GestureDetector(
                        onTap: () => context.go(AppRoutes.home),
                        child: const Text(
                          'Back to Home',
                          style: TextStyle(
                            fontSize:   AppSizes.fontSm,
                            fontWeight: FontWeight.w700,
                            color:      AppColors.orange,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.orange,
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSizes.xxxl),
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

  Future<void> _showDownloadSnack() async {
    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context ctx) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width:   double.infinity,
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    color:        PdfColors.green800,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'HUSTLE VILLAGE',
                        style: pw.TextStyle(
                          fontSize:   22,
                          fontWeight: pw.FontWeight.bold,
                          color:      PdfColors.white,
                        ),
                      ),
                      pw.Text(
                        'Payment Receipt',
                        style: const pw.TextStyle(
                          fontSize: 12,
                          color:    PdfColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 24),
                _pdfRow('Transaction ID', _txnId),
                _pdfRow('Order ID',       _orderId),
                _pdfRow('Service',        _serviceName),
                _pdfRow('Hustler',        _sellerName),
                _pdfRow('Payment Method', _method),
                _pdfRow('Date',           _date),
                pw.Divider(),
                _pdfRow(
                  'Amount Paid',
                  '${AppStrings.currency}${_amount.toStringAsFixed(2)}',
                  bold: true,
                ),
                pw.SizedBox(height: 32),
                pw.Center(
                  child: pw.Text(
                    'Thank you for using Hustle Village!',
                    style: const pw.TextStyle(color: PdfColors.grey),
                  ),
                ),
              ],
            );
          },
        ),
      );

      final dir  = await getApplicationDocumentsDirectory();
      final file = File(
        '${dir.path}/HV_Receipt_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf',
      );
      await file.writeAsBytes(await pdf.save());
      await OpenFile.open(file.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:         Text('Could not generate receipt: $e'),
          backgroundColor: AppColors.error,
        ));
      }
    }
  }

  pw.Widget _pdfRow(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 6),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(color: PdfColors.grey700)),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Receipt Row ───────────────────────────────────────────────────────────────

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold   = false,
    this.isLast = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool   bold;
  final bool   isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(
                  color: AppColors.borderLight,
                  width: .5,
                ),
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: AppSizes.fontSm,
              color:    AppColors.textMuted,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize:   AppSizes.fontSm,
                fontWeight: bold
                    ? FontWeight.w900
                    : FontWeight.w700,
                color: valueColor ?? AppColors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }
}