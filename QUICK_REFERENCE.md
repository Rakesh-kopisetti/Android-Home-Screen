# WidgetBoard - Quick Reference Guide

## 📁 Project Location
```
c:\Users\RAKESH\Downloads\GPP\Android-Home-Screen\widgetboard\
```

## 📦 Build & Run Commands

### Install Dependencies
```bash
cd widgetboard
flutter pub get
```

### Run Development Version
```bash
flutter run
```

### Build Release APK
```bash
flutter build apk --release
```

### Clean Build
```bash
flutter clean
flutter pub get
flutter build apk --release
```

## 📍 Essential File Locations

### Android Widget Layouts
- `android/app/src/main/res/layout/weather_widget_layout.xml` - Weather widget UI
- `android/app/src/main/res/layout/task_counter_widget_layout.xml` - Task counter widget UI

### Widget Configuration
- `android/app/src/main/res/xml/weather_widget_info.xml` - Weather widget metadata
- `android/app/src/main/res/xml/task_widget_info.xml` - Task widget metadata

### Native Kotlin Code
- `android/app/src/main/kotlin/com/example/widgetboard/WeatherWidgetProvider.kt`
- `android/app/src/main/kotlin/com/example/widgetboard/TaskWidgetProvider.kt`
- `android/app/src/main/kotlin/com/example/widgetboard/MainActivity.kt`

### Flutter Code
- `lib/main.dart` - App entry point & WorkManager setup
- `lib/services/widget_update_service.dart` - Data fetching service
- `lib/screens/weather_details_screen.dart` - Weather screen
- `lib/screens/task_list_screen.dart` - Task list screen
- `lib/providers/task_provider.dart` - State management

### Configuration
- `pubspec.yaml` - Dependencies and assets
- `android/app/src/main/AndroidManifest.xml` - Android manifest

### Data
- `assets/tasks.json` - Task seed data

### Output
- `build/app/outputs/flutter-apk/app-release.apk` - Release APK (44.1 MB)

### Documentation
- `README.md` - Comprehensive project documentation
- `REQUIREMENTS_VERIFICATION.txt` - Requirements checklist
- `PROJECT_COMPLETION_SUMMARY.md` - Project summary

## 🔑 Key APIs & Dependencies

### home_widget (0.9.0)
- `HomeWidget.saveWidgetData()` - Save data for native widgets
- `HomeWidget.updateWidget()` - Trigger widget refresh

### workmanager (0.9.0+3)
- `Workmanager().initialize()` - Setup background task handler
- `Workmanager().registerPeriodicTask()` - Schedule periodic updates
- Frequency: **15 minutes**

### http (1.2.1)
- `http.get()` - Fetch weather data from API

### shared_preferences (2.2.3)
- Underlying storage for home_widget data

### provider (6.0.0)
- `ChangeNotifier` - Reactive state management
- `Consumer` - Listen to state changes

## 🌐 External APIs

### Open-Meteo Weather API
- **Endpoint:** `https://api.open-meteo.com/v1/forecast?latitude=52.52&longitude=13.41&current_weather=true`
- **Location:** Berlin, Germany
- **No API Key Required**
- **Response Format:** JSON with current_weather object

## 🔗 Deep Linking Schemes

### Weather Widget
- **URI:** `widgetboard://weather`
- **Opens:** Weather Details Screen

### Task Counter Widget  
- **URI:** `widgetboard://tasks`
- **Opens:** Task List Screen

## 📱 Widget Configuration

