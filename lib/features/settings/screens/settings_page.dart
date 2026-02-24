import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/core/database/database_service.dart';
import 'package:lumina_book/features/library/providers/library_provider.dart';
import 'package:lumina_book/features/library/services/scanner_service.dart';
import 'package:lumina_book/features/settings/providers/settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(32),
        children: [
          Text(
            'Library Folders',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.add_to_photos),
              title: const Text('Add Library Folder'),
              subtitle: const Text('Scan a local folder for EPUB files'),
              onTap: () async {
                String? selectedDirectory = await FilePicker.platform.getDirectoryPath();
                if (selectedDirectory != null && context.mounted) {
                  await ref.read(scannerServiceProvider.notifier).registerPath(selectedDirectory);
                  if (context.mounted) {
                    ref.read(libraryProvider.notifier).refresh();
                  }
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Consumer(
            builder: (context, ref, child) {
              final pathsAsync = ref.watch(libraryPathsProvider);
              return pathsAsync.when(
                data: (paths) {
                  if (paths.isEmpty) return const SizedBox.shrink();
                  return Column(
                    children: paths.map<Widget>((lp) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.folder),
                        title: Text(lp.path),
                        subtitle: lp.lastScanned != null 
                          ? Text('Last scanned: ${lp.lastScanned.toString().split('.')[0]}')
                          : const Text('Never scanned'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () async {
                            await ref.read(scannerServiceProvider.notifier).removePath(lp.id);
                            ref.invalidate(libraryPathsProvider);
                            ref.invalidate(libraryProvider);
                          },
                        ),
                      ),
                    )).toList(),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Text('Error loading paths: $err'),
              );
            },
          ),
          const SizedBox(height: 32),
          Text(
            'Appearance',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Application Theme Mode'),
                  const SizedBox(height: 16),
                  Center(
                    child: Consumer(
                      builder: (context, ref, child) {
                        final settingsAsync = ref.watch(settingsProvider);
                        final currentMode = settingsAsync.valueOrNull?.themeMode ?? ThemeMode.system;

                        return SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.system,
                              label: Text('System'),
                              icon: Icon(Icons.brightness_auto),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              label: Text('Light'),
                              icon: Icon(Icons.light_mode),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode),
                            ),
                          ],
                          selected: {currentMode},
                          onSelectionChanged: (Set<ThemeMode> newSelection) {
                            ref.read(settingsProvider.notifier).setThemeMode(newSelection.first);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Data Management',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Reset Database', style: TextStyle(color: Colors.red)),
              subtitle: const Text('Remove all books and library folders'),
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Reset Database?'),
                    content: const Text('This will remove all added books and library folders. This action cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                );

                if (confirm == true && context.mounted) {
                  await ref.read(databaseServiceProvider.notifier).clearAllData();
                  
                  ref.invalidate(libraryProvider);
                  ref.invalidate(libraryPathsProvider);
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Database has been reset')),
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
