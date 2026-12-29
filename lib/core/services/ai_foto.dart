import 'dart:convert';
import 'package:http/http.dart' as http;
import '../database/food_item.dart';
import 'pilih_foto.dart';

/// null = batal memilih foto. Melempar pesan (String) bila gagal.
Future<List<FoodItem>?> kenaliFoto(String url, String kode) async {
  final foto = await pilihFoto(1024);
  if (foto == null) return null;
  final r = await http.post(Uri.parse(url), headers: {'content-type': 'application/json', 'x-kode': kode},
      body: jsonEncode({'image': foto}));
  if (r.statusCode == 401) throw 'Kode akses salah.';
  if (r.statusCode == 429) throw 'Kuota gratis habis, coba lagi nanti.';
  if (r.statusCode != 200) throw 'Server AI bermasalah (${r.statusCode}).';
  final items = (jsonDecode(utf8.decode(r.bodyBytes))['item'] as List?) ?? [];
  if (items.isEmpty) throw 'Makanan tidak terdeteksi.';
  final awal = DateTime.now().millisecondsSinceEpoch;
  return [
    for (final (i, x) in items.indexed) _jadi(awal + i, x as Map<String, dynamic>),
  ];
}

FoodItem _jadi(int id, Map<String, dynamic> x) {
  double n(String k) => (x[k] as num?)?.toDouble() ?? 0;
  final gram = n('gram') > 0 ? n('gram') : 100.0;
  final per100 = 100 / gram;
  return FoodItem(id: id, nama: '${x['nama']}', kategori: 'AI', tipe: 'olahan', caraMasak: '${x['cara_masak'] ?? '-'}',
      energiKkal: n('kkal') * per100, proteinG: n('protein') * per100, lemakG: n('lemak') * per100,
      karbohidratG: n('karbo') * per100, porsiNama: '${x['porsi_nama'] ?? 'porsi'}', porsiGram: gram);
}
