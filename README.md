# Daywise

Native iOS schedule planner for work, study, training, and personal tasks. Features a home screen widget and flexible recurrence rules. Designed for jailbroken devices (TrollStore, iOS 17+). Installs via IPA, no Apple signature required.

## Features

- Universal event scheduler with custom categories
- Day, week, and list views with visual time grid
- Recurring events (weekly, biweekly) with custom day selection
- Event exceptions and end dates
- Local notifications with customizable reminder offset
- Custom categories with colors and icons
- Configurable schedule display range
- Home screen widget showing upcoming events
- Light and dark theme support
- Data shared between app and widget via App Groups

## Building

The project uses XcodeGen to generate the Xcode project from `project.yml`:

```bash
# Install XcodeGen (if not installed)
brew install xcodegen

# Generate Xcode project
xcodegen generate

# Open project
open Daywise.xcodeproj
```

Configure App Groups in both targets:
- Main app: `Daywise`
- Widget extension: `DaywiseWidget`
- App Group ID: `group.daywise.app`

Build via `xcodebuild` or Xcode. GitHub Actions workflow included for automated IPA builds.

## Architecture

```
Sources/
├── ScheduleApp/
│   ├── ScheduleApp.swift          # App entry point
│   ├── AppGroup.swift             # Shared UserDefaults container
│   ├── Models/
│   │   ├── Event.swift            # Event data model with RecurrenceRule
│   │   ├── Category.swift         # User-defined categories
│   │   ├── EventOccurrence.swift  # Occurrence instance
│   │   └── AppSettings.swift      # User preferences
│   ├── Services/
│   │   ├── EventStore.swift       # Data persistence and CRUD
│   │   ├── RecurrenceService.swift # Recurrence expansion logic
│   │   ├── NotificationScheduler.swift # Local notification scheduling
│   │   └── OverlapLayoutService.swift # Event overlap layout calculations
│   ├── Views/
│   │   ├── ScheduleView.swift     # Main view with mode switcher
│   │   ├── DayGridView.swift      # Single day time grid
│   │   ├── WeekGridView.swift     # Week time grid
│   │   ├── ListScheduleView.swift # List view
│   │   ├── AddEventView.swift     # Event creation form
│   │   ├── EventDetailView.swift  # Event detail sheet
│   │   ├── SettingsView.swift     # App settings
│   │   └── CategoryManagerView.swift # Category CRUD
│   └── Extensions/
│       └── Color+Hex.swift        # Hex color support
├── ScheduleWidget/
│   ├── ScheduleWidget.swift       # Widget views
│   ├── WidgetEntry.swift          # Timeline entry model
│   └── WidgetTimeline.swift       # Timeline provider
└── Tests/
    └── DaywiseTests/
        └── RecurrenceServiceTests.swift # Recurrence tests
```

## Data Model

**Event**: Title, start date/time, duration, category, location, notes, reminder, recurrence rule.

**Recurrence**: None, weekly (specific days), biweekly (specific days + anchor date). Optional end date and exception dates for skipping specific occurrences.

**Category**: User-created with name, color, and SF Symbol icon. Default categories provided on first launch.

**Settings**: First day of week, schedule display hours, theme mode. Stored in App Group for widget access.

## Installation

Install via TrollStore on a jailbroken device. IPA artifacts are published in Releases when a tag is created.

## License

MIT
