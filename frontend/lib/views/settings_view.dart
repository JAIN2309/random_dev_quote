import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/quote_viewmodel.dart';
import '../theme/app_theme.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<QuoteViewModel>();
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = viewModel.isDarkMode;

    final String formattedTime =
        '${viewModel.notificationHour.toString().padLeft(2, '0')}:${viewModel.notificationMinute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & CLI Setup'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          key: const ValueKey('settings_container'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Notification Configuration Card
              _buildSectionTitle(context, 'Daily Quote Notification'),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Enable Daily Push Notification'),
                        subtitle: const Text(
                            'Receive a developer quote of the day at a scheduled time'),
                        value: viewModel.notificationsEnabled,
                        onChanged: (val) {
                          viewModel.setNotificationsEnabled(val);
                        },
                        activeColor: colorScheme.primary,
                        secondary: Icon(
                          Icons.notifications_active_rounded,
                          color: viewModel.notificationsEnabled
                              ? colorScheme.primary
                              : Colors.grey,
                        ),
                      ),
                      if (viewModel.notificationsEnabled) ...[
                        const Divider(),
                        ListTile(
                          title: const Text('Schedule Time'),
                          subtitle: Text(
                              'Currently scheduled for $formattedTime every morning'),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              formattedTime,
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          onTap: () async {
                            final TimeOfDay? pickedTime = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(
                                hour: viewModel.notificationHour,
                                minute: viewModel.notificationMinute,
                              ),
                            );

                            if (pickedTime != null) {
                              viewModel.updateNotificationTime(
                                pickedTime.hour,
                                pickedTime.minute,
                              );
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // CLI Setup showcase card
              _buildSectionTitle(context, 'Python CLI Package (PyPI)'),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.terminal, color: colorScheme.primary),
                          const SizedBox(width: 10),
                          Text(
                            'Run directly in your terminal!',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'You can install the Python CLI edition of this app directly from PyPI or local source using pip:',
                        style: TextStyle(height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.black26 : Colors.black.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark
                                ? AppTheme.darkSurfaceBorder
                                : AppTheme.lightSurfaceBorder,
                          ),
                        ),
                        child: const SelectableText(
                          'pip install random-dev-quote',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Run commands:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text('• Get a random quote:'),
                      _buildCommandBox('devquote', isDark),
                      const Text('• Get quote for specific day (1-365):'),
                      _buildCommandBox('devquote --day 256', isDark),
                      const Text('• Get quote filtered by category:'),
                      _buildCommandBox('devquote --category Debugging', isDark),
                      const Text('• Output raw JSON format:'),
                      _buildCommandBox('devquote --json', isDark),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // App Credits
              Center(
                child: Text(
                  'Version 1.0.0 • Developed with Flutter & Python',
                  style: TextStyle(
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.lightTextSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
      ),
    );
  }

  Widget _buildCommandBox(String command, bool isDark) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4, bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.black12 : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: SelectableText(
        command,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
        ),
      ),
    );
  }
}
