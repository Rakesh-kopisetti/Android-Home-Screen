import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:workmanager/workmanager.dart';
import 'services/widget_update_service.dart';
import 'providers/task_provider.dart';
import 'screens/home_screen.dart';
import 'screens/weather_details_screen.dart';
import 'screens/task_list_screen.dart';
import 'constants/app_theme.dart';

/// Callback dispatcher for WorkManager background tasks
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      final service = WidgetUpdateService();
      await service.updateAllWidgets();
      return Future.value(true);
    } catch (e) {
      print('Error in background task: $e');
      return Future.value(false);
    }
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize WorkManager for background tasks (only on non-web platforms)
  if (!kIsWeb) {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: true);
    await Workmanager().registerPeriodicTask(
      'widget-update-task',
      'widgetUpdate',
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: MaterialApp(
        title: 'WidgetBoard',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const HomeScreen(),
        onGenerateRoute: _handleDeepLink,
      ),
    );
  }

  Route<dynamic> _handleDeepLink(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? '');
    
    if (uri.scheme == 'widgetboard') {
      if (uri.host == 'weather') {
        return MaterialPageRoute(
          builder: (_) => const WeatherDetailsScreen(),
          settings: const RouteSettings(name: '/weather'),
        );
      } else if (uri.host == 'tasks') {
        return MaterialPageRoute(
          builder: (_) => const TaskListScreen(),
          settings: const RouteSettings(name: '/tasks'),
        );
      }
    }

    return MaterialPageRoute(
      builder: (_) => const HomeScreen(),
    );
  }
}

