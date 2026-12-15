import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../authentication/auth_provider.dart';

class ReceptionDashboard extends ConsumerWidget {
  const ReceptionDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reception Dashboard'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => ref.read(authProvider.notifier).logout())],
      ),
      body: const Center(child: Text('Reception Dashboard\n(Coming next)')),
    );
  }
}
