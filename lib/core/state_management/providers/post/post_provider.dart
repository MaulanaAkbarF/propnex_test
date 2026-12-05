import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../constant_values/constant_enum.dart';
import '../../../models/post_model/post_data.dart';
import '../../../services/http_services/endpoints/post/post_services.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';

class PostProvider extends ChangeNotifier {
  ProviderState _state = ProviderState.LOADING;
  ProviderState _stateDetail = ProviderState.LOADING;
  List<PostData> _postsDashboard = [];
  List<PostData> _posts = [];
  final Map<int, PostData> _createdPosts = {};
  final Map<int, PostData> _updatedPosts = {};
  final Set<int> _deletedPostIds = {};
  Timer? _debounce;
  String _searchQuery = '';
  Key _tabBarKey = UniqueKey();
  DateTime _currentDate = DateTime.now();

  ProviderState get state => _state;
  ProviderState get stateDetail => _stateDetail;
  List<PostData> get postsDashboard => _postsDashboard;
  List<PostData> get posts => _posts;
  Timer? get debounce => _debounce;
  String get searchQuery => _searchQuery;
  Key get tabBarKey => _tabBarKey;
  DateTime get currentDate => _currentDate;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> loadPosts(BuildContext context, {String? search, bool? refresh}) async {
    if (refresh == true){
      _state = ProviderState.LOADING;
      notifyListeners();
    }
    try {
      final result = await PostServiceHttp(context).getPosts(1, search: search);
      _posts = _applyLocalChanges(result, search: search);
      if (_postsDashboard.isEmpty || search == null || search.trim().isEmpty) _postsDashboard = _applyLocalChanges(result);
      _state = _posts.isNotEmpty ? ProviderState.SUCCESS : ProviderState.EMPTY;
    } catch (e, s) {
      clog('Gagal memuat daftar postingan: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      _state = ProviderState.FAILED;
    }
    notifyListeners();
  }

  Future<List<PostData>> getPostsPage(BuildContext context, int page, {String? search}) async {
    try {
      final result = await PostServiceHttp(context).getPosts(page, search: search);
      return _applyLocalChanges(result, search: search, includeCreated: page == 1);
    } catch (e, s) {
      clog('Gagal memuat halaman postingan: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return [];
    }
  }

  Future<PostData?> createPost(BuildContext context, {required int userId, required String title, required String body}) async {
    try {
      final post = await PostServiceHttp(context).createPost(userId: userId, title: title, body: body);
      if (post == null) return null;
      final id = _isPostIdUsed(post.id) ? _nextPostId() : post.id;
      final createdPost = post.copyWith(id: id, userId: userId, title: title, body: body);
      _createdPosts[id] = createdPost;
      _posts = _applyLocalChanges(_posts);
      _postsDashboard = _applyLocalChanges(_postsDashboard);
      _state = ProviderState.SUCCESS;
      resetTabs();
      return createdPost;
    } catch (e, s) {
      clog('Gagal membuat postingan: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return null;
    }
  }

  Future<PostData?> updatePost(BuildContext context, PostData post) async {
    try {
      final result = await PostServiceHttp(context).updatePost(post);
      if (result == null) return null;
      final updatedPost = post.copyWith(title: result.title, body: result.body);
      if (_createdPosts.containsKey(post.id)) {
        _createdPosts[post.id] = updatedPost;
      } else {
        _updatedPosts[post.id] = updatedPost;
      }
      _posts = _applyLocalChanges(_posts);
      _postsDashboard = _applyLocalChanges(_postsDashboard);
      resetTabs();
      return updatedPost;
    } catch (e, s) {
      clog('Gagal memperbarui postingan: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return null;
    }
  }

  Future<bool> deletePost(BuildContext context, int id) async {
    try {
      final result = await PostServiceHttp(context).deletePost(id);
      if (!result) return false;
      _createdPosts.remove(id);
      _updatedPosts.remove(id);
      _deletedPostIds.add(id);
      _posts = _applyLocalChanges(_posts);
      _postsDashboard = _applyLocalChanges(_postsDashboard);
      _state = _posts.isEmpty ? ProviderState.EMPTY : ProviderState.SUCCESS;
      resetTabs();
      return true;
    } catch (e, s) {
      clog('Gagal menghapus postingan: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  bool _isPostIdUsed(int id) => _posts.any((post) => post.id == id)
      || _postsDashboard.any((post) => post.id == id)
      || _createdPosts.containsKey(id)
      || _updatedPosts.containsKey(id)
      || _deletedPostIds.contains(id);

  int _nextPostId() {
    final ids = [
      ..._posts.map((post) => post.id),
      ..._postsDashboard.map((post) => post.id),
      ..._createdPosts.keys,
      ..._updatedPosts.keys,
    ];
    return (ids.isEmpty ? 0 : ids.reduce((a, b) => a > b ? a : b)) + 1;
  }

  List<PostData> _applyLocalChanges(List<PostData> posts, {String? search, bool includeCreated = true}) {
    final mergedPosts = <int, PostData>{};
    if (includeCreated) {
      for (final post in _createdPosts.values) {
        if (!_deletedPostIds.contains(post.id)) mergedPosts[post.id] = _updatedPosts[post.id] ?? post;
      }
      for (final post in _updatedPosts.values) {
        if (!_deletedPostIds.contains(post.id)) mergedPosts[post.id] = post;
      }
    }
    for (final post in posts) {
      if (_deletedPostIds.contains(post.id)) continue;
      mergedPosts[post.id] = _updatedPosts[post.id] ?? _createdPosts[post.id] ?? post;
    }
    final query = search?.trim().toLowerCase() ?? '';
    return mergedPosts.values.where((post) => query.isEmpty || post.title.toLowerCase().contains(query) || post.body.toLowerCase().contains(query)).toList();
  }

  Future<void> onSearchChanged(BuildContext context, String value, int initialIndex) async {
    _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: 500), () async {
      _searchQuery = value;
      await loadPosts(context, search: value);
      resetTabs(context: context, initialIndex: initialIndex);
    });
  }

  Future<void> resetSearch(BuildContext context, int initialIndex) async {
    _searchQuery = '';
    notifyListeners();
    await loadPosts(context, search: "");
    resetTabs(context: context, initialIndex: initialIndex);
  }

  void resetTabs({BuildContext? context, int initialIndex = 0}){
    _tabBarKey = UniqueKey();
    notifyListeners();
  }

  static PostProvider? read(BuildContext context) => !context.mounted ? null : context.read();
  static PostProvider? watch(BuildContext context) => !context.mounted ? null : context.read();
}
