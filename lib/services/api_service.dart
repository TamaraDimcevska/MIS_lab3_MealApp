import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class ApiService {
  static const String base = 'https://www.themealdb.com/api/json/v1/1';

  static Future<List<Category>> fetchCategories() async {
    final url = Uri.parse('$base/categories.php');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final j = json.decode(resp.body);
      final List categories = j['categories'] ?? [];
      return categories.map((c) => Category.fromJson(c)).toList();
    } else {
      throw Exception('Error while loading categories.');
    }
  }

  static Future<List<Meal>> fetchMealsByCategory(String category) async {
    final url =
        Uri.parse('$base/filter.php?c=${Uri.encodeComponent(category)}');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final j = json.decode(resp.body);
      final List meals = j['meals'] ?? [];
      return meals.map((m) => Meal.fromJson(m)).toList();
    } else {
      throw Exception('Error while loading meals.');
    }
  }

  static Future<List<MealDetail>> searchMeals(String query) async {
    final url = Uri.parse('$base/search.php?s=${Uri.encodeComponent(query)}');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final j = json.decode(resp.body);
      final List? meals = j['meals'];
      if (meals == null) return [];
      return meals.map((m) => MealDetail.fromJson(m)).toList();
    } else {
      throw Exception('Error while searching.');
    }
  }

  static Future<List<Meal>> searchMealsInCategory(
      String query, String category) async {
    final results = await searchMeals(query);
    final filtered = results
        .where((m) => m.category.toLowerCase() == category.toLowerCase())
        .toList();
    return filtered
        .map((d) => Meal(id: d.id, name: d.name, thumbnail: d.thumbnail))
        .toList();
  }

  static Future<MealDetail> fetchMealById(String id) async {
    final url = Uri.parse('$base/lookup.php?i=$id');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final j = json.decode(resp.body);
      final List? meals = j['meals'];
      if (meals == null || meals.isEmpty) {
        throw Exception('The recipe is not found.');
      }
      return MealDetail.fromJson(meals[0]);
    } else {
      throw Exception('Error while loading recipe.');
    }
  }

  static Future<MealDetail> fetchRandomMeal() async {
    final url = Uri.parse('$base/random.php');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final j = json.decode(resp.body);
      final List meals = j['meals'] ?? [];
      return MealDetail.fromJson(meals[0]);
    } else {
      throw Exception('Error while loading random recipe.');
    }
  }
}