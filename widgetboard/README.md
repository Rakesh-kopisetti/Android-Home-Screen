# WidgetBoard - Flutter Home Screen Widgets

A Flutter application that demonstrates Android home screen widgets displaying real-time information. This project implements two distinct widgets: a Weather Widget showing current temperature and a Task Counter Widget displaying pending tasks.

## Project Overview

WidgetBoard bridges the gap between Flutter and native Android components to create functional home screen widgets. The application showcases:

- **Weather Widget**: Displays current temperature from Berlin, Germany using the Open-Meteo API
- **Task Counter Widget**: Shows the count of pending tasks from a local JSON file
- **Background Updates**: Uses WorkManager for periodic widget updates (every 15 minutes)
- **Deep Linking**: Tapping widgets opens relevant screens within the app using deep links
- **Data Persistence**: Shares data between Dart and native code via SharedPreferences

## Architecture

### Directory Structure

```
widgetboard/
├── lib/
│   ├── main.dart                          # App entry point with WorkManager setup
│   ├── services/
│   │   └── widget_update_service.dart     # Service for fetching data and updating widgets
│   ├── screens/
│   │   ├── weather_details_screen.dart    # Weather details display screen
│   │   └── task_list_screen.dart          # Task list display screen
│   └── providers/
│       └── task_provider.dart             # State management for tasks using Provider
├── android/
│   ├── app/
│   │   ├── src/main/
│   │   │   ├── kotlin/com/example/widgetboard/
│   │   │   │   ├── MainActivity.kt        # Main Flutter activity
│   │   │   │   ├── WeatherWidgetProvider.kt
│   │   │   │   └── TaskWidgetProvider.kt
│   │   │   ├── res/
│   │   │   │   ├── layout/
│   │   │   │   │   ├── weather_widget_layout.xml
│   │   │   │   │   └── task_counter_widget_layout.xml
│   │   │   │   ├── xml/
│   │   │   │   │   ├── weather_widget_info.xml
│   │   │   │   │   └── task_widget_info.xml
│   │   │   │   └── values/
│   │   │   │       └── strings.xml
│   │   │   └── AndroidManifest.xml        # Manifest with widget registration and deep linking
├── assets/
│   └── tasks.json                         # Seed data for tasks
└── pubspec.yaml                           # Flutter dependencies

```

## Core Technologies

### Dependencies

- **home_widget** (^0.5.0): Enables communication between Flutter and native widget components
- **workmanager** (^0.5.2): Manages background periodic tasks
- **http** (^1.2.1): Fetches weather data from API
- **shared_preferences** (^2.2.3): Local data persistence
- **provider** (^6.0.0): State management for the Flutter app

### Architecture Patterns

1. **Service Layer**: `WidgetUpdateService` handles all data fetching and widget updates
2. **Provider Pattern**: `TaskProvider` manages task state in the Flutter app
3. **Deep Linking**: URI scheme `widgetboard://` enables navigation from widgets to app screens

## Setup and Installation

### Prerequisites

- Flutter 3.10.4 or higher
- Android SDK 33 or higher
- Kotlin 1.8 or higher
- Gradle 7.0 or higher

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/Rakesh-kopisetti/Android-Home-Screen.git
   cd widgetboard
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

4. **Build release APK**
   ```bash
   flutter build apk --release
   ```

   The generated APK will be available at:
   ```
   build/app/outputs/flutter-apk/app-release.apk
   ```

## Widget Configuration

### Weather Widget

**Location**: `android/app/src/main/res/layout/weather_widget_layout.xml`

- **Display**: Shows temperature in Celsius with a weather icon
- **Size**: 2×1 cells (default)
- **Update Frequency**: Every 15 minutes
- **Appearance**: Blue background with white text

**Data Source**: Open-Meteo API
- Endpoint: `https://api.open-meteo.com/v1/forecast?latitude=52.52&longitude=13.41&current_weather=true`
- Location: Berlin, Germany (52.52°N, 13.41°E)
- No API key required

**Deep Link**: `widgetboard://weather` → Opens weather details screen

