/// Mengubah nilai quantity JSON menjadi bilangan bulat positif.
int? parsePositiveQuantity(Object? raw) {
  final quantity = raw is int ? raw : int.tryParse(raw?.toString() ?? '');
  if (quantity == null || quantity <= 0) return null;
  return quantity;
}
