// Ceny. Trzymamy je w groszach, żeby suma była dokładna.

// Największa cena: miliard złotych.
const maxMoneyGrosze = 100000000000;

// Tekst na grosze: „79,99” -> 7999. Zły tekst = null.
int? parseMoneyGrosze(String value) {
  // Usuń spacje, zamień przecinek na kropkę.
  final normalized = value
      .trim()
      .replaceAll(RegExp(r'[\s\u00a0]'), '')
      .replaceAll(',', '.');
  // Tylko cyfry i najwyżej 2 miejsca po kropce.
  if (!RegExp(r'^\d{1,10}(?:\.\d{1,2})?$').hasMatch(normalized)) return null;
  // Osobno złote i grosze.
  final parts = normalized.split('.');
  final whole = int.tryParse(parts[0]);
  if (whole == null) return null;
  // „5” po kropce to 50 groszy.
  final fraction = parts.length == 1 ? 0 : int.parse(parts[1].padRight(2, '0'));
  // Złote * 100 + grosze.
  final result = whole * 100 + fraction;
  return result <= maxMoneyGrosze ? result : null;
}

// Grosze na tekst do pola: 7999 -> „79,99”.
String moneyInput(int? grosze) {
  if (grosze == null) return '';
  return '${grosze ~/ 100},${(grosze % 100).toString().padLeft(2, '0')}';
}

// Grosze na ładny tekst: 123456 -> „1 234,56 zł”.
String formatPln(int grosze) {
  if (grosze < 0) throw ArgumentError.value(grosze);
  // Same złote.
  final whole = (grosze ~/ 100).toString();
  // Spacja co 3 cyfry.
  final spaced = whole.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]} ',
  );
  // Dodaj grosze i „zł”.
  return '$spaced,${(grosze % 100).toString().padLeft(2, '0')} zł';
}
