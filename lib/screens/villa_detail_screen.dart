import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../models/villa.dart';
import '../models/quote.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

/// VillaDetailScreen - Detail view for a single villa.
/// Consumes API #2: GET /v1/villas/{villa_id}/quote
class VillaDetailScreen extends StatefulWidget {
  final Villa villa;
  final DateTime? checkIn;
  final DateTime? checkOut;

  const VillaDetailScreen({
    super.key,
    required this.villa,
    this.checkIn,
    this.checkOut,
  });

  @override
  State<VillaDetailScreen> createState() => _VillaDetailScreenState();
}

class _VillaDetailScreenState extends State<VillaDetailScreen> {
  final _imagePageController = PageController();
  Quote? _quote;
  bool _isLoadingQuote = false;
  bool _quoteError = false;

  @override
  void initState() {
    super.initState();
    if (widget.checkIn != null && widget.checkOut != null) {
      _loadQuote();
    }
  }

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  /// Calls API #2: GET /v1/villas/{villa_id}/quote
  Future<void> _loadQuote() async {
    if (widget.checkIn == null || widget.checkOut == null) return;

    setState(() {
      _isLoadingQuote = true;
      _quoteError = false;
    });

    try {
      final quote = await ApiService.getQuote(
        villaId: widget.villa.id,
        checkIn: widget.checkIn!,
        checkOut: widget.checkOut!,
      );
      setState(() {
        _quote = quote;
        _isLoadingQuote = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingQuote = false;
        _quoteError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final villa = widget.villa;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(villa),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildVillaHeader(villa),
                const _SectionDivider(),
                _buildHighlights(villa),
                const _SectionDivider(),
                _buildAmenities(villa),
                const _SectionDivider(),
                _buildPricingSection(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomCTA(),
    );
  }

  Widget _buildSliverAppBar(Villa villa) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppTheme.surface,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 16,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.share_outlined,
            size: 16,
            color: AppTheme.textPrimary,
          ),
        ),
        Container(
          margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.favorite_border,
            size: 16,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _imagePageController,
              itemCount: villa.images.length,
              itemBuilder: (context, index) {
                return CachedNetworkImage(
                  imageUrl: villa.images[index],
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      Container(color: AppTheme.shimmerBase),
                  errorWidget: (context, url, error) =>
                      Container(color: AppTheme.shimmerBase),
                );
              },
            ),
            if (villa.images.length > 1)
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Center(
                  child: SmoothPageIndicator(
                    controller: _imagePageController,
                    count: villa.images.length,
                    effect: const WormEffect(
                      dotWidth: 7,
                      dotHeight: 7,
                      spacing: 5,
                      activeDotColor: Colors.white,
                      dotColor: Colors.white54,
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '1/${villa.images.length}',
                  style: AppTheme.bodySmall.copyWith(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVillaHeader(Villa villa) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(villa.name, style: AppTheme.displayLarge),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: AppTheme.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(villa.microLocation, style: AppTheme.bodyMedium),
              const Spacer(),
              if (villa.rating > 0) ...[
                const Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: AppTheme.starColor,
                ),
                const SizedBox(width: 3),
                Text(
                  '${Formatters.rating(villa.rating)} (${villa.reviewCount} reviews)',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHighlights(Villa villa) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Key Highlights', style: AppTheme.headlineLarge),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _highlightItem(
                Icons.people_outline,
                '${villa.maxGuests}',
                'Guests',
              ),
              _highlightItem(
                Icons.bed_outlined,
                '${villa.bedrooms}',
                'Bedrooms',
              ),
              _highlightItem(
                Icons.bathtub_outlined,
                '${villa.bathrooms}',
                'Bathrooms',
              ),
              if (villa.pools > 0)
                _highlightItem(Icons.pool_outlined, '${villa.pools}', 'Pool'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _highlightItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, size: 24, color: AppTheme.primary),
        ),
        const SizedBox(height: 8),
        Text(value, style: AppTheme.headlineMedium),
        Text(label, style: AppTheme.bodySmall),
      ],
    );
  }

  Widget _buildAmenities(Villa villa) {
    if (villa.tags.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Amenities', style: AppTheme.headlineLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: villa.tags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.tagBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_tagIcon(tag), size: 14, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    Text(
                      tag,
                      style: AppTheme.labelMedium.copyWith(
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  IconData _tagIcon(String tag) {
    switch (tag) {
      case 'Pet-friendly':
        return Icons.pets;
      case 'Event-friendly':
        return Icons.celebration;
      case 'Senior-friendly':
        return Icons.accessible;
      case 'Kid-friendly':
        return Icons.child_care;
      case 'Couple-friendly':
        return Icons.favorite;
      case 'Pool Villa':
        return Icons.pool;
      case 'Beachfront':
        return Icons.beach_access;
      case 'Mountain View':
        return Icons.landscape;
      default:
        return Icons.check_circle_outline;
    }
  }

  Widget _buildPricingSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pricing Breakdown', style: AppTheme.headlineLarge),
          const SizedBox(height: 16),

          if (widget.checkIn == null || widget.checkOut == null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.accent.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 32,
                    color: AppTheme.accent,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Select dates to see pricing',
                    style: AppTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose your check-in and check-out dates to view the detailed nightly breakdown and total cost.',
                    style: AppTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else if (_isLoadingQuote)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  color: AppTheme.primary,
                  strokeWidth: 2,
                ),
              ),
            )
          else if (_quoteError)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppTheme.error,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Failed to load pricing.',
                      style: AppTheme.bodyMedium,
                    ),
                  ),
                  TextButton(onPressed: _loadQuote, child: const Text('Retry')),
                ],
              ),
            )
          else if (_quote != null)
            _buildQuoteBreakdown(_quote!),
        ],
      ),
    );
  }

  Widget _buildQuoteBreakdown(Quote quote) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppTheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                '${Formatters.dateFull(quote.checkIn)} → ${Formatters.dateFull(quote.checkOut)}',
                style: AppTheme.labelLarge,
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${quote.nights} night${quote.nights > 1 ? 's' : ''}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (!quote.isAvailable) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 18,
                    color: AppTheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Some nights are unavailable. See breakdown below.',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          Text('Nightly Breakdown', style: AppTheme.labelLarge),
          const SizedBox(height: 8),
          ...quote.nightlyBreakdown.map((night) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(
                    night.isAvailable
                        ? Icons.check_circle_outline
                        : Icons.cancel_outlined,
                    size: 16,
                    color: night.isAvailable
                        ? AppTheme.success
                        : AppTheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      Formatters.dateFull(night.date),
                      style: AppTheme.bodyMedium.copyWith(
                        color: night.isAvailable
                            ? AppTheme.textPrimary
                            : AppTheme.error,
                      ),
                    ),
                  ),
                  Text(
                    night.isAvailable
                        ? Formatters.currency(night.rate)
                        : 'Unavailable',
                    style: night.isAvailable
                        ? AppTheme.labelLarge
                        : AppTheme.bodyMedium.copyWith(color: AppTheme.error),
                  ),
                ],
              ),
            );
          }),

          if (quote.isAvailable) ...[
            const SizedBox(height: 16),
            const Divider(color: AppTheme.divider),
            const SizedBox(height: 12),
            _priceRow('Subtotal', Formatters.currency(quote.subtotal)),
            const SizedBox(height: 6),
            _priceRow(
              'GST (${(quote.gstRate * 100).toInt()}%)',
              Formatters.currency(quote.gst),
            ),
            const SizedBox(height: 12),
            const Divider(color: AppTheme.divider),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: AppTheme.headlineLarge),
                Text(
                  Formatters.currency(quote.total),
                  style: AppTheme.priceText.copyWith(
                    color: AppTheme.primary,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTheme.bodyMedium),
        Text(value, style: AppTheme.labelLarge),
      ],
    );
  }

  Widget _buildBottomCTA() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_quote != null && _quote!.isAvailable) ...[
                    Text(
                      Formatters.currency(_quote!.total),
                      style: AppTheme.priceText.copyWith(
                        color: AppTheme.primary,
                      ),
                    ),
                    Text(
                      'Total for ${_quote!.nights} nights (incl. GST)',
                      style: AppTheme.bodySmall,
                    ),
                  ] else ...[
                    Text(
                      widget.villa.avgPricePerNight != null
                          ? '${Formatters.currency(widget.villa.avgPricePerNight!)} / night'
                          : 'Select dates for pricing',
                      style: AppTheme.priceText,
                    ),
                    Text('excl. taxes', style: AppTheme.bodySmall),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      _quote != null && _quote!.isAvailable
                          ? 'Proceeding to book ${widget.villa.name}...'
                          : 'Please select available dates first.',
                    ),
                    backgroundColor: AppTheme.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 16,
                ),
              ),
              child: Text(
                _quote != null && _quote!.isAvailable
                    ? 'Book Now'
                    : 'Get Quote',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 8, color: AppTheme.background);
  }
}
