/// Kuruş tutarını "186.000 ₺" veya "1.234,50 ₺" biçiminde yazar (P-5.3).
///
/// Binlik ayraç nokta, ondalık ayraç virgüldür; kuruş kısmı 0 ise ondalık
/// yazılmaz. Sayı ile ₺ arasında bölünmez boşluk bulunur.
String formatMoney(int kurus) {
  final negative = kurus < 0;
  final abs = kurus.abs();
  final lira = (abs ~/ 100).toString();
  final buffer = StringBuffer();
  for (var i = 0; i < lira.length; i++) {
    if (i > 0 && (lira.length - i) % 3 == 0) buffer.write('.');
    buffer.write(lira[i]);
  }
  final rest = abs % 100;
  if (rest != 0) buffer.write(',${rest.toString().padLeft(2, '0')}');
  return '${negative ? '-' : ''}$buffer\u00A0₺';
}
