
String normalizeToken(String input) {
  return input.toLowerCase().trim();
}

List<String> normalizeList(Iterable<String> items) {
  return items.map(normalizeToken).toList();
}
