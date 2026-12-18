# Mini Product Explorer

A clean, responsive Flutter e-commerce catalog app powered by the [FakeStore API](https://fakestoreapi.com/). Users can browse products, search by title, filter by category or favorites, inspect full product details, and persist favorite items locally across app restarts.

## Implemented Features

- **Responsive Product Grid**: Displays products in a 2-column grid on mobile screens and scales smoothly to 3–5 columns on tablet and desktop viewports, with pull-to-refresh (`RefreshIndicator`).
- **Live Search**: Case-insensitive title search with an inline clear button.
- **Category Filter Bar**: Horizontal scrollable filter chips starting with `All`, followed by formatted categories loaded from the API.
- **Product Detail Screen**: Scrollable view showing the product image, category badge, full title, formatted price, 5-star rating with review count, and full description.
- **Persisted Favorites & Cross-Screen Sync**: Toggle favorites from either a product card or the detail screen `AppBar`; changes sync immediately across screens, persist locally, and surface a `SnackBar` if saving fails.
- **Favorites-Only Filter**: Toggleable `AppBar` action with a live favorite count badge and tailored empty-state prompts.
- **Explicit UI States**: Dedicated Loading, Empty (with filter-reset action), and Error (with working Retry button) views.

## Architecture Overview

The project uses a clean, beginner-readable MVVM-lite layered structure inside `lib/`:

```text
lib/
├── main.dart                         # App entry point and ChangeNotifierProvider wiring
├── models/
│   └── product.dart                  # Plain Dart Product & Rating models with safe fromJson
├── data/
│   ├── api_service.dart              # FakeStore HTTP client, status checks, and timeout/error mapping
│   ├── favorites_storage.dart        # Local Set<int> persistence via SharedPreferences
│   └── product_repository.dart       # Coordinates ApiService and FavoritesStorage
├── providers/
│   └── product_provider.dart         # ChangeNotifier holding catalog, filter, and favorites state
└── ui/
    ├── screens/
    │   ├── product_list_screen.dart  # Catalog grid, search bar, filters, and pull-to-refresh
    │   └── product_detail_screen.dart# Scrollable product detail view with synced favorite button
    └── widgets/
        ├── category_filter_bar.dart  # Horizontal ChoiceChip category selector
        ├── product_card.dart         # Product grid card with CachedNetworkImage and heart button
        └── state_views.dart          # Reusable Loading, Empty, Error+Retry, and SnackBar helpers
```

### Technical Choices

- **State Management (`provider`)**: Uses a single `ProductProvider` (`ChangeNotifier`) injected at the app root so list and detail screens share one source of truth without unnecessary boilerplate.
- **Repository Pattern (`ProductRepository`)**: Separates networking (`ApiService`) and local storage (`FavoritesStorage`) from UI state, enabling straightforward unit and widget testing via constructor injection.
- **Networking (`http`)**: Fetches `/products` and `/products/categories` with explicit HTTP status validation, timeouts, and user-friendly `ApiException` messages.
- **Local Persistence (`shared_preferences`)**: Stores favorite product IDs locally as a `List<String>` mapped to a `Set<int>`.
- **Image Caching (`cached_network_image`)**: Caches product images with an explicit loading spinner placeholder and a broken-image fallback icon.

## Getting Started

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```
2. **Run the app** (on an attached emulator, simulator, device, or Chrome):
   ```bash
   flutter run
   ```
3. **Run static analysis**:
   ```bash
   flutter analyze
   ```
4. **Run the unit and widget test suite**:
   ```bash
   flutter test
   ```
5. **Build an Android release APK**:
   ```bash
   flutter build apk --release
   ```

## Trade-offs & Next Steps

- **In-memory filtering without debouncing**: Since the FakeStore catalog is small (20 items), filtering runs synchronously in memory without debounce timers. For larger catalogs, adding a ~250ms search debounce or server-side query parameters would keep typing smooth.
- **Online-first catalog fetch**: Favorites persist offline via `shared_preferences`, while products are fetched fresh from the API on startup and pull-to-refresh. Caching the last fetched product JSON locally (e.g., via `shared_preferences` or SQLite) would allow full offline browsing.
- **Client-side pagination**: FakeStore returns the full catalog in one response; a production backend with hundreds of items would benefit from cursor/page-based pagination on scroll.

## Screenshots

_Add screenshots of your running app here before sharing for review:_

| Product List | Category & Search Filter | Product Detail |
| :---: | :---: | :---: |
| ![Product List](docs/screenshots/product_list.png) | ![Filtered View](docs/screenshots/filtered_view.png) | ![Product Detail](docs/screenshots/product_detail.png) |
