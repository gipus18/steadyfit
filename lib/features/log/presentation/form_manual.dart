import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';

/// Dipakai untuk input manual dan edit. Hasil null = batal.
Future<(String, int)?> formManual(BuildContext context, {String judul = 'Tulis manual', String nama = '', int? kkal}) =>
    showModalBottomSheet<(String, int)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FormManual(judul: judul, nama: nama, kkal: kkal),
    );

class _FormManual extends StatefulWidget {
  const _FormManual({required this.judul, required this.nama, this.kkal});
  final String judul, nama;
  final int? kkal;

  @override
  State<_FormManual> createState() => _FormManualState();
}

class _FormManualState extends State<_FormManual> {
  final _kunci = GlobalKey<FormState>();
  late var _nama = widget.nama;
  late var _kkal = widget.kkal?.toString() ?? '';

  void _simpan() {
    if (_kunci.currentState!.validate()) Navigator.pop(context, (_nama.trim(), int.parse(_kkal.trim())));
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
        child: Form(
          key: _kunci,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(widget.judul, style: Theme.of(context).textTheme.titleLarge),
            TextFormField(
              initialValue: _nama,
              decoration: const InputDecoration(labelText: 'Nama'),
              onChanged: (v) => _nama = v,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Isi namanya dulu' : null,
            ),
            TextFormField(
              initialValue: _kkal,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Kalori', suffixText: 'kkal'),
              onChanged: (v) => _kkal = v,
              onFieldSubmitted: (_) => _simpan(),
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                return n == null || n < 1 || n > 5000 ? 'Isi angka 1 sampai 5000' : null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Simpan', onPressed: _simpan),
          ]),
        ),
      );
}
