import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import 'template_models.dart';

class TemplateRepository {
  TemplateRepository(this._api);

  final ApiClient _api;

  Future<TemplateListResponse> list({
    TemplateCategory? category,
    String? ownerId,
    bool includeInactive = false,
  }) async {
    final query = <String, dynamic>{
      if (category != null) 'category': category.wire,
      if (ownerId != null) 'ownerId': ownerId,
      if (includeInactive) 'includeInactive': true,
    };
    final json = await _api.getJson('/api/templates', query: query);
    return TemplateListResponse.fromJson(json);
  }

  Future<TemplateResponse> create({
    required TemplateCategory category,
    required String title,
    required String description,
    required int defaultPrice,
  }) async {
    final json = await _api.postWrite('/api/templates', {
      'category': category.wire,
      'title': title,
      'description': description,
      'defaultPrice': defaultPrice,
    });
    return TemplateResponse.fromJson(json);
  }

  Future<TemplateResponse> update(
    String id, {
    TemplateCategory? category,
    String? title,
    String? description,
    int? defaultPrice,
  }) async {
    final body = <String, dynamic>{
      if (category != null) 'category': category.wire,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (defaultPrice != null) 'defaultPrice': defaultPrice,
    };
    final json = await _api.patchWrite('/api/templates/$id', body);
    return TemplateResponse.fromJson(json);
  }

  Future<TemplateResponse> deactivate(String id) async {
    final json = await _api.deleteWrite('/api/templates/$id');
    return TemplateResponse.fromJson(json);
  }
}

final templateRepositoryProvider = Provider<TemplateRepository>(
  (ref) => TemplateRepository(ref.watch(apiClientProvider)),
);