### Task Counter Widget

**Location**: `android/app/src/main/res/layout/task_counter_widget_layout.xml`

- **Display**: Shows count of pending (incomplete) tasks
- **Size**: 2×1 cells (default)
- **Update Frequency**: Every 15 minutes
- **Appearance**: Green background with white text
- **Data Source**: Local `assets/tasks.json`

**Deep Link**: `widgetboard://tasks` → Opens task list screen

## Data Flow

### Weather Widget Update Flow

```
[WorkManager Periodic Task]
           ↓
[updateWeatherWidget()]
           ↓
[HTTP GET to Open-Meteo API]
           ↓
[Parse JSON Response]
           ↓
[HomeWidget.saveWidgetData('temperature', ...)]
           ↓
[SharedPreferences Update]
           ↓
[Native Widget Refresh]
```

### Task Widget Update Flow

```
[WorkManager Periodic Task]
           ↓
[updateTaskWidget()]
           ↓
[Load assets/tasks.json]
           ↓
[Count tasks with completed=false]
           ↓
[HomeWidget.saveWidgetData('pending_task_count', ...)]
           ↓
[SharedPreferences Update]
           ↓
[Native Widget Refresh]
```

## Background Updates

### WorkManager Configuration

- **Task Name**: `widget-update-task`
- **Task Type**: `Periodic`
- **Frequency**: 15 minutes (900,000 milliseconds)
- **Callback Dispatcher**: Top-level function executed in background

```dart
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // Updates both weather and task widgets
  });
}
```

**Note**: Due to Android Doze mode and battery optimization, updates may not occur at exact 15-minute intervals. WorkManager handles rescheduling and ensures eventual execution.

## Deep Linking

The app uses the `widgetboard://` URI scheme for deep linking from widgets to app screens.

### Configuration in AndroidManifest.xml

```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW"/>
    <category android:name="android.intent.category.DEFAULT"/>
    <category android:name="android.intent.category.BROWSABLE"/>
    <data android:scheme="widgetboard"/>
</intent-filter>
```

### Supported Routes

- `widgetboard://weather` → WeatherDetailsScreen
- `widgetboard://tasks` → TaskListScreen

## Task Data Format

### assets/tasks.json

```json
{
  "tasks": [
    {"id": "1", "title": "Buy milk", "completed": false},
    {"id": "2", "title": "Finish report", "completed": true},
    {"id": "3", "title": "Call mom", "completed": false},
    {"id": "4", "title": "Review code", "completed": false},
    {"id": "5", "title": "Updated documentation", "completed": true}
  ]
}
```

- **id**: Unique task identifier (string)
- **title**: Task description (string)
- **completed**: Task completion status (boolean)

## Usage

### First Launch

1. The app initializes WorkManager and schedules periodic updates
2. Initial widget data is fetched and saved
3. Main screen displays two widget cards

### Widget Interaction

- **Home Screen**: Displays widget cards for quick access
- **Weather Details**: Shows current temperature, location, and refresh button
- **Task List**: Shows pending and completed tasks separately
- **Auto-Update**: Widgets update automatically every 15 minutes via background task

### Adding Widgets to Home Screen

1. Long-press home screen
2. Select "Widgets"
3. Find "WidgetBoard" app
4. Choose "Weather Widget" or "Task Counter Widget"
5. Tap widget on home screen to open details in app

## Design Choices

### 1. Service-Based Architecture
- Centralized `WidgetUpdateService` for all data operations
- Easier to test and maintain
- Avoids code duplication between background and foreground updates

### 2. Provider for State Management
- Lightweight and intuitive
- Efficient rebuilds with `Consumer` and `ChangeNotifier`
- Works well with class-based models like `Task`

### 3. WorkManager for Background Tasks
- Official Android recommendation for deferrable, guaranteed work
- Handles Doze mode and battery optimizations automatically
- More reliable than periodic timer-based approaches

### 4. SharedPreferences via HomeWidget
- Simple data serialization
- No complex serialization required
- Works across process boundaries

