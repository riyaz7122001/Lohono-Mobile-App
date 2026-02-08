import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../models/villa.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

/// VillaCard - The main card component shown in the listing feed.
/// Matches the spec in Section 2.3 of the assignment:
///   Image (4:3) → Title + location → Rating → Meta row → Tags → Pricing
class VillaCard extends StatefulWidget {
  final Villa villa;
  final bool hasDates; // whether dates are selected (affects pricing display)
  final bool isFavorite; // heart state from parent
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteToggle; // called when heart tapped

  const VillaCard({
    super.key,
    required this.villa,
    this.hasDates = false,
    this.isFavorite = false,
    this.onTap,
    this.onFavoriteToggle,
  });

  @override
  State<VillaCard> createState() => _VillaCardState();
}

class _VillaCardState extends State<VillaCard> {
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final villa = widget.villa;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.cardShadow,
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Image Gallery with 4:3 ratio ─────────────────
            _buildImageGallery(villa),

            // ─── Card Content ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Rating Row
                  _buildTitleRow(villa),
                  const SizedBox(height: 4),

                  // Micro-location
                  Text(
                    villa.microLocation,
                    style: AppTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),

                  // Meta row: guests, beds, pool, baths
                  _buildMetaRow(villa),
                  const SizedBox(height: 12),

                  // Tags
                  if (villa.tags.isNotEmpty) ...[
                    _buildTags(villa),
                    const SizedBox(height: 14),
                  ],

                  // Divider
                  const Divider(color: AppTheme.divider, height: 1),
                  const SizedBox(height: 14),

                  // Pricing
                  _buildPricing(villa),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Image Gallery ──────────────────────────────────────────
  Widget _buildImageGallery(Villa villa) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          children: [
            // Swipeable gallery
            PageView.builder(
              controller: _pageController,
              itemCount: villa.images.length,
              itemBuilder: (context, index) {
                return CachedNetworkImage(
                  imageUrl: villa.images[index],
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: AppTheme.shimmerBase,
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.accent,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppTheme.shimmerBase,
                    child: const Icon(Icons.villa, size: 48, color: AppTheme.textTertiary),
                  ),
                );
              },
            ),

            // Gradient overlay at bottom for readability
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 40,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black26],
                  ),
                ),
              ),
            ),

            // Page indicator dots
            if (villa.images.length > 1)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Center(
                  child: SmoothPageIndicator(
                    controller: _pageController,
                    count: villa.images.length,
                    effect: const WormEffect(
                      dotWidth: 6,
                      dotHeight: 6,
                      spacing: 4,
                      activeDotColor: Colors.white,
                      dotColor: Colors.white54,
                    ),
                  ),
                ),
              ),

            // Wishlist heart icon (top right)
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: widget.onFavoriteToggle,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Icon(
                    widget.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: widget.isFavorite ? Colors.redAccent : AppTheme.textSecondary,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Title + Rating ─────────────────────────────────────────
  Widget _buildTitleRow(Villa villa) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            villa.name,
            style: AppTheme.headlineLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (villa.rating > 0) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded,
                    size: 14, color: AppTheme.starColor),
                const SizedBox(width: 3),
                Text(
                  Formatters.rating(villa.rating),
                  style: AppTheme.labelMedium.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (villa.reviewCount > 0) ...[
                  Text(
                    ' (${villa.reviewCount})',
                    style: AppTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ─── Meta Row (Guests / Beds / Pool / Baths) ───────────────
  Widget _buildMetaRow(Villa villa) {
    return Row(
      children: [
        _metaItem(Icons.people_outline, '${villa.maxGuests}'),
        _metaDivider(),
        _metaItem(Icons.bed_outlined, '${villa.bedrooms}'),
        if (villa.pools > 0) ...[
          _metaDivider(),
          _metaItem(Icons.pool_outlined, '${villa.pools}'),
        ],
        _metaDivider(),
        _metaItem(Icons.bathtub_outlined, '${villa.bathrooms}'),
      ],
    );
  }

  Widget _metaItem(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(value, style: AppTheme.bodyMedium),
      ],
    );
  }

  Widget _metaDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Container(
        width: 1,
        height: 14,
        color: AppTheme.divider,
      ),
    );
  }

  // ─── Tags ───────────────────────────────────────────────────
  Widget _buildTags(Villa villa) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: villa.tags.map((tag) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppTheme.tagBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            tag,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─── Pricing ────────────────────────────────────────────────
  Widget _buildPricing(Villa villa) {
    if (widget.hasDates && villa.avgPricePerNight != null) {
      // Dates selected: show avg/night + total with GST
      final total = villa.subtotal! * 1.18; // subtotal + 18% GST
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      Formatters.currency(villa.avgPricePerNight!),
                      style: AppTheme.priceText,
                    ),
                    Text(
                      ' / night',
                      style: AppTheme.bodyMedium,
                    ),
                    Text(
                      '  (excl taxes)',
                      style: AppTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Total: ${Formatters.currency(total)} for ${villa.nights} night${villa.nights! > 1 ? 's' : ''} incl. GST',
                  style: AppTheme.priceTotalText,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: AppTheme.textTertiary,
          ),
        ],
      );
    } else {
      // No dates: show prompt to add dates for pricing
      // PDF Sec 2.5: "No dates selected → hide total, show 'from INR X/night' if you choose"
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Icon(Icons.calendar_today_outlined,
                    size: 14, color: AppTheme.accent),
                const SizedBox(width: 6),
                Text(
                  'Add dates for pricing',
                  style: AppTheme.bodyMedium.copyWith(color: AppTheme.accent),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: AppTheme.textTertiary,
          ),
        ],
      );
    }
  }
}