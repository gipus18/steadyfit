import 'text_utils.dart';

/// Nilai gizi per 100 g bagian yang dapat dimakan.
class FoodItem {
  const FoodItem({required this.id, this.kodeTkpi, required this.nama, this.namaLatin, required this.kategori,
    required this.tipe, this.caraMasak, this.bdd = 100, required this.energiKkal, required this.proteinG,
    required this.lemakG, required this.karbohidratG, this.seratG, this.airG, this.natriumMg, this.kaliumMg,
    this.kalsiumMg, this.besiMg, required this.porsiNama, required this.porsiGram, this.sumber = 'contoh',
    this.terverifikasi = false});

  final int id;
  final String nama, kategori, tipe, porsiNama, sumber;
  final String? kodeTkpi, namaLatin, caraMasak;
  final double bdd, energiKkal, proteinG, lemakG, karbohidratG, porsiGram;
  final double? seratG, airG, natriumMg, kaliumMg, kalsiumMg, besiMg;
  final bool terverifikasi;

  factory FoodItem.fromMap(Map<String, Object?> m) {
    double n(String k) => (m[k] as num).toDouble();
    double? o(String k) => (m[k] as num?)?.toDouble();
    return FoodItem(
      id: m['id'] as int, kodeTkpi: m['kode_tkpi'] as String?, nama: m['nama'] as String,
      namaLatin: m['nama_latin'] as String?, kategori: m['kategori'] as String, tipe: m['tipe'] as String,
      caraMasak: m['cara_masak'] as String?, bdd: o('bdd') ?? 100, energiKkal: n('energi_kkal'),
      proteinG: n('protein_g'), lemakG: n('lemak_g'), karbohidratG: n('karbohidrat_g'), seratG: o('serat_g'),
      airG: o('air_g'), natriumMg: o('natrium_mg'), kaliumMg: o('kalium_mg'), kalsiumMg: o('kalsium_mg'),
      besiMg: o('besi_mg'), porsiNama: m['porsi_nama'] as String, porsiGram: n('porsi_gram'),
      sumber: m['sumber'] as String? ?? 'contoh', terverifikasi: m['terverifikasi'] == 1,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id, 'kode_tkpi': kodeTkpi, 'nama': nama, 'nama_normalized': normalize(nama), 'nama_latin': namaLatin,
    'kategori': kategori, 'tipe': tipe, 'cara_masak': caraMasak, 'bdd': bdd, 'energi_kkal': energiKkal,
    'protein_g': proteinG, 'lemak_g': lemakG, 'karbohidrat_g': karbohidratG, 'serat_g': seratG, 'air_g': airG,
    'natrium_mg': natriumMg, 'kalium_mg': kaliumMg, 'kalsium_mg': kalsiumMg, 'besi_mg': besiMg,
    'porsi_nama': porsiNama, 'porsi_gram': porsiGram, 'sumber': sumber, 'terverifikasi': terverifikasi ? 1 : 0,
  };
}
