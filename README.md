# School Schedule App

Нативное iOS-приложение для управления расписанием событий (школа, репетитор, совещание и другое) с виджетом. Предназначено для джейлбрейкнутых устройств (TrollStore, iOS 18+). Устанавливается через IPA, подпись Apple не требуется.

## Возможности

- Добавление, редактирование и удаление событий
- Настройка дня недели, времени и типа события
- Виджет на главном экране: ближайшее событие
- Общие данные между приложением и виджетом через App Groups

## Сборка

Проект не содержит `.xcodeproj` — создайте его в Xcode вручную:

1. Откройте Xcode → Create a new project → App (SwiftUI)
2. Название: `ScheduleApp`, интерфейс: SwiftUI, язык: Swift
3. Добавьте все `.swift` файлы из `Sources/` в проект
4. Добавьте два таргета: основное приложение и виджет-экстеншн (`ScheduleWidget`)
5. Настройте App Groups: `group.schoolschedule.app` в обоих таргетах (Capabilities → App Groups)
6. В виджете добавьте `widgetBundle` с основным виджетом
7. Соберите через `xcodebuild` или Xcode

Сборка через GitHub Actions:

```bash
# В репозитории уже есть .github/workflows/build-ipa.yml
# Запускается при пуше в main или вручную (workflow_dispatch)
# Требуется macOS-раннер (GitHub предоставляет)
```

IPA публикуется в Releases при создании тега. Установите его через TrollStore на джейлбрейкнутом iPhone.

## Структура

```
school-schedule-app/
├── Sources/
│   ├── Shared/
│   │   └── AppGroup.swift
│   ├── ScheduleApp/
│   │   ├── ScheduleApp.swift
│   │   ├── ContentView.swift
│   │   ├── AddEventView.swift
│   │   ├── SettingsView.swift
│   │   ├── Event.swift
│   │   └── EventStore.swift
│   └── ScheduleWidget/
│       ├── ScheduleWidget.swift
│       ├── WidgetEntry.swift
│       └── WidgetTimeline.swift
├── ExportOptions.plist
├── .github/
│   └── workflows/
│       └── build-ipa.yml
├── .gitignore
└── README.md
```

## Лицензия

MIT