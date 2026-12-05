import 'package:boilerplate_2026/core/models/post_model/post_data.dart';
import 'package:boilerplate_2026/core/services/http_services/global_url.dart';
import 'package:boilerplate_2026/core/services/http_services/http_connection.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../../constant_values/constant_enum.dart';
import '../../../../utilities/functions/add_logs_func.dart';
import '../../../../utilities/functions/logger_func.dart';

class PostServiceHttp extends HttpConnection {
  PostServiceHttp(BuildContext super.context);

  /// Fungsi untuk mengambil data list dari semua order
  Future<List<PostData>> getPosts(int page, {int? limit, String? search, bool? showErrorBottomSheet}) async {
    try {
      final query = search?.trim() ?? '';
      Response? resp = await dioRequest(
        DioMethod.get,
        "${ApiService.getEndpoint()}/posts", params: {
          "_page": page.toString(),
          if (limit != null) "_limit": limit.toString(),
          if (search != null) "q": Uri.encodeQueryComponent(query)
        },
        pure: true,
        showErrorBottomSheet: showErrorBottomSheet
      );
      if ((resp != null) && resp.statusCode! < 300) return resp.data.map<PostData>((item) => PostData.fromJson(item)).toList();
      return [];
    } catch (e, s) {
      clog('Gagal mengambil postingan: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return [];
    }
  }

  Future<PostData?> createPost({required int userId, required String title, required String body}) async {
    try {
      Response? resp = await dioRequest(
        DioMethod.post,
        "${ApiService.getEndpoint()}/posts",
        body: {'userId': userId, 'title': title, 'body': body},
        pure: true,
      );
      if ((resp != null) && resp.statusCode! < 300 && resp.data is Map) return PostData.fromJson(Map<String, dynamic>.from(resp.data));
      return null;
    } catch (e, s) {
      clog('Gagal membuat postingan: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return null;
    }
  }

  Future<PostData?> updatePost(PostData post) async {
    try {
      Response? resp = await dioRequest(
        DioMethod.put,
        "${ApiService.getEndpoint()}/posts/${post.id}",
        body: {'userId': post.userId, 'title': post.title, 'body': post.body},
        pure: true,
      );
      if ((resp != null) && resp.statusCode! < 300 && resp.data is Map) return PostData.fromJson(Map<String, dynamic>.from(resp.data));
      return null;
    } catch (e, s) {
      clog('Gagal memperbarui postingan: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return null;
    }
  }

  Future<bool> deletePost(int id) async {
    try {
      Response? resp = await dioRequest(
        DioMethod.delete,
        "${ApiService.getEndpoint()}/posts/$id",
        pure: true,
      );
      return (resp != null) && resp.statusCode! < 300;
    } catch (e, s) {
      clog('Gagal menghapus postingan: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }
}
