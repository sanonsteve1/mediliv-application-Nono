import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';

/// Avatar du compte : photo enregistrée, sinon initiales.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.photo,
    this.radius = 20,
    this.fontSize = 13,
  });

  final String initials;
  final String? photo;
  final double radius;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final image = avatarImage(photo);
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primaryLight,
      backgroundImage: image,
      child: image == null
          ? Text(
              initials,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                fontSize: fontSize,
              ),
            )
          : null,
    );
  }
}

ImageProvider? avatarImage(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  if (raw.startsWith('data:image')) {
    final comma = raw.indexOf(',');
    if (comma < 0) return null;
    try {
      return MemoryImage(base64Decode(raw.substring(comma + 1)));
    } catch (_) {
      return null;
    }
  }
  if (raw.startsWith('http')) return NetworkImage(raw);
  try {
    return MemoryImage(base64Decode(raw));
  } catch (_) {
    return null;
  }
}
