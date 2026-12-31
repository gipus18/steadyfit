class DaySummary {
  const DaySummary({this.targetDasar = 1800, this.dimakan = 660, this.langkah = 6500,
    this.protein = 28, this.karbo = 92, this.lemak = 19, 
    this.modeSibuk = false, this.olahraga = 0});

  final int targetDasar, dimakan, langkah;
  final double protein, karbo, lemak;
  final bool modeSibuk;
  final int olahraga; // di luar aktivitas yang sudah terhitung sebagai langkah

  /// Aturan sementara: 40 kkal per 1.000 langkah di atas 4.000, maksimal 300.
  int get bonusLangkah => ((langkah - 4000) * 0.04).clamp(0, 300).round();
  int get target => targetDasar + bonusLangkah + olahraga;
  int get sisa => target - dimakan;

  DaySummary copyWith({int? dimakan, double? protein, double? karbo, double? lemak, bool? modeSibuk, int? olahraga, int? targetDasar, int? langkah}) => DaySummary(
        targetDasar: targetDasar ?? this.targetDasar, langkah: langkah ?? this.langkah,
        dimakan: dimakan ?? this.dimakan, protein: protein ?? this.protein, karbo: karbo ?? this.karbo,
        lemak: lemak ?? this.lemak, modeSibuk: modeSibuk ?? this.modeSibuk, olahraga: olahraga ?? this.olahraga,
      );
}
