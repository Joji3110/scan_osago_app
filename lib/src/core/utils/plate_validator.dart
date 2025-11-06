bool isValidKyrgyzPlate(String plate) {
  final regex = RegExp(r'^\d{2}KG\d{3}[A-Z]{3}$');
  return regex.hasMatch(plate);
}