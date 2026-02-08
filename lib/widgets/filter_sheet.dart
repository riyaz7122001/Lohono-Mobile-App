import 'package:flutter/material.dart';
import '../models/search_params.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

/// FilterSheet - Bottom sheet for filtering villas.
/// Matches Section 2.1: price range, guests, bedrooms, tags; Clear / Apply.
class FilterSheet extends StatefulWidget {
  final SearchParams currentParams;
  final Function(SearchParams) onApply;

  const FilterSheet({
    super.key,
    required this.currentParams,
    required this.onApply,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late RangeValues _priceRange;
  late int? _minBedrooms;
  late int? _guests;
  late List<String> _selectedTags;

  @override
  void initState() {
    super.initState();
    _priceRange = RangeValues(
      widget.currentParams.minPrice ?? 30000,
      widget.currentParams.maxPrice ?? 50000,
    );
    _minBedrooms = widget.currentParams.minBedrooms;
    _guests = widget.currentParams.guests;
    _selectedTags = List<String>.from(widget.currentParams.selectedTags);
  }

  void _clearAll() {
    setState(() {
      _priceRange = const RangeValues(30000, 50000);
      _minBedrooms = null;
      _guests = null;
      _selectedTags = [];
    });
  }

  void _apply() {
    final isDefaultPrice =
        _priceRange.start == 30000 && _priceRange.end == 50000;

    widget.onApply(widget.currentParams.copyWith(
      minPrice: isDefaultPrice ? null : _priceRange.start,
      maxPrice: isDefaultPrice ? null : _priceRange.end,
      minBedrooms: _minBedrooms,
      guests: _guests,
      selectedTags: _selectedTags,
      page: 1,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Header ───────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Filters', style: AppTheme.displayMedium),
              TextButton(
                onPressed: _clearAll,
                child: Text(
                  'Clear all',
                  style: AppTheme.bodyMedium.copyWith(color: AppTheme.accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ─── Price Range ────────────────────────────
                  Text('Price per night', style: AppTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${Formatters.currency(_priceRange.start)} - ${Formatters.currency(_priceRange.end)}',
                    style: AppTheme.bodyMedium,
                  ),
                  RangeSlider(
                    values: _priceRange,
                    min: 30000,
                    max: 50000,
                    divisions: 20,
                    activeColor: AppTheme.primary,
                    inactiveColor: AppTheme.divider,
                    labels: RangeLabels(
                      Formatters.currency(_priceRange.start),
                      Formatters.currency(_priceRange.end),
                    ),
                    onChanged: (values) {
                      setState(() => _priceRange = values);
                    },
                  ),
                  const SizedBox(height: 20),

                  // ─── Guests ─────────────────────────────────
                  Text('Guests', style: AppTheme.headlineMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [null, 2, 4, 6, 8, 10].map((count) {
                      final isSelected = _guests == count;
                      final label = count == null ? 'Any' : '$count+';
                      return ChoiceChip(
                        label: Text(label),
                        selected: isSelected,
                        selectedColor: AppTheme.primary,
                        labelStyle: TextStyle(
                          color:
                              isSelected ? Colors.white : AppTheme.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                        onSelected: (_) {
                          setState(() => _guests = count);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // ─── Bedrooms ───────────────────────────────
                  Text('Bedrooms', style: AppTheme.headlineMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [null, 1, 2, 3, 4, 5].map((count) {
                      final isSelected = _minBedrooms == count;
                      final label = count == null ? 'Any' : '$count+';
                      return ChoiceChip(
                        label: Text(label),
                        selected: isSelected,
                        selectedColor: AppTheme.primary,
                        labelStyle: TextStyle(
                          color:
                              isSelected ? Colors.white : AppTheme.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                        onSelected: (_) {
                          setState(() => _minBedrooms = count);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // ─── Tags ───────────────────────────────────
                  Text('Amenities & Tags', style: AppTheme.headlineMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.allTags.map((tag) {
                      final isSelected = _selectedTags.contains(tag);
                      return FilterChip(
                        label: Text(tag),
                        selected: isSelected,
                        selectedColor: AppTheme.accent.withValues(alpha: 0.2),
                        checkmarkColor: AppTheme.primary,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedTags.add(tag);
                            } else {
                              _selectedTags.remove(tag);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // ─── Apply Button ─────────────────────────────
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _apply,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Apply Filters'),
            ),
          ),
        ],
      ),
    );
  }
}
