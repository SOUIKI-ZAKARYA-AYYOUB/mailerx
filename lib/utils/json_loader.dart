import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// Loads and decodes a JSON file from the assets folder.
/// Returns: `List<dynamic>` if the root of the JSON is an array,
/// or `Map<String, dynamic>` if the root is an object.
Future<dynamic> loadJsonFile(String path) async {
  try {
    final String response = await rootBundle.loadString(path);
    final dynamic data = jsonDecode(response);
    return data;
  } catch (e) {
    throw Exception('Error loading JSON file at $path: $e');
  }
}
