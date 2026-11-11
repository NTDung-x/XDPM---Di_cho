enum MealType {
  breakfast('Bữa sáng'),
  lunch('Bữa trưa'),
  dinner('Bữa tối');

  const MealType(this.label);

  final String label;

  String get title => label;
}
