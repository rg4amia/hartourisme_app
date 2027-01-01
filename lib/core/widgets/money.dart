import 'package:intl/intl.dart';

/// Montants entiers en francs CFA : 45 000 F CFA.
String money(int amount) =>
    '${NumberFormat.decimalPattern('fr').format(amount)} F CFA';
