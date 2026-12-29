import 'dart:convert';
import 'package:flutter/material.dart';
import '../application/profil_controller.dart';

class AvatarProfil extends StatelessWidget {
  const AvatarProfil({super.key, required this.profil, this.radius = 22});

  final Profil profil;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final foto = profil.foto;
    return CircleAvatar(
      radius: radius,
      backgroundImage: foto == null ? null : MemoryImage(base64Decode(foto)),
      child: foto != null
          ? null
          : profil.nama.isEmpty
              ? Icon(Icons.person, size: radius)
              : Text(profil.nama[0].toUpperCase()),
    );
  }
}
