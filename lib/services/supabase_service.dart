// services/supabase_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>> fetchCategory(String categoryId) async {
    final response = await _supabase
        .from('categories')
        .select()
        .eq('id', categoryId)
        .single();

    return response;
  }

  Future<List<dynamic>> fetchTopics(String categoryId) async {
    final response = await _supabase
        .from('topics')
        .select('''
          id,
          name,
          description,
          questions:questions(count)
        ''')
        .eq('category_id', categoryId);

    // Process the response to extract count
    final topicsWithCounts = response.map((topic) {
      final questionsData = topic['questions'] as List<dynamic>;
      final questionCount = questionsData.isNotEmpty ? questionsData[0]['count'] : 0;

      return {
        'id': topic['id'],
        'name': topic['name'],
        'description': topic['description'],
        'questions': questionCount,
      };
    }).toList();

    return topicsWithCounts;
  }
}