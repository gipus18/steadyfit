/// 1240 -> "1.240" (format Indonesia).
String ribuan(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

const hariSingkat = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const bulanSingkat = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

/// "Sel, 29 Des 2026"
String tanggalSingkat(DateTime d) => '${hariSingkat[d.weekday - 1]}, ${d.day} ${bulanSingkat[d.month - 1]} ${d.year}';
