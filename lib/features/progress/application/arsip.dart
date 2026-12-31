import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Catatan per tanggal ("2026-12-30"), tidak dihapus saat ganti hari.
final arsipProvider = NotifierProvider<ArsipController, Map<String, Map<String, dynamic>>>(ArsipController.new);

class ArsipController extends Notifier<Map<String, Map<String, dynamic>>> {
  @override
  Map<String, Map<String, dynamic>> build() => const {};

  void pulihkan(Map<String, Map<String, dynamic>> v) => state = v;
  void isi(String tanggal, String kunci, Object? nilai) =>
      state = {...state, tanggal: {...?state[tanggal], kunci: nilai}};
}
