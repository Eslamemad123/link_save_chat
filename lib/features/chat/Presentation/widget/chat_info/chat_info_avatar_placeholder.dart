import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatInfoAvatarPlaceholder extends StatelessWidget {
  const ChatInfoAvatarPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return CircleAvatar(
      radius: 46.r,
      backgroundColor: colorScheme.primaryContainer,
      child: Icon(
        Icons.code_rounded,
        size: 44.r,
        color: colorScheme.onPrimaryContainer,
      ),
    );
  }
}