### Weather Widget
- **Size:** 2×1 cells
- **Update Interval:** 15 minutes (900,000 ms)
- **Background:** Blue (#holo_blue_light)
- **Data Key:** "temperature"

### Task Counter Widget
- **Size:** 2×1 cells
- **Update Interval:** 15 minutes (900,000 ms)
- **Background:** Green (#holo_green_light)
- **Data Key:** "pending_task_count"

## 🛠️ Android Configuration

### Target API Levels
- **Minimum:** 33
- **Target:** 34
- **Kotlin Version:** 1.8+
- **Gradle:** 7.0+

### Manifest Features
- Deep link intent-filter
- Widget receiver registrations
- APPWIDGET_UPDATE action
- Widget provider metadata

## 📊 Task Data Format

```json
{
  "tasks": [
    {"id": "1", "title": "Buy milk", "completed": false},
    {"id": "2", "title": "Finish report", "completed": true}
  ]
}
```

**Fields:**
- `id` (string) - Unique identifier
- `title` (string) - Task description
- `completed` (boolean) - Task status

## ⚙️ WorkManager Background Task

### Callback Function
```dart
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    final service = WidgetUpdateService();
    await service.updateAllWidgets();
    return Future.value(true);
  });
}
```

### Schedule
```dart
Workmanager().registerPeriodicTask(
  'widget-update-task',
  'widgetUpdate',
  frequency: const Duration(minutes: 15),
);
```

## 🐛 Debugging Tips

### View Background Logs
```bash
adb logcat | grep workmanager
```

### Test Deep Links
```bash
adb shell am start -W -a android.intent.action.VIEW \
  -d "widgetboard://weather" com.example.widgetboard
```

### Check Widget Update Service Logs
- Look for print statements in `widget_update_service.dart`
- Monitor API calls to Open-Meteo
- Verify SharedPreferences updates

## ✅ Verification Checklist

Before submission ensure:
- [x] APK builds without errors
- [x] All widget layout files present
- [x] Widget provider classes defined
- [x] Deep linking configured
- [x] WorkManager initialized with 15-minute frequency
- [x] Weather API endpoint correct
- [x] Task JSON file valid
- [x] README.md included
- [x] No hardcoded API keys or secrets
- [x] All required dependencies in pubspec.yaml

## 📦 APK Information

- **Filename:** app-release.apk
- **Size:** 44.1 MB (displayed), 46.28 MB (actual)
- **Location:** `build/app/outputs/flutter-apk/`
- **Built:** Release mode
- **Unsigned:** (Use jarsigner or apksigner if needed)

## 🚀 Quick Start

```bash
# Navigate to project
cd c:\Users\RAKESH\Downloads\GPP\Android-Home-Screen\widgetboard

# Install dependencies
flutter pub get

# Run app
flutter run

# Build release APK
flutter build apk --release

# Find APK
ls build/app/outputs/flutter-apk/app-release.apk
```

## 📚 Documentation Files

1. **README.md** - Main documentation (418 lines)
2. **REQUIREMENTS_VERIFICATION.txt** - Requirement checklist
3. **PROJECT_COMPLETION_SUMMARY.md** - Detailed summary
4. **This File** - Quick reference guide

## 🔒 Security Notes

- No API keys in code
- No hardcoded credentials
- No sensitive data in repository
- Safe error handling with fallbacks
- Network timeout protection (10 seconds)

## 💡 Tips & Tricks

### Initial Widget Setup
1. Install APK on device
2. Open app and verify it runs
3. Long-press home screen
4. Select "Widgets"
5. Find "WidgetBoard" app
6. Select weather or task widget
7. Tap widget to test deep linking

### Monitor Updates
- Check logcat: `adb logcat | grep WidgetBoard`
- Look for HomeWidget update calls
- Verify SharedPreferences writes

### Dark Mode Support
- Widgets use system colors (holo_blue_light, holo_green_light)
- Layouts adjust automatically on dark mode

## 🤝 Support Resources

- **Flutter Docs:** https://flutter.dev/docs
- **Android Widgets:** https://developer.android.com/guide/topics/appwidgets
- **WorkManager:** https://pub.dev/packages/workmanager
- **home_widget:** https://pub.dev/packages/home_widget

---

**Last Updated:** February 20, 2026
**Status:** Production Ready ✅