### 5. Open-Meteo API
- No authentication required
- Free tier suitable for personal/learning projects
- Reliable and well-documented

## Error Handling

### Network Errors
- Weather update gracefully falls back to "Error" or "N/A"
- Widget displays last known good value or error state
- HTTP timeout set to 10 seconds

### File Loading Errors
- Task count defaults to 0 if JSON fails to load
- Error messages printed to console for debugging
- Widget shows sensible defaults

### Background Task Errors
- Errors caught in `callbackDispatcher`
- WorkManager automatically retries failed tasks
- Logged for debugging with `print()` statements

## Testing

### Manual Testing Steps

1. **Install app**
   ```bash
   flutter run
   ```

2. **Verify WorkManager initialization**
   - Check logcat: `adb logcat | grep workmanager`

3. **Test weather update**
   - Open Weather Details screen
   - Verify temperature displays
   - Wait 15+ minutes or manually trigger via dev menu

4. **Test task count**
   - Open Task List screen
   - Count pending tasks (should be 3)
   - Verify task counter widget matches

5. **Test deep linking**
   - Add widgets to home screen
   - Tap each widget
   - Verify correct screen opens

### Building and Testing APK

```bash
# Build release APK
flutter build apk --release

# Install on device
adb install build/app/outputs/flutter-apk/app-release.apk

# View logs
adb logcat
```

## Troubleshooting

### Widget Not Appearing in Picker

**Solution**: Verify receiver registration in `AndroidManifest.xml`
```xml
<receiver android:name=".WeatherWidgetProvider" android:exported="true">
    <intent-filter>
        <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
    </intent-filter>
    <meta-data android:name="android.appwidget.provider" 
               android:resource="@xml/weather_widget_info" />
</receiver>
```

### Widget Data Not Updating

**Debugging Steps**:
1. Check background task logs: `adb logcat | grep workmanager`
2. Add print statements to `callbackDispatcher()`
3. Manually test `WidgetUpdateService` methods
4. Verify SharedPreferences access from Kotlin code

### Deep Links Not Working

**Solution**: Verify intent-filter in `AndroidManifest.xml`
```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW"/>
    <category android:name="android.intent.category.DEFAULT"/>
    <category android:name="android.intent.category.BROWSABLE"/>
    <data android:scheme="widgetboard"/>
</intent-filter>
```

Test with:
```bash
adb shell am start -W -a android.intent.action.VIEW \
  -d "widgetboard://weather" com.example.widgetboard
```

## Future Enhancements

1. **Multiple Locations**: Allow users to select weather location
2. **Custom Update Frequency**: Let users configure widget update intervals
3. **Dynamic Icons**: Display different icons based on weather conditions
4. **Push Notifications**: Notify users of urgent tasks
5. **Widget Customization**: Allow users to customize widget appearance
6. **Local Database**: Replace JSON with SQLite for task persistence
7. **Cloud Sync**: Sync tasks across devices

## Requirements Fulfillment Checklist

- ✅ XML layout files for weather and task widgets
- ✅ Widget configuration XML files with correct attributes
- ✅ AppWidgetProvider classes (WeatherWidgetProvider, TaskWidgetProvider)
- ✅ WidgetUpdateService with updateWeatherWidget() and updateTaskWidget()
- ✅ WorkManager periodic task setup (15-minute frequency)
- ✅ Open-Meteo API integration for weather data
- ✅ Seed data file (assets/tasks.json) with task parsing
- ✅ Deep linking for widget click handlers
- ✅ AndroidManifest.xml widget registration and deep linking configuration
- ✅ README.md with setup and run instructions
- ✅ Release APK build output

## License

This project is available under the MIT License.

## Support

For questions or issues, please refer to the Flutter documentation:
- [Flutter Official Docs](https://flutter.dev/docs)
- [Android Widgets Documentation](https://developer.android.com/guide/topics/appwidgets)
- [WorkManager Plugin](https://pub.dev/packages/workmanager)
- [Home Widget Package](https://pub.dev/packages/home_widget)
