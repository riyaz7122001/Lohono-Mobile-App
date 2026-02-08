import 'package:flutter/material.dart';
import '../models/search_params.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

/// EditSearchSheet - Bottom sheet for editing search parameters.
/// Matches Section 2.1: destination, check-in/out date picker, guests selector.
class EditSearchSheet extends StatefulWidget {
  final SearchParams currentParams;
  final Function(SearchParams) onSearch;

  const EditSearchSheet({
    super.key,
    required this.currentParams,
    required this.onSearch,
  });

  @override
  State<EditSearchSheet> createState() => _EditSearchSheetState();
}

class _EditSearchSheetState extends State<EditSearchSheet> {
  late String _destination;
  DateTime? _checkIn;
  DateTime? _checkOut;
  int _guests = 2;

  @override
  void initState() {
    super.initState();
    _destination = widget.currentParams.destination;
    _checkIn = widget.currentParams.checkIn;
    _checkOut = widget.currentParams.checkOut;
    _guests = widget.currentParams.guests ?? 2;
  }

  Future<void> _selectDates() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.utc(2050),
      initialDateRange: _checkIn != null && _checkOut != null
          ? DateTimeRange(start: _checkIn!, end: _checkOut!)
          : null,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              secondary: AppTheme.accent,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _checkIn = picked.start;
        _checkOut = picked.end;
      });
    }
  }

  void _search() {
    widget.onSearch(
      widget.currentParams.copyWith(
        destination: _destination,
        checkIn: _checkIn,
        checkOut: _checkOut,
        guests: _guests,
        page: 1,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header ─────────────────────────────────
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text('Edit Search', style: AppTheme.displayMedium),
            const SizedBox(height: 24),

            // ─── Destination ────────────────────────────
            Text('Destination', style: AppTheme.headlineMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppConstants.locations.map((loc) {
                final isSelected = _destination == loc;
                return GestureDetector(
                  onTap: () => setState(() {
                    // Toggle: tap same location deselects it (show all)
                    _destination = isSelected ? '' : loc;
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primary : AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.divider,
                      ),
                    ),
                    child: Text(
                      loc,
                      style: AppTheme.labelLarge.copyWith(
                        color: isSelected ? Colors.white : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ─── Dates ──────────────────────────────────
            Text('Dates', style: AppTheme.headlineMedium),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _selectDates,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _checkIn != null && _checkOut != null
                            ? '${Formatters.dateFull(_checkIn!)} → ${Formatters.dateFull(_checkOut!)}'
                            : 'Select check-in & check-out',
                        style: _checkIn != null
                            ? AppTheme.bodyLarge
                            : AppTheme.bodyMedium.copyWith(
                                color: AppTheme.accent,
                              ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ─── Guests ─────────────────────────────────
            Text('Guests', style: AppTheme.headlineMedium),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$_guests Guest${_guests > 1 ? 's' : ''}',
                    style: AppTheme.bodyLarge,
                  ),
                  Row(
                    children: [
                      _counterButton(
                        icon: Icons.remove,
                        onTap: _guests > 1
                            ? () => setState(() => _guests--)
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text('$_guests', style: AppTheme.headlineLarge),
                      ),
                      _counterButton(
                        icon: Icons.add,
                        onTap: _guests < 20
                            ? () => setState(() => _guests++)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // ─── Search Button ──────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _search,
                icon: const Icon(Icons.search, size: 20),
                label: const Text('Search Villas'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _counterButton({required IconData icon, VoidCallback? onTap}) {
    final isDisabled = onTap == null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDisabled
              ? AppTheme.divider.withValues(alpha: 0.5)
              : AppTheme.primary.withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(
            color: isDisabled ? AppTheme.divider : AppTheme.primary,
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isDisabled ? AppTheme.textTertiary : AppTheme.primary,
        ),
      ),
    );
  }
}
