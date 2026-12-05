import 'package:flutter/material.dart';

import '../../../constant_values/constant_enum.dart';
import '../../../models/post_model/post_data.dart';
import '../../../services/http_services/endpoints/post/post_services.dart';
import 'package:provider/provider.dart';

class PostProvider extends ChangeNotifier {
  List<PostData> _posts = [];
  List<PostData> _searchResults = [];
  ProviderState _postsState = ProviderState.INITIAL;
  ProviderState _searchState = ProviderState.INITIAL;
  String? _postsError;
  String? _searchError;
  String _lastSearchQuery = '';
  int _postsRequestId = 0;
  int _searchRequestId = 0;

  List<PostData> get posts => _posts;
  List<PostData> get searchResults => _searchResults;
  ProviderState get postsState => _postsState;
  ProviderState get searchState => _searchState;
  String? get postsError => _postsError;
  String? get searchError => _searchError;

  static PostProvider? read(BuildContext context) => !context.mounted ? null : context.read();
  static PostProvider? watch(BuildContext context) => !context.mounted ? null : context.watch();

  Future<void> loadPosts(BuildContext context, {bool refresh = false}) async {
    if (!refresh && _postsState == ProviderState.SUCCESS) return;

    final requestId = ++_postsRequestId;
    _postsState = ProviderState.LOADING;
    _postsError = null;
    notifyListeners();

    try {
      final result = await PostServiceHttp(context).getPosts();
      if (requestId != _postsRequestId) return;
      _posts = result;
      _postsState = result.isEmpty ? ProviderState.EMPTY : ProviderState.SUCCESS;
    } catch (e) {
      if (requestId != _postsRequestId) return;
      _postsError = e.toString();
      _postsState = ProviderState.FAILED;
    }
    notifyListeners();
  }

  Future<void> searchPosts(BuildContext context, String query, {bool refresh = false}) async {
    final searchQuery = query.trim();
    if (searchQuery.isEmpty) {
      clearSearch();
      return;
    }

    if (!refresh && _searchState == ProviderState.SUCCESS && _lastSearchQuery == searchQuery) return;

    final requestId = ++_searchRequestId;
    _searchState = ProviderState.LOADING;
    _searchError = null;
    notifyListeners();

    try {
      final result = await PostServiceHttp(context).getPosts(search: searchQuery);
      if (requestId != _searchRequestId) return;
      _searchResults = result;
      _lastSearchQuery = searchQuery;
      _searchState = result.isEmpty ? ProviderState.EMPTY : ProviderState.SUCCESS;
    } catch (e) {
      if (requestId != _searchRequestId) return;
      _searchError = e.toString();
      _searchState = ProviderState.FAILED;
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchRequestId++;
    _searchResults = [];
    _searchError = null;
    _lastSearchQuery = '';
    _searchState = ProviderState.INITIAL;
    notifyListeners();
  }
}
