import 'package:flutter/cupertino.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/test_series_model.dart';

class TestSeriesProvider with ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Category> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _supabase
          .from("categories")
          .select('id, name, description, topics:topics(count), questions:topics(questions(count))');

      if (response != null && response is List) {
        _categories = [];

        for (var category in response) {
          final topicsCount = (category['topics'] as List?)?.firstOrNull?['count'] ?? 0;

          // ✅ Better way: Separate function में logic
          final questionsCount = _calculateQuestionsCount(category['questions']);

          _categories.add(Category(
            id: category['id']?.toString() ?? '',
            name: category['name']?.toString() ?? '',
            description: category['description']?.toString() ?? '',
            topics: topicsCount is int ? topicsCount : 0,
            questions: questionsCount,
          ));
        }
      }
    } catch (error) {
      _errorMessage = 'Error fetching categories: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Helper function for better code organization
  int _calculateQuestionsCount(dynamic questionsData) {
    int count = 0;
    final questionsList = questionsData as List?;

    if (questionsList != null) {
      for (var topic in questionsList) {
        final topicQuestions = (topic['questions'] as List?)?.firstOrNull?['count'] ?? 0;
        count += topicQuestions is int ? topicQuestions : 0;
      }
    }

    return count;
  }
}