import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../navigation/app_router.dart';
import '../../../services/firestore_service.dart';
import '../../../models/order_model.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.serviceData});
  final Map<String, dynamic> serviceData;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {

  int    _selectedMethod  = 0;
  bool   _isLoading       = false;
  final  _momoController  = TextEditingController();

  final List<Map<String, dynamic>> _methods = [
    {
      'name':  AppStrings.mtnMomo,
      'desc':  AppStrings.mtnMomoDesc,
      'emoji': '📱',
      'color': AppColors.warningBg,
    },
    {
      'name':  AppStrings.telecelCash,
      'desc':  AppStrings.telecelCashDesc,
      'emoji': '📲',
      'color': AppColors.successBg,
    },
    {
      'name':  AppStrings.cardPayment,
      'desc':  AppStrings.cardDesc,
      'emoji': '💳',
      'color': AppColors.infoBg,
    },
  ];

  String get _serviceName =>
      widget.serviceData['title'] as String? ?? 'Graphic Design';
  String get _sellerName =>
      widget.serviceData['seller'] as String? ?? 'Nana Kojo';
  String get _serviceEmoji =>
      widget.serviceData['emoji'] as String? ?? '🎨';
  int get _rawPrice =>
      widget.serviceData['rawPrice'] as int? ?? 50;
  double get _serviceFee => _rawPrice * 0.10;
  double get _total      => _rawPrice + _serviceFee;

  @override
  void dispose() {
    _momoController.dispose();
    super.dispose();
  }

  Future<void> _handlePayment() async {
    if (_selectedMethod != 2 && _momoController.text.trim().isEmpty) {
      _showError('Please enter your mobile money number.');
      return;
    }
    setState(() => _isLoading = true);

    try {
      final uid      = FirebaseAuth.instance.currentUser?.uid ?? '';
      final userName =
          FirebaseAuth.instance.currentUser?.displayName ?? 'Buyer';

      // Simulate payment processing
      await Future.delayed(const Duration(seconds: 2));

      final txnId = 'TXN-${DateTime.now().millisecondsSinceEpoch % 100000}';

      final order = OrderModel(
        id:            '',
        serviceId:     widget.serviceData['id']       as String? ?? '',
        serviceName:   widget.serviceData['title']    as String? ?? _serviceName,
        sellerId:      widget.serviceData['sellerId'] as String? ?? '',
        sellerName:    widget.serviceData['seller']   as String? ?? _sellerName,
        buyerId:       uid,
        buyerName:     userName,
        amount:        _rawPrice,
        serviceFee:    _serviceFee.toInt(),
        total:         _total.toInt(),
        package:       'Standard',
        delivery:      widget.serviceData['deliveryStandard'] as String? ??
                       '5-10 days',
        status:        'pending',
        paymentMethod: _methods[_selectedMethod]['name'] as String,
        txnId:         txnId,
      );

      // Use the real Firestore document ID as orderId
      final realOrderId = await FirestoreService().createOrder(order);

      if (!mounted) return;
      setState(() => _isLoading = false);

      context.go(
        AppRoutes.paymentSuccess,
        extra: {
          'serviceName': _serviceName,
          'sellerName':  _sellerName,
          'amount':      _total,
          'method':      _methods[_selectedMethod]['name'],
          'orderId':     realOrderId,
          'txnId':       txnId,
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('Payment failed. Please try again.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.error,
        behavior:        SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppSizes.radiusMd),
          ),
        ),
        margin: const EdgeInsets.all(AppSizes.lg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            // ── Top Bar ───────────────────────────────────────────────────
            Container(
              color:   AppColors.green,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.screenPadding,
                vertical:   AppSizes.md,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white70,
                      size:  AppSizes.iconMd,
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  const Expanded(
                    child: Text(
                      AppStrings.checkout,
                      style: TextStyle(
                        fontSize:   AppSizes.fontLg,
                        fontWeight: FontWeight.w900,
                        color:      Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.md,
                      vertical:   AppSizes.xs,
                    ),
                    decoration: BoxDecoration(
                      color:        Colors.white24,
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    ),
                    child: const Text(
                      AppStrings.secure,
                      style: TextStyle(
                        fontSize:   AppSizes.fontXs,
                        fontWeight: FontWeight.w700,
                        color:      Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Scrollable Body ───────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Order Summary ─────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(AppSizes.lg),
                      decoration: BoxDecoration(
                        color:        AppColors.backgroundCard,
                        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                        border: Border.all(
                          color: AppColors.border,
                          width: .5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // Service image
                          Container(
                            height: 70,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.orange,
                                  AppColors.orangeMid,
                                ],
                                begin: Alignment.topLeft,
                                end:   Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusMd,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _serviceEmoji,
                                style: const TextStyle(fontSize: 30),
                              ),
                            ),
                          ),

                          const SizedBox(height: AppSizes.md),

                          Text(
                            _serviceName,
                            style: const TextStyle(
                              fontSize:   AppSizes.fontLg,
                              fontWeight: FontWeight.w900,
                              color:      AppColors.green,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'by $_sellerName',
                            style: const TextStyle(
                              fontSize: AppSizes.fontSm,
                              color:    AppColors.textMuted,
                            ),
                          ),

                          const SizedBox(height: AppSizes.md),
                          const Divider(
                            color:     AppColors.borderLight,
                            thickness: .5,
                          ),
                          const SizedBox(height: AppSizes.md),

                          // Fee breakdown
                          const _FeeRow(
                            label: 'Package',
                            value: 'Standard',
                          ),
                          const SizedBox(height: AppSizes.xs),
                          const _FeeRow(
                            label: 'Delivery',
                            value: '5 – 10 days',
                          ),
                          const SizedBox(height: AppSizes.xs),
                          _FeeRow(
                            label: 'Service Fee',
                            value: '${AppStrings.currency}'
                                '${_serviceFee.toStringAsFixed(2)}',
                          ),

                          const SizedBox(height: AppSizes.md),
                          const Divider(
                            color:     AppColors.borderLight,
                            thickness: .5,
                          ),
                          const SizedBox(height: AppSizes.md),

                          // Total
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total',
                                style: TextStyle(
                                  fontSize:   AppSizes.fontBase,
                                  fontWeight: FontWeight.w900,
                                  color:      AppColors.textBody,
                                ),
                              ),
                              Text(
                                '${AppStrings.currency}'
                                '${_total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize:   AppSizes.fontXl,
                                  fontWeight: FontWeight.w900,
                                  color:      AppColors.orange,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSizes.lg),

                    // ── Payment Methods ───────────────────────────────────
                    const Text(
                      AppStrings.paymentMethod,
                      style: TextStyle(
                        fontSize:   AppSizes.fontLg,
                        fontWeight: FontWeight.w900,
                        color:      AppColors.green,
                      ),
                    ),

                    const SizedBox(height: AppSizes.md),

                    ..._methods.asMap().entries.map((entry) {
                      final i      = entry.key;
                      final method = entry.value;
                      final selected = _selectedMethod == i;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.sm),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedMethod = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(AppSizes.md),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.orangeLight
                                  : AppColors.backgroundCard,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusMd,
                              ),
                              border: Border.all(
                                color: selected
                                    ? AppColors.orange
                                    : AppColors.border,
                                width: selected ? 2 : 1.5,
                              ),
                            ),
                            child: Row(
                              children: [

                                // Icon
                                Container(
                                  width:  34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color:        method['color'] as Color,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusSm,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      method['emoji'] as String,
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: AppSizes.md),

                                // Name and description
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        method['name'] as String,
                                        style: const TextStyle(
                                          fontSize:   AppSizes.fontBase,
                                          fontWeight: FontWeight.w700,
                                          color:      AppColors.green,
                                        ),
                                      ),
                                      Text(
                                        method['desc'] as String,
                                        style: const TextStyle(
                                          fontSize: AppSizes.fontXs,
                                          color:    AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Radio
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width:  18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.orange
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.orange
                                          : AppColors.border,
                                      width: 2,
                                    ),
                                  ),
                                  child: selected
                                      ? const Center(
                                          child: CircleAvatar(
                                            radius:          4,
                                            backgroundColor: Colors.white,
                                          ),
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    // ── MoMo Number Input ─────────────────────────────────
                    if (_selectedMethod != 2) ...[
                      const SizedBox(height: AppSizes.sm),
                      const Text(
                        AppStrings.momoNumber,
                        style: TextStyle(
                          fontSize:   AppSizes.fontSm,
                          fontWeight: FontWeight.w700,
                          color:      AppColors.green,
                        ),
                      ),
                      const SizedBox(height: AppSizes.xs),
                      TextField(
                        controller:   _momoController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(
                          fontSize: AppSizes.fontBase,
                          color:    AppColors.textBody,
                        ),
                        decoration: const InputDecoration(
                          hintText:   AppStrings.phoneHint,
                          prefixIcon: Icon(
                            Icons.phone_outlined,
                            color: AppColors.textMuted,
                            size:  AppSizes.iconMd,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: AppSizes.xl),

                    // ── Pay Button ────────────────────────────────────────
                    _isLoading
                        ? const _LoadingButton(
                            label: 'Processing Payment…',
                          )
                        : ElevatedButton(
                            onPressed: _handlePayment,
                            child: Text(
                              'Pay ${AppStrings.currency}'
                              '${_total.toStringAsFixed(2)} Securely',
                            ),
                          ),

                    const SizedBox(height: AppSizes.md),

                    // Escrow note
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size:  AppSizes.iconSm,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(width: AppSizes.xs),
                        Flexible(
                          child: Text(
                            AppStrings.escrowNote,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: AppSizes.fontXs,
                              color:    AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSizes.xxxl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Fee Row ───────────────────────────────────────────────────────────────────

class _FeeRow extends StatelessWidget {
  const _FeeRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: AppSizes.fontSm,
            color:    AppColors.textMuted,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize:   AppSizes.fontSm,
            fontWeight: FontWeight.w700,
            color:      AppColors.green,
          ),
        ),
      ],
    );
  }
}

// ── Loading Button ────────────────────────────────────────────────────────────

class _LoadingButton extends StatelessWidget {
  const _LoadingButton({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width:  double.infinity,
      height: AppSizes.buttonHeight,
      decoration: BoxDecoration(
        color:        AppColors.orange.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width:  18,
            height: 18,
            child:  CircularProgressIndicator(
              strokeWidth: 2.5,
              color:       Colors.white,
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Text(
            label,
            style: const TextStyle(
              fontSize:   AppSizes.fontBase,
              fontWeight: FontWeight.w700,
              color:      Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}