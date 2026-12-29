/// (label, satuan)
const ukuranList = [
  ('Berat', 'kg'), ('Lingkar perut', 'cm'), ('Pinggang', 'cm'), ('Pinggul', 'cm'), ('Dada', 'cm'),
  ('Paha', 'cm'), ('Lengan atas', 'cm'), ('Betis', 'cm'), ('Leher', 'cm'),
];

class Catatan {
  const Catatan(this.tanggal, this.nilai);
  final DateTime tanggal;
  final Map<String, double> nilai; // hanya yang diisi
}
