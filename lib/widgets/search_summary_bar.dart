import 'package:flutter/material.dart';
import '../models/search_params.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

/// SearchSummaryBar - Sticky search bar at the top of listing screen.
/// Shows: "Goa · 10 Jan - 13 Jan · 4 Guests" or "Goa · Add Date · Add Guests"
/// Tapping opens the edit search bottom sheet.
class SearchSummaryBar extends StatelessWidget {
  final SearchParams params;
  final VoidCallback onTap;

  const SearchSummaryBar({
    super.key,
    required this.params,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.divider),
          boxShadow: [
            BoxShadow(
              color: AppTheme.cardShadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 20, color: AppTheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: params.destination.isEmpty
                          ? 'All Locations'
                          : params.destination,
                      style: AppTheme.labelLarge,
                    ),
                    TextSpan(
                      text: '  ·  ',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textTertiary,
                      ),
                    ),
                    TextSpan(
                      text: params.hasDates
                          ? Formatters.stayDates(
                              params.checkIn!,
                              params.checkOut!,
                            )
                          : 'Add Date',
                      style: params.hasDates
                          ? AppTheme.bodyMedium.copyWith(
                              color: AppTheme.textPrimary,
                            )
                          : AppTheme.bodyMedium.copyWith(
                              color: AppTheme.accent,
                            ),
                    ),
                    TextSpan(
                      text: '  ·  ',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textTertiary,
                      ),
                    ),
                    TextSpan(
                      text: params.guests != null
                          ? '${params.guests} Guest${params.guests! > 1 ? 's' : ''}'
                          : 'Add Guests',
                      style: params.guests != null
                          ? AppTheme.bodyMedium.copyWith(
                              color: AppTheme.textPrimary,
                            )
                          : AppTheme.bodyMedium.copyWith(
                              color: AppTheme.accent,
                            ),
                    ),
                  ],
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.tune, size: 16, color: AppTheme.primary),
            ),
          ],
        ),
      ),
    );
  }
}
