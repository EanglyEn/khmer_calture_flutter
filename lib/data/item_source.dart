// The app's items come from the Khmer Culture API (khmer_calture_backend). The app has no copy
// of its own: without the API it shows a "couldn't load" screen with a retry button.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'models.dart';

/// Set with `flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080`. Release builds,
/// such as the website, need it: they have no default.
const _definedApiUrl = String.fromEnvironment('API_BASE_URL');

/// How long to wait for the API before showing the "couldn't load" screen.
const apiTimeout = Duration(seconds: 5);

/// The API's address: API_BASE_URL if set, otherwise the API on this computer in debug builds
/// (10.0.2.2 is this computer as seen from the Android emulator); null in release builds.
String? apiBaseUrl() {
  if (_definedApiUrl.isNotEmpty) return _definedApiUrl;
  if (!kDebugMode) return null;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:8080';
  return 'http://localhost:8080';
}

/// A Dio set up for the Khmer Culture API at [baseUrl].
Dio apiClient(String baseUrl) => Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: apiTimeout,
      receiveTimeout: apiTimeout,
      // Parsed by [parseItems].
      responseType: ResponseType.plain,
    ));

/// Thrown when the items can't be loaded from the API.
class ItemsUnavailable implements Exception {
  const ItemsUnavailable(this.reason);
  final String reason;

  @override
  String toString() => 'Items unavailable: $reason';
}

/// Reads all items from the API. Throws [ItemsUnavailable] when no API is set up, it can't be
/// reached, or its answer has no items. Pass [dio] to use your own client (tests use a fake one).
Future<List<CulturalItem>> loadItems({Dio? dio, String? baseUrl}) async {
  final url = baseUrl ?? apiBaseUrl();
  if (url == null) throw const ItemsUnavailable('no API_BASE_URL set for this build');
  final client = dio ?? apiClient(url);
  try {
    final response = await client.get<String>('$url/api/v1/items').timeout(apiTimeout * 2);
    final items = parseItems(response.data ?? '');
    if (items.isEmpty) throw const ItemsUnavailable('the API sent no items');
    return items;
  } on ItemsUnavailable {
    rethrow;
  } catch (e) {
    throw ItemsUnavailable('$url: $e');
  } finally {
    if (dio == null) client.close();
  }
}

List<CulturalItem> parseItems(String json) =>
    [for (final j in jsonDecode(json) as List) CulturalItem.fromJson(j as Map<String, dynamic>)];
