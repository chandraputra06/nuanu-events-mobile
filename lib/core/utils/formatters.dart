/// 150000 -> "Rp 150.000", 0 -> "Gratis".
String formatRupiah(int amount) {
  if (amount == 0) return 'Gratis';
  final digits = amount.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+$)'),
        (_) => '.',
      );
  return 'Rp $digits';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Contoh: "31 Des 2026, 18.00".
String formatEventDate(DateTime? date) {
  if (date == null) return 'Belum dijadwalkan';
  String pad(int n) => n.toString().padLeft(2, '0');
  return '${date.day} ${_months[date.month - 1]} ${date.year}, '
      '${pad(date.hour)}.${pad(date.minute)}';
}