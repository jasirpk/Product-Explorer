# Product Explorer

A Flutter-based product browsing application built using **Cubit (BLoC)** and **Clean Architecture principles**. The application allows users to explore products, search and filter by category, view detailed product information, and access previously cached products when offline.

## Features

- **Product Listing:** Browse products with images, titles, prices, categories, and ratings.
- **Product Details:** View product descriptions, pricing, discounts, specifications, availability, and customer reviews.
- **Search:** Search products by keyword.
- **Category Filtering:** Filter products by their respective categories.
- **Pagination:** Load products incrementally to improve browsing performance.
- **Offline Support:** Cache product data locally using Hive and retrieve cached products when the network is unavailable.
- **Image Loading:** Display product images with loading placeholders and error handling.
- **Error Handling:** Dedicated loading, empty, and error states with retry functionality.
- **Pull to Refresh:** Refresh the product listing.
- **Native Splash Screen:** Customized launch screen for Android and iOS.
- **Custom App Icon:** Branded launcher icon for Android and iOS.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Programming language |
| flutter_bloc | State management using Cubit |
| Equatable | State and model comparison |
| HTTP | REST API communication |
| Hive | Local database and offline caching |
| Cached Network Image | Network image caching |
| Mocktail | Mock dependencies in tests |
| bloc_test | Testing Cubit state transitions |
| Flutter Native Splash | Native splash screen generation |
| Flutter Launcher Icons | App icon generation |

## API Integration

The application uses the DummyJSON Products API.

**Base URL:** `https://dummyjson.com`

Endpoints used:

| Endpoint | Purpose |
|---|---|
| `/products` | Fetch products with pagination |
| `/products/{id}` | Fetch product details |
| `/products/search?q={query}` | Search products |
| `/products/categories` | Retrieve product categories |
| `/products/category/{category}` | Fetch products by category |

API documentation: https://dummyjson.com/docs/products

## Architecture

The project follows a layered architecture with separation between data, domain, and presentation responsibilities.

```text
lib/
├── main.dart
├── app.dart
│
├── core/
│   ├── constants/
│   │   └── api_constants.dart
│   ├── network/
│   │   └── api_client.dart
│   ├── storage/
│   └── theme/
│       └── app_theme.dart
│
└── features/
    └── products/
        ├── data/
        │   ├── datasources/
        │   │   ├── product_remote_data_source.dart
        │   │   └── product_local_data_source.dart
        │   ├── models/
        │   │   ├── product_model.dart
        │   │   └── product_response.dart
        │   └── repositories/
        │       └── product_repository_impl.dart
        │
        ├── domain/
        │   └── repositories/
        │       └── product_repository.dart
        │
        └── presentation/
            ├── cubit/
            │   ├── product_cubit.dart
            │   ├── product_state.dart
            │   ├── product_details_cubit.dart
            │   └── product_details_state.dart
            │
            ├── screens/
            │   ├── product_list_screen.dart
            │   └── product_details_screen.dart
            │
            └── widgets/
                ├── product_card.dart
                └── product_status_view.dart

test/
└── features/
    └── products/
        ├── data/
        │   └── repositories/
        │       └── product_repository_impl_test.dart
        └── presentation/
            ├── cubit/
            │   ├── product_cubit_test.dart
            │   └── product_details_cubit_test.dart
            └── screens/
                ├── product_list_screen_test.dart
                └── product_details_screen_test.dart
```

## State Management

The application uses **Cubit** from `flutter_bloc` to manage application state.

### ProductCubit

Responsible for:
- Loading products.
- Searching products.
- Filtering products by category.
- Handling pagination.
- Managing loading, success, empty, and error states.
- Preventing outdated asynchronous requests from updating the latest UI state.

### ProductDetailsCubit

Responsible for:
- Loading product details.
- Managing loading, success, and error states.
- Retrying failed requests.
- Preventing outdated product requests from overwriting newer results.

## Offline Caching

Hive is used as the local storage solution.

The repository follows a remote-first approach:

1. Request product data from the remote API.
2. Cache successful responses locally.
3. Retrieve cached data when remote requests fail.
4. Use locally cached data to support offline browsing.

Product data and product details are cached separately to support efficient retrieval.

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Xcode
- VS Code or Android Studio

### Installation

Clone the repository:

```bash
git clone https://github.com/jasirpk/Product-Explorer
```

Navigate to the project directory:

```bash
cd product_explorer
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

## Running Tests

Run all automated tests:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

### Test Coverage Areas

The project includes automated tests for:

- Repository operations and local caching.
- ProductCubit state management.
- ProductDetailsCubit state management.
- Product listing screen widgets.
- Product details screen widgets.
- Error handling and retry behaviour.
- Pagination and category filtering.

**Current test result: 29 tests passing.**

## Build

### Android

```bash
flutter build apk --release
```

### iOS

```bash
flutter build ios --release --no-codesign
```

## Screenshots

### Product Listing
![Product Listing](screenshots/product_lists.png)

### Product Search
![Product Search](screenshots/product_search.png)

### Category Filtering
![Category Filtering](screenshots/category_filter.png)

### Product Details
![Product Details](screenshots/product_detail.png)

### Customer Reviews
![Customer Reviews](screenshots/customer_reviews.png)

## Project Information

**Project:** Product Explorer  
**Framework:** Flutter  
**State Management:** Cubit (BLoC)  
**API:** DummyJSON Products API  
**Database:** Hive

---

Developed as part of the Flutter Developer Machine Test.
