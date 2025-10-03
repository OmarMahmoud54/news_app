import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/news_article.dart';

class NewsProvider with ChangeNotifier {
  List<NewsArticle> _articles = [];
  bool _isLoading = false;
  String? _error;

  List<NewsArticle> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get error => _error;

  static const String _apiKey = 'ebe1e490d99c4850bb412603d4ef1cee';
  static const String _baseUrl = 'https://newsapi.org/v2';

  Future<void> fetchTopHeadlines() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final String url =
          '$_baseUrl/top-headlines?apiKey=$_apiKey&country=us&category=general';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final NewsResponse newsResponse = NewsResponse.fromJson(data);

        _articles = newsResponse.articles;
        _error = null;
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        _error = errorData['message'] ?? 'Failed to fetch news';
        _articles = [];
      }
    } catch (e) {
      _error = 'Network error: ${e.toString()}';
      _articles = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchNews(String query) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final String url =
          '$_baseUrl/everything?apiKey=$_apiKey&q=${Uri.encodeComponent(query)}';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final NewsResponse newsResponse = NewsResponse.fromJson(data);

        _articles = newsResponse.articles;
        _error = null;
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        _error = errorData['message'] ?? 'Failed to search news';
        _articles = [];
      }
    } catch (e) {
      _error = 'Network error: ${e.toString()}';
      _articles = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearArticles() {
    _articles = [];
    _error = null;
    notifyListeners();
  }
}
