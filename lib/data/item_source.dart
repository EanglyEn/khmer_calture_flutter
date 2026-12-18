import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:khmer_calture/core/config/app_config.dart';

import 'package:khmer_calture/data/models.dart';

const apiTimeout = Duration(seconds: 5);

Dio apiClient(String baseUrl) => Dio(
  BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: apiTimeout,
    receiveTimeout: apiTimeout,
    responseType: ResponseType.plain,
  ),
);

class ItemsUnavailable implements Exception {
  const ItemsUnavailable(this.reason);

  final String reason;

  @override
  String toString() => 'Items unavailable: $reason';
}

Future<List<CulturalItem>> loadItems({Dio? dio, String? baseUrl}) async {
  final url = baseUrl ?? AppConfig.apiBaseUrl;
  if (url == null) throw const ItemsUnavailable('API_BASE_URL is empty in config/prod.json');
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

List<CulturalItem> parseItems(String json) => [
  for (final j in jsonDecode(json) as List) CulturalItem.fromJson(j as Map<String, dynamic>),
];
