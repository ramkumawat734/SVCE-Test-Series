// providers/category_provider.dart
import 'package:flutter/foundation.dart';

import '../models/category_detail.dart';
import '../models/topic_model.dart';
import '../services/supabase_service.dart';


class CategoryProvider with ChangeNotifier {
   CategoryDetail? _categoryDetails;
  List<Topic> _topics = [];
  bool _loading = true;
  String? _error;

  CategoryDetail? get categoryDetails => _categoryDetails;
  List<Topic> get topics => _topics;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchCategoryAndTopics(String categoryId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      // Fetch category details
      final categoryData = await SupabaseService().fetchCategory(categoryId);
      _categoryDetails = CategoryDetail.fromJson(categoryData);

      // Fetch topics
      final topicsData = await SupabaseService().fetchTopics(categoryId);
      _topics = topicsData.map((topic) => Topic.fromJson(topic)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearData() {
    _categoryDetails = null;
    _topics = [];
    _loading = true;
    _error = null;
    notifyListeners();
  }
}