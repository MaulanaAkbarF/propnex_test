import 'package:boilerplate_2026/core/models/post_model/post_data.dart';
import 'package:boilerplate_2026/core/services/http_services/global_url.dart';
import 'package:boilerplate_2026/core/services/http_services/http_connection.dart';
import 'package:flutter/material.dart';

import '../../../../constant_values/constant_enum.dart';

class PostServiceHttp extends HttpConnection {
  PostServiceHttp(BuildContext super.context);

  /// Fungsi untuk mengambil data list dari semua order
  Future<List<PostData>> getPosts({String? search, bool? showErrorBottomSheet}) async {
    final query = search?.trim() ?? '';
    ApiResponse? resp = await dioRequest(DioMethod.get, "${ApiService.getEndpoint()}/posts${query.isNotEmpty ? '?q=${Uri.encodeQueryComponent(query)}' : ''}", showErrorBottomSheet: showErrorBottomSheet);
    if ((resp != null) && resp.success) return resp.data["data"].map<PostData>((item) => PostData.fromJson(item)).toList();
    return [];
  }
}
