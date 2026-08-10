# pos_app

POS Mini Mart — Flutter monorepo (Melos + Clean Architecture).

See [REQUIREMENTS.md](REQUIREMENTS.md) for full product and architecture requirements.

## Structure

```
packages/
  app_config, app_event_bus, app_session, common, app_sync
  app_design_system, app_di, app_router, app_shell, splash
  authentication, sales, products, inventory, reports, settings
```

## Setup

```bash
fvm dart pub get
fvm dart run melos bootstrap
fvm dart run melos run gen
fvm dart run melos run analyze
```

## Run

```bash
fvm flutter run -t lib/main_dev.dart
```
