import 'dart:convert';
import 'package:home_widget/home_widget.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'location_service.dart';

class WidgetUpdateService {
  static const String _weatherKey = 'temperature';
  static const String _taskCountKey = 'pending_task_count';
  static const String _locationNameKey = 'weather_location_name';
  
  final LocationService _locationService = LocationService();

  /// Get current weather data from SharedPreferences
  Future<Map<String, String?>> getWeatherData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'temperature': prefs.getString(_weatherKey),
      'location': prefs.getString(_locationNameKey),
    };
  }

  /// Fetch weather data from Open-Meteo API using user's location
  Future<void> updateWeatherWidget() async {
    try {
      // Get user's location or default
      final location = await _locationService.getWeatherLocation();
      final latitude = location['latitude'];
      final longitude = location['longitude'];
      final locationName = location['name'] as String;
      
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current_weather=true',
      );
      
      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
        onTimeout: () => http.Response('Timeout', 408),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final temp = data['current_weather']['temperature'];
        final temperature = '$temp°C';
        
        // Save to SharedPreferences (works on all platforms)
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_weatherKey, temperature);
        await prefs.setString(_locationNameKey, locationName);
        
        // On non-web platforms, also update the native widget
        if (!kIsWeb) {
          await HomeWidget.saveWidgetData<String>(_weatherKey, temperature);
          await HomeWidget.updateWidget(
            name: 'WeatherWidgetProvider',
            iOSName: 'WeatherWidgetProvider',
          );
        }
      } else {
        // Save error state
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_weatherKey, 'Error');
      }
    } catch (e) {
      print('Error updating weather widget: $e');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_weatherKey, 'N/A');
    }
  }

  /// Update weather for a specific location
  Future<void> updateWeatherForLocation(double lat, double lon, String name) async {
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current_weather=true',
      );
      
      final response = await http.get(uri).timeout(
        const Duration(seconds: 10),
        onTimeout: () => http.Response('Timeout', 408),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final temp = data['current_weather']['temperature'];
        final temperature = '$temp°C';
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_weatherKey, temperature);
        await prefs.setString(_locationNameKey, name);
        
        if (!kIsWeb) {
          await HomeWidget.saveWidgetData<String>(_weatherKey, temperature);
          await HomeWidget.updateWidget(
            name: 'WeatherWidgetProvider',
            iOSName: 'WeatherWidgetProvider',
          );
        }
      }
    } catch (e) {
      print('Error updating weather for location: $e');
    }
  }

  /// Load local task data and update the task counter widget
  Future<void> updateTaskWidget() async {
    try {
      // First try to get from SharedPreferences (user's saved data)
      final prefs = await SharedPreferences.getInstance();
      final savedTasks = prefs.getString('saved_tasks');
      
      int pendingCount = 0;
      
      if (savedTasks != null && savedTasks.isNotEmpty) {
        final List<dynamic> taskList = json.decode(savedTasks);
        pendingCount = taskList
            .whereType<Map<String, dynamic>>()
            .where((task) => task['completed'] != true)
            .length;
      } else {
        // Load tasks from assets
        final taskJsonString = await rootBundle.loadString('assets/tasks.json');
        final taskData = json.decode(taskJsonString) as Map<String, dynamic>;
        
        // Count pending tasks (completed = false)
        final tasks = taskData['tasks'] as List<dynamic>;
        pendingCount = tasks
            .whereType<Map<String, dynamic>>()
            .where((task) => task['completed'] != true)
            .length;
      }

      // Save to SharedPreferences (works on all platforms)
      await prefs.setInt(_taskCountKey, pendingCount);
      
      // On non-web platforms, also update the native widget
      if (!kIsWeb) {
        await HomeWidget.saveWidgetData<int>(_taskCountKey, pendingCount);
        await HomeWidget.updateWidget(
          name: 'TaskWidgetProvider',
          iOSName: 'TaskWidgetProvider',
        );
      }
    } catch (e) {
      print('Error updating task widget: $e');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_taskCountKey, 0);
    }
  }

  /// Update all widgets
  Future<void> updateAllWidgets() async {
    try {
      await Future.wait([
        updateWeatherWidget(),
        updateTaskWidget(),
      ]);
    } catch (e) {
      print('Error updating all widgets: $e');
    }
  }

  /// Get the current pending task count
  static Future<int> getPendingTaskCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTasks = prefs.getString('saved_tasks');
      
      if (savedTasks != null && savedTasks.isNotEmpty) {
        final List<dynamic> taskList = json.decode(savedTasks);
        return taskList
            .whereType<Map<String, dynamic>>()
            .where((task) => task['completed'] != true)
            .length;
      }
      
      final taskJsonString = await rootBundle.loadString('assets/tasks.json');
      final taskData = json.decode(taskJsonString) as Map<String, dynamic>;
      final tasks = taskData['tasks'] as List<dynamic>;
      
      return tasks
          .whereType<Map<String, dynamic>>()
          .where((task) => task['completed'] != true)
          .length;
    } catch (e) {
      print('Error getting pending task count: $e');
      return 0;
    }
  }

  /// Get all tasks
  static Future<List<Map<String, dynamic>>> getAllTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTasks = prefs.getString('saved_tasks');
      
      if (savedTasks != null && savedTasks.isNotEmpty) {
        final List<dynamic> taskList = json.decode(savedTasks);
        return taskList.whereType<Map<String, dynamic>>().toList();
      }
      
      final taskJsonString = await rootBundle.loadString('assets/tasks.json');
      final taskData = json.decode(taskJsonString) as Map<String, dynamic>;
      final tasks = taskData['tasks'] as List<dynamic>;
      
      return tasks.whereType<Map<String, dynamic>>().toList();
    } catch (e) {
      print('Error getting all tasks: $e');
      return [];
    }
  }
}
