/// Nilai per 1 porsi (perkiraan). praktis = bisa dibeli jadi atau masak di bawah 10 menit.
class Menu {
  const Menu(this.slot, this.nama, this.kkal, this.p, this.k, this.l, {this.praktis = false, this.tag = const {}});

  final int slot; // 0 sarapan, 1 siang, 2 malam, 3 camilan
  final String nama;
  final double kkal, p, k, l;
  final bool praktis;
  final Set<String> tag;
}

const slotNama = ['Sarapan', 'Makan siang', 'Makan malam', 'Camilan'];
const slotPorsi = [0.25, 0.35, 0.30, 0.10];
const pantangan = ['Telur', 'Ikan', 'Daging merah', 'Kacang'];

const menuList = [
  Menu(0, 'Roti gandum, telur rebus, pisang', 320, 14, 45, 10, praktis: true, tag: {'Telur'}),
  Menu(0, 'Oat, susu, pepaya', 300, 11, 48, 7, praktis: true),
  Menu(0, 'Lontong sayur dan tahu', 380, 12, 55, 13, praktis: true, tag: {'Kacang'}),
  Menu(0, 'Nasi merah, orak-arik telur, tumis bayam', 370, 15, 42, 15, tag: {'Telur'}),
  Menu(1, 'Nasi, ayam bakar, lalapan, sayur asem', 500, 34, 58, 13, praktis: true),
  Menu(1, 'Gado-gado, setengah porsi lontong', 480, 18, 48, 24, praktis: true, tag: {'Kacang'}),
  Menu(1, 'Nasi, pepes ikan, tumis kangkung', 470, 28, 55, 14, praktis: true, tag: {'Ikan'}),
  Menu(1, 'Nasi, rendang, daun singkong', 560, 27, 60, 23, praktis: true, tag: {'Daging merah'}),
  Menu(1, 'Nasi merah, tempe tahu bacem, sayur bening', 450, 20, 62, 13, tag: {'Kacang'}),
  Menu(2, 'Soto ayam bening, nasi setengah, sayur', 380, 24, 40, 12, praktis: true),
  Menu(2, 'Sop ayam sayuran dan kentang', 350, 25, 34, 12),
  Menu(2, 'Ikan bakar, nasi setengah, lalapan', 390, 30, 36, 13, praktis: true, tag: {'Ikan'}),
  Menu(2, 'Capcay tahu, nasi setengah', 360, 15, 46, 13, praktis: true, tag: {'Kacang'}),
  Menu(3, 'Pepaya potong', 90, 1, 22, 0, praktis: true),
  Menu(3, 'Pisang', 110, 1, 28, 0, praktis: true),
  Menu(3, 'Yogurt tawar', 120, 7, 10, 5, praktis: true),
  Menu(3, 'Kacang rebus segenggam', 160, 7, 9, 12, praktis: true, tag: {'Kacang'}),
];
