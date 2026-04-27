import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.service,
    required this.onTap,
    required this.onBookTap,
  });

  final Map<String, dynamic> service;
  final VoidCallback          onTap;
  final VoidCallback          onBookTap;

  @override
  Widget build(BuildContext context) {
    final gradient = service['gradient'] as List<Color>;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color:        AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(color: AppColors.border, width: .5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Gradient Image Area ───────────────────────────────────────
            Container(
              height: 110,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin:  Alignment.topLeft,
                  end:    Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSizes.radiusLg),
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      service['emoji'] as String,
                      style: const TextStyle(fontSize: 40),
                    ),
                  ),
                  Positioned(
                    top:   AppSizes.sm,
                    right: AppSizes.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.sm,
                        vertical:   3,
                      ),
                      decoration: BoxDecoration(
                        color:        AppColors.orange,
                        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                      ),
                      child: Text(
                        service['category'] as String,
                        style: const TextStyle(
                          fontSize:   AppSizes.fontXs,
                          fontWeight: FontWeight.w700,
                          color:      Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Card Body ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(AppSizes.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          service['title'] as String,
                          style: const TextStyle(
                            fontSize:   AppSizes.fontBase,
                            fontWeight: FontWeight.w800,
                            color:      AppColors.green,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm),
                      Text(
                        service['price'] as String,
                        style: const TextStyle(
                          fontSize:   AppSizes.fontBase,
                          fontWeight: FontWeight.w900,
                          color:      AppColors.orange,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSizes.xs),

                  Row(
                    children: [
                      Text(
                        service['seller'] as String,
                        style: const TextStyle(
                          fontSize:   AppSizes.fontSm,
                          fontWeight: FontWeight.w600,
                          color:      AppColors.textBody,
                        ),
                      ),
                      if (service['verified'] == true) ...[
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.verified_rounded,
                          size:  12,
                          color: AppColors.orange,
                        ),
                      ],
                      const Spacer(),
                      const Icon(
                        Icons.star_rounded,
                        size:  12,
                        color: AppColors.orange,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${service['rating']} (${service['reviews']})',
                        style: const TextStyle(
                          fontSize: AppSizes.fontXs,
                          color:    AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSizes.md),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onTap,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSizes.sm,
                            ),
                            minimumSize: Size.zero,
                          ),
                          child: const Text(
                            'View Details',
                            style: TextStyle(fontSize: AppSizes.fontSm),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: onBookTap,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSizes.sm,
                            ),
                            minimumSize: Size.zero,
                          ),
                          child: const Text(
                            'Book Now',
                            style: TextStyle(fontSize: AppSizes.fontSm),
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