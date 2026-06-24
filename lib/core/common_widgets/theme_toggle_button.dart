import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/theme_cubit.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.light_mode, size: 20),
        Switch(
          value: isDark,
          onChanged: (value) {
            context.read<ThemeCubit>().toggleTheme(value);
          },
          activeColor: Colors.white,
          activeTrackColor: Colors.grey.shade700,
        ),
        const Icon(Icons.dark_mode, size: 20),
        const SizedBox(width: 8),
      ],
    );
  }
}
