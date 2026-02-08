import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/villa.dart';
import '../models/search_params.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/favorite_service.dart';
import '../theme/app_theme.dart';
import '../widgets/villa_card.dart';
import '../widgets/search_summary_bar.dart';
import '../widgets/skeleton_card.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/sort_sheet.dart';
import '../widgets/edit_search_sheet.dart';
import 'villa_detail_screen.dart';
import 'favorite_screen.dart';

/// ListingScreen - The main screen showing the scrollable villa listing.
/// Consumes API #1: GET /v1/villas/availability
class ListingScreen extends StatefulWidget {
  const ListingScreen({super.key});

  @override
  State<ListingScreen> createState() => _ListingScreenState();
}

class _ListingScreenState extends State<ListingScreen> {
  SearchParams _params = SearchParams();
  List<Villa> _villas = [];
  int _totalResults = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  String _errorMessage = '';
  Set<int> _favoriteIds = {};

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadVillas();
    _loadFavoriteIds();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// Detect when user scrolls near the bottom → load next page
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      _loadMoreVillas();
    }
  }

  /// Whether there are more pages to fetch
  bool get _hasMore => _villas.length < _totalResults;

  /// Fresh load — resets list (used for new search, filter change, pull-to-refresh)
  Future<void> _loadVillas() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _params = _params.copyWith(page: 1);
    });

    try {
      final result = await ApiService.getAvailableVillas(_params);
      final meta = result['meta'] as Map<String, dynamic>;
      final data = result['data'] as List<Villa>;

      setState(() {
        _villas = data;
        _totalResults = meta['total'] as int;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = e.message;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Cannot connect to server. Please check your connection.';
      });
    }
  }

  /// Lazy load — appends next page to existing list
  Future<void> _loadMoreVillas() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() => _isLoadingMore = true);

    try {
      final nextPage = _params.page + 1;
      final nextParams = _params.copyWith(page: nextPage);
      final result = await ApiService.getAvailableVillas(nextParams);
      final meta = result['meta'] as Map<String, dynamic>;
      final data = result['data'] as List<Villa>;

      setState(() {
        _params = nextParams;
        _villas.addAll(data);
        _totalResults = meta['total'] as int;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() => _isLoadingMore = false);
    }
  }

  /// Load the user's favorited villa IDs (for heart icon state)
  Future<void> _loadFavoriteIds() async {
    try {
      final ids = await FavoriteService.getFavoriteIds();
      if (mounted) {
        setState(() => _favoriteIds = ids);
      }
    } catch (_) {
      // Silently fail — hearts just won't be filled
    }
  }

  /// Toggle favorite for a villa via API
  Future<void> _toggleFavorite(int villaId) async {
    // Optimistic UI: toggle immediately
    setState(() {
      if (_favoriteIds.contains(villaId)) {
        _favoriteIds.remove(villaId);
      } else {
        _favoriteIds.add(villaId);
      }
    });

    try {
      final isFav = await FavoriteService.toggleFavorite(villaId);
      // Sync with server response
      if (mounted) {
        setState(() {
          if (isFav) {
            _favoriteIds.add(villaId);
          } else {
            _favoriteIds.remove(villaId);
          }
        });
      }
    } catch (e) {
      // Revert on error
      if (mounted) {
        setState(() {
          if (_favoriteIds.contains(villaId)) {
            _favoriteIds.remove(villaId);
          } else {
            _favoriteIds.add(villaId);
          }
        });
      }
    }
  }

  void _updateSearch(SearchParams newParams) {
    setState(() => _params = newParams);
    _loadVillas();
  }

  void _updateSort(String sort, String order) {
    _updateSearch(_params.copyWith(sort: sort, order: order, page: 1));
  }

  void _showEditSearch() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: EditSearchSheet(
          currentParams: _params,
          onSearch: _updateSearch,
        ),
      ),
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => FilterSheet(
        currentParams: _params,
        onApply: _updateSearch,
      ),
    );
  }

  void _showSort() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SortSheet(
        currentSort: _params.sort,
        currentOrder: _params.order,
        onSelect: _updateSort,
      ),
    );
  }

  void _openVillaDetail(Villa villa) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VillaDetailScreen(
          villa: villa,
          checkIn: _params.checkIn,
          checkOut: _params.checkOut,
        ),
      ),
    );
  }

  Future<void> _logout() async {
    // Call backend logout endpoint (for audit/future token blacklist)
    try {
      final token = await AuthService.getToken();
      if (token != null) {
        final uri = Uri.parse('${ApiService.baseUrl}/v1/auth/logout');
        await http.post(uri, headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        });
      }
    } catch (_) {
      // Best effort — still clear local data even if API fails
    }

    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            SearchSummaryBar(params: _params, onTap: _showEditSearch),
            _buildControls(),
            if (!_isLoading) _buildResultsHeader(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppTheme.surface,
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                size: 16, color: AppTheme.textPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _params.destination.isEmpty ? 'All Locations' : _params.destination,
              style: AppTheme.headlineLarge,
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const FavoritesScreen()),
            ).then((_) => _loadFavoriteIds()), // Refresh hearts on return
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.favorite_rounded,
                      size: 16, color: Colors.redAccent),
                  if (_favoriteIds.isNotEmpty)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        width: 14, height: 14,
                        decoration: const BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${_favoriteIds.length}',
                            style: const TextStyle(
                              color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _logout,
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.logout_rounded,
                  size: 16, color: AppTheme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _showFilters,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _params.hasFilters
                      ? AppTheme.primary.withValues(alpha: 0.08)
                      : AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _params.hasFilters ? AppTheme.primary : AppTheme.divider,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.tune, size: 16,
                        color: _params.hasFilters ? AppTheme.primary : AppTheme.textSecondary),
                    const SizedBox(width: 6),
                    Text('Filters',
                      style: AppTheme.labelMedium.copyWith(
                        color: _params.hasFilters ? AppTheme.primary : AppTheme.textSecondary,
                        fontWeight: _params.hasFilters ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    if (_params.hasFilters) ...[
                      const SizedBox(width: 6),
                      Container(width: 6, height: 6,
                        decoration: const BoxDecoration(color: AppTheme.accent, shape: BoxShape.circle)),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: _showSort,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.swap_vert, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 6),
                    Text('Sort', style: AppTheme.labelMedium),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Luxury villas${_params.destination.isEmpty ? '' : ' in ${_params.destination}'}',
            style: AppTheme.displayMedium,
          ),
          const SizedBox(height: 2),
          Text(
            _villas.length < _totalResults
                ? 'Showing ${_villas.length} of $_totalResults properties'
                : '$_totalResults propert${_totalResults == 1 ? 'y' : 'ies'} found',
            style: AppTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 20),
        itemCount: 3,
        itemBuilder: (context, index) => const SkeletonCard(),
      );
    }
    if (_hasError) return _buildErrorState();
    if (_villas.isEmpty) return _buildEmptyState();

    return RefreshIndicator(
      onRefresh: _loadVillas,
      color: AppTheme.primary,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(top: 8, bottom: 30),
        itemCount: _villas.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          // Last item = loading indicator for next page
          if (index == _villas.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: _isLoadingMore
                    ? const CircularProgressIndicator(
                        color: AppTheme.primary, strokeWidth: 2)
                    : Text('Scroll for more',
                        style: AppTheme.bodySmall),
              ),
            );
          }

          return VillaCard(
            villa: _villas[index],
            hasDates: _params.hasDates,
            isFavorite: _favoriteIds.contains(_villas[index].id),
            onTap: () => _openVillaDetail(_villas[index]),
            onFavoriteToggle: () => _toggleFavorite(_villas[index].id),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.villa_outlined, size: 72,
                color: AppTheme.textTertiary.withValues(alpha: 0.5)),
            const SizedBox(height: 20),
            Text('No villas available', style: AppTheme.headlineLarge),
            const SizedBox(height: 8),
            Text(
              _params.hasDates
                  ? 'No villas available for these dates.\nTry different dates or adjust your filters.'
                  : _params.destination.isEmpty
                      ? 'No villas found.\nTry selecting dates or adjusting filters.'
                      : 'No villas found in ${_params.destination}.\nTry a different location.',
              style: AppTheme.bodyMedium, textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _showEditSearch,
              icon: const Icon(Icons.edit_calendar_outlined, size: 18),
              label: const Text('Edit Search'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 64, color: AppTheme.textTertiary),
            const SizedBox(height: 20),
            Text('Something went wrong', style: AppTheme.headlineLarge),
            const SizedBox(height: 8),
            Text(_errorMessage, style: AppTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadVillas,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}