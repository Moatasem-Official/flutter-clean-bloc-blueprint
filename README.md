<div align="center">
  <img src="./assets/banner.svg" alt="Flutter Clean BLoC Blueprint" width="100%" />
</div>

<br />

# Flutter Clean BLoC Blueprint

[![Flutter CI](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](./.github/workflows/flutter-ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.x%20%7C%20Dart%203.8%2B-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Feature--First%20Clean-0F766E?style=for-the-badge)](#architecture)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)](./LICENSE)

A production-ready **Feature-First Clean Architecture** reference template for Flutter applications, built from patterns used in live iOS and Android commercial apps.

It demonstrates strict layer boundaries, predictable state transitions with `flutter_bloc`, functional error handling (`Either<Failure, T>`), dependency injection via `get_it`, `dio` error normalization, cache-aside fallback, and a complete unit/BLoC/widget test suite wired into GitHub Actions CI.

---

## Architecture

```mermaid
flowchart LR
    UI["Presentation Layer\nPages · Widgets · ProductsBloc"] -->|"Dispatches UseCase"| DOM["Domain Layer\nEntities · Repository Contract · UseCases"]
    DOM -->|"Implemented by"| DATA["Data Layer\nProductRepositoryImpl · Models"]
    DATA -->|"Remote fetch"| NET["DioClient\nREST API + Typed Exceptions"]
    DATA -->|"Cache read / fallback"| CACHE["LocalDataSource\nIn-Memory Cache"]
    DI["GetIt Service Locator"] -.->|"Wires dependencies"| UI
    DI -.-> DATA
```

### Layer Responsibilities

| Layer | Responsibility | Key Components |
| :--- | :--- | :--- |
| **`core/`** | Shared infrastructure independent of features | `di/service_locator.dart`, `error/exceptions.dart`, `error/failures.dart`, `network/dio_client.dart`, `usecases/usecase.dart`, `theme/app_theme.dart` |
| **`domain/`** | Pure Dart business rules with zero Flutter or HTTP imports | `Product`, `ProductRepository`, `GetProductsUseCase`, `SearchProductsUseCase` |
| **`data/`** | DTO parsing, HTTP transport, cache-aside strategy, exception-to-failure mapping | `ProductModel`, `ProductRemoteDataSource`, `ProductLocalDataSource`, `ProductRepositoryImpl` |
| **`presentation/`** | Sealed events, immutable states, BLoC orchestration, Material 3 UI | `ProductsEvent`, `ProductsState`, `ProductsBloc`, `ProductsPage`, `ProductCard` |

---

## Project Structure

```text
lib/
├── main.dart
├── core/
│   ├── di/service_locator.dart
│   ├── error/
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   ├── network/
│   │   ├── api_endpoints.dart
│   │   └── dio_client.dart
│   ├── theme/app_theme.dart
│   └── usecases/usecase.dart
└── features/
    └── products/
        ├── data/
        │   ├── datasources/
        │   │   ├── product_local_datasource.dart
        │   │   └── product_remote_datasource.dart
        │   ├── models/product_model.dart
        │   └── repositories/product_repository_impl.dart
        ├── domain/
        │   ├── entities/product.dart
        │   ├── repositories/product_repository.dart
        │   └── usecases/
        │       ├── get_products_usecase.dart
        │       └── search_products_usecase.dart
        └── presentation/
            ├── bloc/
            │   ├── products_bloc.dart
            │   ├── products_event.dart
            │   └── products_state.dart
            ├── pages/products_page.dart
            └── widgets/
                ├── product_card.dart
                └── products_status_views.dart
```

---

## Engineering Practices Demonstrated

- **Strict Static Analysis:** `strict-casts`, `strict-inference`, `strict-raw-types`, and `flutter_lints` configured in [`analysis_options.yaml`](./analysis_options.yaml).
- **Typed Error Boundary:** Transport errors (`DioException`) are converted into `NetworkException` / `ServerException` inside `DioClient`, then mapped to domain `Failure` subtypes in `ProductRepositoryImpl`.
- **Cache-Aside + Graceful Fallback:** Reads from warm cache when available, hydrates cache on fresh remote fetches, and falls back to cached data if a forced refresh hits an offline/server error.
- **Full Test Pyramid:**
  - Domain use case tests (`get_products_usecase_test.dart`)
  - Repository cache/network/error-mapping tests (`product_repository_impl_test.dart`)
  - `bloc_test` state-transition tests (`products_bloc_test.dart`)
  - Widget rendering & interaction tests (`products_page_test.dart`)

---

## Running Locally

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
flutter run
```

---

## Author

**Moatasem Nagy** — Mobile Software Engineer (Flutter · Dart · iOS &amp; Android)  
[GitHub](https://github.com/Moatasem-Official) · [LinkedIn](https://www.linkedin.com/in/eng-moatasem-nagy/) · [moatasemnagy3@gmail.com](mailto:moatasemnagy3@gmail.com)
