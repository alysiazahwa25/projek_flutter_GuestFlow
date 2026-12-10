import 'package:intl/intl.dart';

final RegExp _phoneRegex = RegExp(r'^08[1-9][0-9]{6,11}$');

/// "+62 812-1100-2211" / "6281211002211" → "081211002211"
String normalizePhone(String input) {
  var s = input.replaceAll(RegExp(r'[\s\-\.\(\)]'), '');
  if (s.startsWith('+62')) {
    s = '0${s.substring(3)}';
  } else if (s.startsWith('62')) {
    s = '0${s.substring(2)}';
  }
  return s;
}

bool isValidPhone(String input) => _phoneRegex.hasMatch(normalizePhone(input));

String hm(DateTime? d) => d == null ? '-' : DateFormat('HH.mm').format(d);
