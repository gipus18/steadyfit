# SteadyFit

## Menjalankan
    flutter create . --platforms=android,ios
    flutter pub get
    flutter run

## Struktur
    lib/core/       theme, database, widgets, services, router (dipakai lintas fitur)
    lib/features/   home, log, fasting, meal_plan, progress
                    masing-masing: data (model, repository), application (provider), presentation (UI)
    assets/data/    data TKPI
