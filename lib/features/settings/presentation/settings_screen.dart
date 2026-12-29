
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/theme_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<ThemeController>(
        builder: (context, themeController, child) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Appearance',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Personalize your study planner with your favorite colors.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),

              _buildThemeOption(
                context,
                title: 'Blue Theme',
                subtitle: 'Default blue appearance',
                color: const Color(0xFF315CFF),
                theme: AppThemeOption.blue,
                selectedTheme: themeController.selectedTheme,
                controller: themeController,
              ),

              const SizedBox(height: 14),

              _buildThemeOption(
                context,
                title: 'Green Theme',
                subtitle: 'Fresh green appearance',
                color: const Color(0xFF16A34A),
                theme: AppThemeOption.green,
                selectedTheme: themeController.selectedTheme,
                controller: themeController,
              ),

              const SizedBox(height: 14),

              _buildThemeOption(
                context,
                title: 'Red Theme',
                subtitle: 'Bold red appearance',
                color: const Color(0xFFDC2626),
                theme: AppThemeOption.red,
                selectedTheme: themeController.selectedTheme,
                controller: themeController,
              ),

              const SizedBox(height: 28),

              Card(
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.palette_outlined,
                        size: 28,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Theme Preference',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Your selected theme is saved automatically.',
                              style: TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildThemeOption(
      BuildContext context, {
        required String title,
        required String subtitle,
        required Color color,
        required AppThemeOption theme,
        required AppThemeOption selectedTheme,
        required ThemeController controller,
      }) {
    final isSelected = selectedTheme == theme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected
              ? color
              : Theme.of(context).dividerColor,
          width: isSelected ? 1.5 : 0.7,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: CircleAvatar(
          backgroundColor: color,
          radius: 22,
          child: const Icon(
            Icons.palette,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: isSelected
            ? Icon(
          Icons.check_circle,
          color: color,
          size: 26,
        )
            : const Icon(Icons.circle_outlined),
        onTap: () async {
          if (isSelected) return;

          await controller.changeTheme(theme);

          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$title applied successfully!'),
              duration: const Duration(seconds: 1),
            ),
          );
        },
      ),
    );
  }
}
