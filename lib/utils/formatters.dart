import 'package:intl/intl.dart';

String rupiah(int value) =>
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
        .format(value);

String tanggal(DateTime d) => DateFormat('d MMM y', 'id_ID').format(d);