extension IsEmptyOrNullExxt on String? {
  bool get isEmptyOrNull {
    return this.toString().trim() == "null" || this.toString().trim() == "";
  }
}