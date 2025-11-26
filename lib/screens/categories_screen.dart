import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/category.dart';
import '../widgets/category_card.dart';
import 'meals_by_category_screen.dart';
import 'meal_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<Category>> _futureCategories;
  List<Category> _all = [];
  List<Category> _filtered = [];
  final TextEditingController _searchCtl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _futureCategories = ApiService.fetchCategories();
    _futureCategories.then((list) {
      setState(() {
        _all = list;
        _filtered = list;
      });
    }).catchError((e) {});
  }

  void _onSearchChanged(String q) {
    final query = q.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filtered = _all;
      } else {
        _filtered =
            _all.where((c) => c.name.toLowerCase().contains(query)).toList();
      }
    });
  }

  void _openRandom() async {
    try {
      final meal = await ApiService.fetchRandomMeal();
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        MealDetailScreen.routeName,
        arguments: meal.id,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Meal Categories',
          style: TextStyle(
            color: Colors.brown,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            shadows: [
              Shadow(
                offset: Offset(1, 1),
                blurRadius: 3,
                color: Colors.black26,
              ),
            ],
          ),
        ),
        backgroundColor: Colors.deepOrange[50],
        elevation: 0,
        shadowColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.restaurant,
              color: Colors.brown,
            ),
            tooltip: 'Random recipe',
            onPressed: _openRandom,
          )
        ],
      ),
      body: FutureBuilder<List<Category>>(
        future: _futureCategories,
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                    top: 8.0, right: 10.0, left: 10.0, bottom: 4),
                child: TextField(
                  controller: _searchCtl,
                  onChanged: _onSearchChanged,
                  decoration: const InputDecoration(
                    hintText: 'Search categories',
                    hintStyle: TextStyle(fontSize: 14),
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.brown,
                        width: 10,
                      ),
                    ),
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 7, horizontal: 20),
                  ),
                ),
              ),
              Expanded(
                child: _filtered.isEmpty
                    ? const Center(child: Text('No results found.'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 0.78,
                        ),
                        itemCount: _filtered.length,
                        itemBuilder: (ctx, i) {
                          final cat = _filtered[i];
                          return CategoryCard(
                            category: cat,
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                MealsByCategoryScreen.routeName,
                                arguments: cat.name,
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}