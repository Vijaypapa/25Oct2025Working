import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';

class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(isDarkModeProvider);

    return IconButton(
      icon: Icon(
        isDarkMode ? Icons.light_mode : Icons.dark_mode,
        color: isDarkMode ? Colors.amber : Colors.grey[700],
      ),
      onPressed: () {
        final currentMode = ref.read(themeModeProvider);
        final newMode = currentMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
        ref.read(themeModeProvider.notifier).state = newMode;

        print('🔄 Theme toggled to: ${newMode == ThemeMode.dark ? 'DARK' : 'LIGHT'}');
      },
    );
  }
}