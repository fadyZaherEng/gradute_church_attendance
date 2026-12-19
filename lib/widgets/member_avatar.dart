import 'dart:io';

import 'package:flutter/material.dart';

import '../models/member.dart';
import '../theme/app_theme.dart';

class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.member,
    this.radius = 22,
    this.iconSize,
  });

  final Member member;
  final double radius;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final isStudent = member.type == MemberType.universityStudent;
    final bgColor = isStudent ? AppColors.emeraldSoft : AppColors.amberSoft;
    final fgColor = isStudent ? AppColors.emerald : AppColors.amber;

    final path = member.photoPath;
    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return CircleAvatar(
          radius: radius,
          backgroundColor: bgColor,
          backgroundImage: FileImage(file),
        );
      }
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: bgColor,
      child: Icon(
        isStudent ? Icons.school_rounded : Icons.work_rounded,
        color: fgColor,
        size: iconSize ?? radius,
      ),
    );
  }
}
