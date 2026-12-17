import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/animated_search_bar.dart';
import '../cubit/home_cubit.dart';

class HomeHeaderSearchBar extends StatelessWidget {
  final ValueChanged<bool>? onToggle;
  final double? searchBoxWidth;

  const HomeHeaderSearchBar({super.key, this.onToggle, this.searchBoxWidth});

  @override
  Widget build(BuildContext context) {
    return AnimatedSearchBar(
      onSearchChanged: (query) => context.read<HomeCubit>().searchChats(query),
      onToggle: onToggle,
      searchBoxWidth: searchBoxWidth,
    );
  }
}
