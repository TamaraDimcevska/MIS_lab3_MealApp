import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class MealsByCategoryScreen extends StatefulWidget {
  static const routeName = '/meals-by-category';

  const MealsByCategoryScreen({super.key});

  @override
  State<MealsByCategoryScreen> createState() => _MealsByCategoryScreenState();
}

class _MealsByCategoryScreenState extends State<MealsByCategoryScreen> {
  String _category = '';
  late Future<List<Meal>> _futureMeals;
  List<Meal> _all = [];
  List<Meal> _display = [];
  final TextEditingController _searchCtl = TextEditingController();
  bool _isSearching = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)!.settings.arguments;
    if (arg is String) {
      _category = arg;
      _loadMeals();
    }
  }

  void _loadMeals() {
    _futureMeals = ApiService.fetchMealsByCategory(_category);
    _futureMeals.then((list) {
      setState(() {
        _all = list;
        _display = list;
      });
    }).catchError((e) {});
  }

  void _onSearchChanged(String q) async {
    final query = q.trim();
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _display = _all;
      });
    } else {
      setState(() {
        _isSearching = true;
      });
      try {
        final results =
            await ApiService.searchMealsInCategory(query, _category);
        setState(() {
          _display = results;
        });
      } catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error while searching: $e')));
      } finally {
        setState(() {
          _isSearching = false;
        });
      }
    }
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
        backgroundColor: Colors.deepOrange[50],
        elevation: 0,
        shadowColor: Colors.transparent,
        title: Text(
          '$_category',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.brown,
            shadows: [
              Shadow(
                offset: Offset(1, 1),
                blurRadius: 3,
                color: Colors.black26,
              ),
            ],
          ),
        ),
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
      body: FutureBuilder<List<Meal>>(
        future: _futureMeals,
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting && _all.isEmpty) {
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
                    hintText: 'Search meals in this category',
                    hintStyle: const TextStyle(fontSize: 13.9),
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderSide: const BorderSide(
                        color: Colors.brown,
                        width: 5,
                      ),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 7, horizontal: 20),
                  ),
                ),
              ),
              if (_isSearching) const LinearProgressIndicator(),
              Expanded(
                child: _display.isEmpty
                    ? const Center(child: Text('No results found'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.78,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _display.length,
                        itemBuilder: (ctx, i) {
                          final meal = _display[i];
                          return MealCard(
                            meal: meal,
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                MealDetailScreen.routeName,
                                arguments: meal.id,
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