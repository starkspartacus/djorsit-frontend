import 'package:intl/intl.dart';

/// Formatage monétaire F CFA (séparateur d'espace, sans décimales).
class Money {
  Money._();

  static final NumberFormat _fmt = NumberFormat.decimalPattern('fr_FR');

  static String cfa(num amount) => '${_fmt.format(amount)} F CFA';

  static String cfaShort(num amount) => '${_fmt.format(amount)} F';
}
