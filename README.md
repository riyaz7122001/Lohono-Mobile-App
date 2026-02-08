# 🏡 Lohono Stays — Flutter Mobile App

Villa Availability & Pricing mobile application built with Flutter. Connects to the Lohono Villa API backend for authentication, villa browsing, date-based availability, pricing quotes, and favorites/wishlist management.

## Screenshots Flow

```
AuthGate → LoginScreen → ListingScreen → VillaDetailScreen
                              ↓
                        FavoritesScreen
```

## Architecture

```
lib/
├── main.dart                        # Entry point, AuthGate, route definitions
├── screens/
│   ├── login_screen.dart            # Login & Register (toggle mode)
│   ├── listing_screen.dart          # Main villa listing with search, filter, sort, favorites
│   ├── villa_detail_screen.dart     # Villa detail with gallery, highlights, quote breakdown
│   └── favorites_screen.dart        # User's wishlisted villas
├── services/
│   ├── api_service.dart             # API client — availability (API #1) & quote (API #2)
│   ├── auth_service.dart            # JWT token storage, login, register, logout
│   └── favorite_service.dart        # Favorites API — toggle, list IDs, list villas
├── models/
│   ├── villa.dart                   # Villa model (maps to API response)
│   ├── quote.dart                   # Quote model (nightly breakdown, GST)
│   └── search_params.dart           # Search/filter/sort state management
├── widgets/
│   ├── villa_card.dart              # Villa card with image carousel, rating, tags, heart icon
│   ├── search_summary_bar.dart      # Sticky bar showing current search params
│   ├── edit_search_sheet.dart       # Bottom sheet for destination, dates, guests
│   ├── filter_sheet.dart            # Bottom sheet for price, bedrooms, tags filters
│   ├── sort_sheet.dart              # Bottom sheet for sort options
│   └── skeleton_card.dart           # Shimmer loading placeholder
├── theme/
│   └── app_theme.dart               # Brand colors, typography (Playfair Display + DM Sans)
└── utils/
    └── constants.dart               # Locations, tags, sort options, formatters
```

## Prerequisites

- **Flutter** >= 3.8
- **Dart** >= 3.8
- **Lohono Backend** running at `http://localhost:3000`

## Setup

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Configure API URL

Edit `lib/services/api_service.dart` line 21:

```dart
static const String baseUrl = 'http://localhost:3000';
```

For Android emulator connecting to host machine:
```dart
static const String baseUrl = 'http://10.0.2.2:3000';
```

For physical device, use your machine's local IP:
```dart
static const String baseUrl = 'http://192.168.x.x:3000';
```

### 3. Run the app

```bash
flutter run -d chrome
```

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `http` | ^1.2.2 | HTTP client for API calls |
| `shared_preferences` | ^2.3.4 | JWT token local storage |
| `google_fonts` | ^6.2.1 | Playfair Display & DM Sans typography |
| `cached_network_image` | ^3.4.1 | Image caching with placeholders |
| `smooth_page_indicator` | ^1.2.0 | Dot indicators for image carousels |
| `shimmer` | ^3.0.0 | Skeleton loading animations |
| `intl` | ^0.20.2 | Date & currency formatting |

---

## Screens

### 1. AuthGate (`main.dart`)

Entry point that checks for stored JWT token:
- Token exists → navigates to `ListingScreen`
- No token → navigates to `LoginScreen`
- Shows branded splash with Lohono logo during check

### 2. LoginScreen

Toggle between **Login** and **Register** modes:
- **Login:** Email + Password → `POST /v1/auth/login`
- **Register:** Name + Email + Password → `POST /v1/auth/register`
- Stores JWT token via `AuthService` on success
- Error messages displayed inline
- Password visibility toggle

### 3. ListingScreen (Main)

The primary screen with multiple features:

**App Bar:**
- Location title (or "All Locations")
- Favorites button (❤️ with badge count) → navigates to `FavoritesScreen`
- Logout button → calls `POST /v1/auth/logout` → clears token → returns to login

