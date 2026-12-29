import 'dart:convert';
import 'package:image_picker/image_picker.dart';

/// Foto dikecilkan agar muat di penyimpanan browser.
Future<String?> pilihFoto([double sisi = 400]) async {
  final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: sisi, maxHeight: sisi, imageQuality: 80);
  return x == null ? null : base64Encode(await x.readAsBytes());
}
