import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  final http.Client _client;

  MealApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Category>> fetchCategories() async {
    final uri = Uri.parse('$_baseUrl/categories.php');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List categoriesJson = data['categories'] ?? [];
      return categoriesJson.map((e) => Category.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final uri = Uri.parse('$_baseUrl/filter.php?c=$category');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List mealsJson = data['meals'] ?? [];
      return mealsJson.map((e) => Meal.fromSimpleJson(e)).toList();
    } else {
      throw Exception('Failed to load meals');
    }
  }

  Future<List<Meal>> searchMealsByName(String query) async {
    final uri = Uri.parse('$_baseUrl/search.php?s=$query');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List? mealsJson = data['meals'];
      if (mealsJson == null) return [];
      return mealsJson.map((e) => Meal.fromDetailJson(e)).toList();
    } else {
      throw Exception('Failed to search meals');
    }
  }

  Future<Meal> fetchMealDetail(String id) async {
    final uri = Uri.parse('$_baseUrl/lookup.php?i=$id');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List mealsJson = data['meals'] ?? [];
      if (mealsJson.isEmpty) throw Exception('Meal not found');
      return Meal.fromDetailJson(mealsJson.first);
    } else {
      throw Exception('Failed to load meal detail');
    }
  }

  Future<Meal> fetchRandomMeal() async {
    final uri = Uri.parse('$_baseUrl/random.php');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List mealsJson = data['meals'] ?? [];
      if (mealsJson.isEmpty) throw Exception('No random meal found');
      return Meal.fromDetailJson(mealsJson.first);
    } else {
      throw Exception('Failed to load random meal');
    }
  }
}