**Search Summary Bar:**
- Sticky bar showing current destination, dates, guests
- Tap to open `EditSearchSheet`

**Controls Row:**
- Filter button → opens `FilterSheet`
- Sort button → opens `SortSheet`

**Villa List:**
- Lazy-loaded `ListView` with pagination (infinite scroll)
- Each villa rendered as `VillaCard`
- Pull-to-refresh support
- Skeleton loading placeholders
- Empty state with illustration

**Dual-Mode Display:**
- **Browse mode** (no dates): Shows all villas with "Add dates for pricing" prompt
- **Dates mode**: Shows only available villas with computed pricing

### 4. VillaDetailScreen

Full villa detail with:
- **Image gallery** — swipeable `PageView` with dot indicator and image count badge
- **Header** — villa name, location, rating with review count
- **Key Highlights** — guests, bedrooms, bathrooms, pools with icons
- **Amenities** — tag chips with contextual icons (pet, pool, beach, etc.)
- **Pricing Breakdown** — calls `GET /v1/villas/:id/quote`:
  - No dates: "Select dates to see pricing" prompt
  - Loading: Circular progress indicator
  - Error: Retry button
  - Success: Nightly breakdown table, subtotal, GST, total
- **Bottom CTA** — price summary + "Book Now" / "Get Quote" button

### 5. FavoritesScreen

User's wishlisted villas:
- Loads via `GET /v1/favorites` (full villa details)
- Same `VillaCard` widget as listing
- Unfavorite (tap heart) → villa removed from list immediately (optimistic UI)
- Empty state: "No favorites yet" with heart icon and "Browse Villas" button
- Pull-to-refresh
- Navigating back to listing refreshes heart icon states

---

## Services

### ApiService (`api_service.dart`)

| Method | API Endpoint | Description |
|--------|-------------|-------------|
| `getAvailableVillas(params)` | `GET /v1/villas/availability` | Fetches villas with optional dates, filters, sort, pagination |
| `getQuote(villaId, checkIn, checkOut)` | `GET /v1/villas/:id/quote` | Fetches nightly breakdown with GST |

- Attaches JWT `Authorization: Bearer <token>` header automatically
- Handles 401 → clears token, throws `ApiException`
- Sends dates only when user has selected them (browse mode support)

### AuthService (`auth_service.dart`)

| Method | Description |
|--------|-------------|
| `register(name, email, password)` | POST /v1/auth/register → stores token |
| `login(email, password)` | POST /v1/auth/login → stores token |
| `logout()` | Clears stored token from SharedPreferences |
| `getToken()` | Returns stored JWT token |
| `isLoggedIn()` | Checks if valid token exists |

### FavoriteService (`favorite_service.dart`)

| Method | API Endpoint | Description |
|--------|-------------|-------------|
| `toggleFavorite(villaId)` | `POST /v1/favorites/:id` | Toggle on/off, returns `bool` |
| `getFavoriteIds()` | `GET /v1/favorites/ids` | Returns `Set<int>` of villa IDs |
| `getFavoriteVillas()` | `GET /v1/favorites` | Returns `List<Villa>` with full details |

---

## Models

### Villa

```dart
class Villa {
  final int id;
  final String name;
  final String location;
  final String microLocation;
  final double rating;
  final int reviewCount;
  final int maxGuests;
  final int bedrooms;
  final int bathrooms;
  final int pools;
  final List<String> tags;
  final List<String> images;
  final int? nights;          // null in browse mode
  final double? subtotal;     // null in browse mode
  final double? avgPricePerNight; // null in browse mode
}
```

### Quote

```dart
class Quote {
  final DateTime checkIn;
  final DateTime checkOut;
  final int nights;
  final bool isAvailable;
  final List<NightlyRate> nightlyBreakdown;
  final double subtotal;
  final double gstRate;    // 0.18
  final double gst;
  final double total;
}
```

