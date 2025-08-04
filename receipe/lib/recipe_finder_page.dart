import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class RecipeFinderPage extends StatefulWidget {
  const RecipeFinderPage({super.key});

  @override
  State<RecipeFinderPage> createState() => _RecipeFinderPageState();
}

class _RecipeFinderPageState extends State<RecipeFinderPage> with SingleTickerProviderStateMixin {
  final _ingredients = <String>[];
  String _selectedCategory = 'Main Course';
  final _ingredientController = TextEditingController();
  List<Map<String, dynamic>> _recipes = [];
  bool _isLoading = false;

  final List<String> _categories = [
    'Main Course',
    'Side Dish',
    'Dessert',
    'Appetizer',
    'Salad',
    'Soup',
    'Breakfast',
    'Beverage',
  ];

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _ingredientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        title: AnimatedTextKit(
          animatedTexts: [
            TypewriterAnimatedText(
              'Recipe Finder',
              speed: const Duration(milliseconds: 200),
            ),
          ],
          totalRepeatCount: 1,
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.2),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Category Dropdown with enhanced design
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Theme.of(context).colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    borderRadius: BorderRadius.circular(12),
                    items: _categories.map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedCategory = newValue!;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Ingredient Input with animation
              AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) => Transform.scale(
                  scale: _scaleAnimation.value,
                  child: child,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ingredientController,
                        decoration: InputDecoration(
                          labelText: 'Add Ingredient',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Theme.of(context).colorScheme.surface,
                        ),
                        onSubmitted: (_) => _addIngredient(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add),
                        color: Theme.of(context).colorScheme.onPrimary,
                        onPressed: _addIngredient,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Ingredients List with animation
              AnimationLimiter(
                child: Wrap(
                  spacing: 8,
                  children: AnimationConfiguration.toStaggeredList(
                    duration: const Duration(milliseconds: 375),
                    childAnimationBuilder: (widget) => SlideAnimation(
                      horizontalOffset: 50.0,
                      child: FadeInAnimation(
                        child: widget,
                      ),
                    ),
                    children: _ingredients.map((ingredient) => Chip(
                      label: Text(ingredient),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        setState(() {
                          _ingredients.remove(ingredient);
                        });
                      },
                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
                    )).toList(),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Search Button with animation
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: _isLoading ? 50 : double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _searchRecipes,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_isLoading ? 25 : 12),
                    ),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Find Recipes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Results with animation
              Expanded(
                child: AnimationLimiter(
                  child: ListView.builder(
                    itemCount: _recipes.length,
                    itemBuilder: (context, index) {
                      final recipe = _recipes[index];
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 375),
                        child: SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(8),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: recipe['image'] != null
                                    ? Hero(
                                        tag: 'recipe-${recipe['id']}',
                                        child: Image.network(
                                          recipe['image'],
                                          width: 80,
                                          height: 80,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Container(
                                        width: 80,
                                        height: 80,
                                        color: Theme.of(context).colorScheme.primaryContainer,
                                        child: Icon(Icons.food_bank,
                                          color: Theme.of(context).colorScheme.primary,
                                        ),
                                      ),
                                ),
                                title: Text(
                                  recipe['title'],
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  'Used ingredients: ${recipe['usedIngredientCount']}',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.secondary,
                                  ),
                                ),
                                onTap: () => _showRecipeDetails(recipe),
                              ),
                              color: Theme.of(context).colorScheme.surface,
                              shadowColor: Theme.of(context).shadowColor.withOpacity(0.1),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _searchRecipes() async {
    if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one ingredient')),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final apiKey = 'f899d9225d7745e7ab3ea0f7be01ff75';
      // Join ingredients with comma for API request
      final ingredients = _ingredients.join(',+');
      
      // Using findByIngredients endpoint which specifically searches by available ingredients
      final response = await http.get(Uri.parse(
        'https://api.spoonacular.com/recipes/findByIngredients'
        '?apiKey=$apiKey'
        '&ingredients=$ingredients'
        '&number=10'
        '&ranking=2' // 2 means maximize used ingredients
        '&ignorePantry=true' // Ignore common ingredients like salt, oil etc.
      ));

      if (response.statusCode == 200) {
        setState(() {
          _recipes = List<Map<String, dynamic>>.from(json.decode(response.body));
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load recipes');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showRecipeDetails(Map<String, dynamic> recipe) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Fetch detailed recipe information
      final apiKey = 'f899d9225d7745e7ab3ea0f7be01ff75';
      final response = await http.get(Uri.parse(
        'https://api.spoonacular.com/recipes/${recipe['id']}/information'
        '?apiKey=$apiKey'
      ));

      if (!context.mounted) return;
      Navigator.pop(context); // Remove loading dialog

      if (response.statusCode == 200) {
        final detailedRecipe = json.decode(response.body);
        
        showDialog(
          context: context,
          builder: (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      if (recipe['image'] != null)
                        Hero(
                          tag: 'recipe-${recipe['id']}',
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                            child: Image.network(
                              recipe['image'],
                              width: double.infinity,
                              height: 200,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          icon: const Icon(Icons.close),
                          color: Colors.white,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe['title'],
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Recipe Info Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildInfoChip(
                              Icons.timer,
                              '${detailedRecipe['readyInMinutes']} min',
                              'Cooking Time',
                            ),
                            _buildInfoChip(
                              Icons.people,
                              '${detailedRecipe['servings']} servings',
                              'Servings',
                            ),
                            _buildInfoChip(
                              Icons.local_fire_department,
                              '${detailedRecipe['calories']} cal',
                              'Calories',
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Ingredients Section
                        _buildSection(
                          'Ingredients Needed',
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: detailedRecipe['extendedIngredients'].length,
                            itemBuilder: (context, index) {
                              final ingredient = detailedRecipe['extendedIngredients'][index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    const Icon(Icons.fiber_manual_record, size: 8),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${ingredient['amount']} ${ingredient['unit']} ${ingredient['name']}',
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Instructions Section
                        _buildSection(
                          'Cooking Instructions',
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: detailedRecipe['analyzedInstructions'][0]['steps'].length,
                            itemBuilder: (context, index) {
                              final step = detailedRecipe['analyzedInstructions'][0]['steps'][index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${index + 1}',
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.onPrimary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        step['step'],
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        
                        // Additional Info
                        if (detailedRecipe['vegetarian'] || 
                            detailedRecipe['vegan'] || 
                            detailedRecipe['glutenFree'])
                          _buildSection(
                            'Dietary Information',
                            Wrap(
                              spacing: 8,
                              children: [
                                if (detailedRecipe['vegetarian'])
                                  _buildDietaryChip('Vegetarian'),
                                if (detailedRecipe['vegan'])
                                  _buildDietaryChip('Vegan'),
                                if (detailedRecipe['glutenFree'])
                                  _buildDietaryChip('Gluten Free'),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context); // Remove loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading recipe details: ${e.toString()}')),
      );
    }
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        content,
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String value, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildDietaryChip(String label) {
    return Chip(
      label: Text(label),
      backgroundColor: Colors.green.withOpacity(0.1),
      labelStyle: const TextStyle(
        color: Colors.green,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  void _addIngredient() {
    if (_ingredientController.text.isNotEmpty) {
      _animationController.forward().then((_) {
        _animationController.reverse();
      });
      setState(() {
        _ingredients.add(_ingredientController.text);
        _ingredientController.clear();
      });
    }
  }
} 