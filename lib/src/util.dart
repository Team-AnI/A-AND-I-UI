/// Joins non-empty class names.
String cls(List<String?> names) => names.where((n) => n != null && n.isNotEmpty).join(' ');
