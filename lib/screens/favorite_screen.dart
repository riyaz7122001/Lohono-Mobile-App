import 'package:flutter/material.dart';
import '../models/villa.dart';
import '../services/api_service.dart';
import '../services/favorite_service.dart';
import '../theme/app_theme.dart';
import '../widgets/villa_card.dart';
import '../widgets/skeleton_card.dart';
import 'villa_detail_screen.dart';

/// FavoritesScreen — Shows all villas the user has wishlisted.
/// GET /v1/favorites returns full villa details.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Villa> _favorites = [];
  Set<int> _favoriteIds = {};
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final villas = await FavoriteService.getFavoriteVillas();
      if (mounted) {
        setState(() {
          _favorites = villas;
          _favoriteIds = villas.map((v) => v.id).toSet();
          _isLoading = false;
        });
      }
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _toggleFavorite(int villaId) async {
    // Optimistic: remove from list immediately
    setState(() {
      _favorites.removeWhere((v) => v.id == villaId);
      _favoriteIds.remove(villaId);
    });

    try {
      await FavoriteService.toggleFavorite(villaId);
    } catch (_) {
      // Re-fetch on error to restore correct state
      _loadFavorites();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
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
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  size: 16, color: AppTheme.textPrimary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text('My Favorites', style: AppTheme.headlineLarge),
          ),
          if (!_isLoading)
            Text(
              '${_favorites.length} villa${_favorites.length != 1 ? 's' : ''}',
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
        itemBuilder: (_, __) => const SkeletonCard(),
      );
    }

    if (_hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48,
                color: AppTheme.textTertiary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text('Failed to load favorites', style: AppTheme.headlineMedium),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadFavorites,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_favorites.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite_border_rounded, size: 72,
                  color: AppTheme.textTertiary.withValues(alpha: 0.5)),
              const SizedBox(height: 20),
              Text('No favorites yet', style: AppTheme.headlineLarge),
              const SizedBox(height: 8),
              Text(
                'Tap the heart icon on any villa to add it to your favorites.',
                style: AppTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.search, size: 18),
                label: const Text('Browse Villas'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFavorites,
      color: AppTheme.primary,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 30),
        itemCount: _favorites.length,
        itemBuilder: (context, index) {
          final villa = _favorites[index];
          return VillaCard(
            villa: villa,
            hasDates: false,
            isFavorite: _favoriteIds.contains(villa.id),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VillaDetailScreen(villa: villa),
              ),
            ),
            onFavoriteToggle: () => _toggleFavorite(villa.id),
          );
        },
      ),
    );
  }
}