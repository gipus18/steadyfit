const schema = [
  '''CREATE TABLE foods(
    id INTEGER PRIMARY KEY, kode_tkpi TEXT UNIQUE,
    nama TEXT NOT NULL, nama_normalized TEXT NOT NULL, nama_latin TEXT,
    kategori TEXT NOT NULL, tipe TEXT NOT NULL CHECK(tipe IN ('tunggal','olahan')),
    cara_masak TEXT, bdd REAL NOT NULL DEFAULT 100 CHECK(bdd > 0 AND bdd <= 100),
    energi_kkal REAL NOT NULL, protein_g REAL NOT NULL, lemak_g REAL NOT NULL, karbohidrat_g REAL NOT NULL,
    serat_g REAL, air_g REAL, natrium_mg REAL, kalium_mg REAL, kalsium_mg REAL, besi_mg REAL,
    porsi_nama TEXT NOT NULL, porsi_gram REAL NOT NULL CHECK(porsi_gram > 0),
    sumber TEXT NOT NULL, terverifikasi INTEGER NOT NULL DEFAULT 0)''',
  'CREATE INDEX idx_foods_nama ON foods(nama_normalized)',
  'CREATE INDEX idx_foods_kategori ON foods(kategori, nama_normalized)',
  'CREATE TABLE favorites(food_id INTEGER PRIMARY KEY REFERENCES foods(id), dipakai INTEGER NOT NULL DEFAULT 1)',
];