### SearchParams

```dart
class SearchParams {
  final String destination;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final int? guests;
  final String sort;
  final String order;
  final int page;
  final int limit;
  final double? minPrice;
  final double? maxPrice;
  final int? minBedrooms;
  final List<String> selectedTags;
  bool get hasDates => checkIn != null && checkOut != null;
}
```

---

## Widgets

### VillaCard

Main listing card with:
- **Image carousel** — `PageView` + `SmoothPageIndicator` with `CachedNetworkImage`
- **Heart icon** — filled/unfilled based on `isFavorite` prop, triggers `onFavoriteToggle`
- **Title + rating** — villa name with star rating
- **Location** — pin icon with micro-location
- **Meta row** — guests, bedrooms, bathrooms, pools
- **Tags** — horizontal scroll of colored chips
- **Pricing** — shows computed price or "Add dates for pricing" in browse mode

### EditSearchSheet

Bottom sheet with:
- Destination dropdown (Goa, Lonavala, Alibaug, Coorg)
- Date range picker (unrestricted — any date allowed)
- Guest counter with +/- buttons
- "Search Villas" CTA

### FilterSheet

Bottom sheet with:
- Price range (min/max text fields)
- Minimum bedrooms counter
- Tags multi-select chips
- Apply / Reset buttons

### SortSheet

Bottom sheet with sort options:
- Popularity (default for browse mode)
- Price: Low to High
- Price: High to Low

### SkeletonCard

Shimmer loading placeholder matching `VillaCard` layout.

---

## Theme & Design

Premium luxury aesthetic with warm earth tones:

| Token | Color | Usage |
|-------|-------|-------|
| `primary` | `#1A3C40` | Deep teal — buttons, accents, icons |
| `accent` | `#D4A574` | Warm gold — highlights, CTA secondary |
| `background` | `#F9F6F2` | Warm off-white — page background |
| `surface` | `#FFFFFF` | Card backgrounds |
| `starColor` | `#F9A825` | Rating stars |
| `tagBg` | `#F0EBE3` | Tag chip backgrounds |

**Typography:**
- **Playfair Display** — headlines, villa names, display text
- **DM Sans** — body text, labels, meta information

---

## Key UX Patterns

### Optimistic UI for Favorites
Heart icon toggles instantly on tap. If the API call fails, it reverts back. No loading spinner for favorite toggle.

### Dual-Mode Browsing
App opens with all villas visible (browse mode). User selects dates to see availability-filtered results with pricing. Cards show "Add dates for pricing" instead of ₹0 in browse mode.

### Lazy Loading / Infinite Scroll
Listing loads 10 villas at a time. ScrollController detects when user reaches 80% scroll → loads next page automatically. Loading indicator shown at bottom during fetch.

### Auth Gate
App checks for stored JWT on launch. Expired/invalid tokens caught by 401 responses → user redirected to login. Token cleared on logout.

### Skeleton Loading
Shimmer placeholders match the exact layout of `VillaCard` for perceived performance during initial load.

---

## Folder Placement Guide

```
lohono_app/
├── lib/
│   ├── main.dart
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── listing_screen.dart
│   │   ├── villa_detail_screen.dart
│   │   └── favorites_screen.dart
│   ├── services/
│   │   ├── api_service.dart
│   │   ├── auth_service.dart
│   │   └── favorite_service.dart
│   ├── models/
│   │   ├── villa.dart
│   │   ├── quote.dart
│   │   └── search_params.dart
│   ├── widgets/
│   │   ├── villa_card.dart
│   │   ├── search_summary_bar.dart
│   │   ├── edit_search_sheet.dart
│   │   ├── filter_sheet.dart
│   │   ├── sort_sheet.dart
│   │   └── skeleton_card.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── utils/
│       └── constants.dart
├── pubspec.yaml
└── README.md
```