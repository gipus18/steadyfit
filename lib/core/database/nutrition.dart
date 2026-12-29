import 'food_item.dart';

enum Porsi { kecil(0.7), sedang(1), besar(1.4);
  const Porsi(this.faktor);
  final double faktor;
}

typedef Gizi = ({double gram, double kkal, double protein, double lemak, double karbo});

Gizi hitungGram(FoodItem f, double gram) {
  final x = gram / 100;
  return (gram: gram, kkal: f.energiKkal * x, protein: f.proteinG * x, lemak: f.lemakG * x, karbo: f.karbohidratG * x);
}

Gizi hitungPorsi(FoodItem f, Porsi p, {double jumlah = 1}) => hitungGram(f, f.porsiGram * p.faktor * jumlah);

/// Berat beli (dengan kulit/tulang) menjadi berat yang dimakan.
double gramDimakan(FoodItem f, double beratKotor) => beratKotor * f.bdd / 100;

/// 225 g nasi -> "1½ centong".
String porsiPraktis(FoodItem f, double gram) {
  final half = (gram / f.porsiGram * 2).round().clamp(1, 1000);
  final whole = half ~/ 2;
  final label = half.isEven ? '$whole' : '${whole == 0 ? '' : whole}½';
  return '$label ${f.porsiNama}';
}
