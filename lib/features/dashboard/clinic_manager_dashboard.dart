import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../authentication/auth_provider.dart';

class ClinicManagerDashboard extends ConsumerWidget {
  const ClinicManagerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text('Clinic Manager - ${user?.branchName ?? ''}'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => ref.read(authProvider.notifier).logout())],
      ),
      body: const Center(child: Text('Clinic Manager Dashboard\n(Coming next)')),
    );
  }
}
