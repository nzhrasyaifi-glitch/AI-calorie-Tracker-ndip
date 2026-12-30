
class FoodItemModel {
  final String id;
  final String name;
  final String portion;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String mealCategory; // 'Sarapan', 'Makan Siang', 'Makan Malam', 'Camilan'
  final String time;
  final bool isAiDetected;

  const FoodItemModel({
    required this.id,
    required this.name,
    required this.portion,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.mealCategory,
    required this.time,
    this.isAiDetected = false,
  });
}