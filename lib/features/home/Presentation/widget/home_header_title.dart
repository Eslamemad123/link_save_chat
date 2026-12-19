import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';

import '../../../../core/utils/textStyles.dart';

class HomeHeaderTitle extends StatelessWidget {
  final bool isSearchOpen;

  const HomeHeaderTitle({super.key, required this.isSearchOpen});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: isSearchOpen,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isSearchOpen ? 0.0 : 1.0,
        child: Text(
          LocaleKeys.myLinksAndTasks.tr(),
          style: AppFontStyles.font24BoldTitle(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
