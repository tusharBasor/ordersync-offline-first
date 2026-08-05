# OrderSync

OrderSync is a Flutter order management app demonstrating offline-first data handling, local persistence, queued status updates, and synchronization when connectivity returns.

## Features

- Order list with search and status filters
- Order details
- Status update flow
- Settings and manual sync
- Local Hive cache
- Offline update queue
- Automatic local-first state updates
- Queue retry behavior
- Loading, empty, and error states
- Clean Material 3 dashboard-style UI

## Tech Stack

- Flutter
- Dart
- Riverpod using `StateNotifier` and `StateNotifierProvider`
- Hive
- Dio
- `connectivity_plus`
- Material 3

## Architecture

The project uses a simple feature-first structure. Order-related models, repository, providers, screens, and local UI pieces live inside the orders feature. Shared services such as API, Hive, and connectivity live inside `core`.

Data flow:

```text
UI
-> OrderNotifier
-> OrderRepository
-> ApiService / HiveService / ConnectivityService
```

This architecture was chosen because it gives clear separation of responsibilities, is easy to understand, and fits a small assignment. It avoids unnecessary enterprise abstraction such as use cases, generic repositories, service locators, and generated dependency injection.

## State Management Choice

Riverpod `StateNotifier` was selected because it keeps state predictable and immutable, wires dependencies through providers, and reduces widget-level state logic. It also makes the repository easier to test because dependencies can be replaced with simple fakes.

The project does not use code generation, `AsyncNotifier`, `NotifierProvider`, provider families, or complex provider patterns.

## Offline-First Flow

App start:

1. Load cached orders from Hive.
2. Show cached data immediately.
3. If online, fetch remote data.
4. Save fresh data locally.

Offline update:

1. Update local order immediately.
2. Store queued update in Hive.
3. Reflect updated status in UI.

Sync:

1. Read pending updates.
2. Send each update to API.
3. Remove only successful entries.
4. Keep failed entries for retry.
5. Refresh orders after sync.

## Conflict Handling

Each status update contains `updatedAt`. Pending local updates are merged over older remote or mock data so that the latest timestamp wins.

For a real backend, server-side versioning or revision IDs would be preferable because they make conflict handling more reliable across multiple devices and users.

## Mock API Limitation

The mock API stores remote data in memory for the current app process. It resets when the app process restarts.

The app currently seeds five mock orders. Hive data and queued updates remain locally persisted. A production implementation would use a persistent backend.

## Project Structure

```text
lib/
|-- core/
|   |-- constants.dart
|   `-- services/
|       |-- api_service.dart
|       |-- connectivity_service.dart
|       `-- hive_service.dart
|-- features/
|   |-- orders/
|   |   |-- models/
|   |   |   |-- order.dart
|   |   |   `-- queued_status_update.dart
|   |   |-- providers/
|   |   |   |-- order_notifier.dart
|   |   |   |-- order_providers.dart
|   |   |   `-- order_state.dart
|   |   |-- repository/
|   |   |   `-- order_repository.dart
|   |   `-- screens/
|   |       |-- order_details_screen.dart
|   |       |-- order_list_screen.dart
|   |       `-- update_status_screen.dart
|   `-- settings/
|       `-- screens/
|           `-- settings_screen.dart
`-- main.dart
```

## Tests

Current repository tests cover:

- Offline local update and queue creation
- Successful queue sync
- Failed queue retention
- Cached fallback
- Online remote refresh and cache save
- Synced status remains after refresh

## Running the Project

```bash
flutter pub get
flutter run
```

## Running Tests

```bash
flutter test
```

## Build

```bash
flutter build apk --release
```

## Assumptions

- A mock API is used because no backend was provided.
- Manual Sync Now is included for clear demonstration.
- A simple latest-`updatedAt`-wins strategy is used.

## AI Usage

AI tools were used extensively to accelerate the initial project structure, boilerplate implementation, offline synchronization logic, test scaffolding, and documentation drafting. I guided the work through iterative prompts, reviewed the generated implementation, tested the application manually, identified and corrected the mock API synchronization issue, verified offline queue behavior, and finalized the architecture and implementation decisions. I also reviewed the main data flow, state management, local persistence, synchronization queue, and trade-offs before preparing the submission.

## Future Improvements

- Persistent backend
- Authentication
- Pagination
- Background sync
- Exponential retry
- Server revision/version conflict handling
- Crashlytics and analytics
- Widget and integration tests
