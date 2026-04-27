import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../settings_drawer.dart';
import 'redeem_screen.dart';
import 'scan_screen.dart';

class ClientHomeScreen extends StatelessWidget {
  const ClientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => state.setActiveRole(null),
        ),
        title: const Text('Cliente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => showAppSettings(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Escanear cupón',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'El canje solo es con el código QR del negocio. Si quieres una franquicia de referencia (opcional), configúrala en Ajustes.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (state.clientFranchiseeId != null) ...[
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: Icon(Icons.place_outlined, color: Theme.of(context).colorScheme.secondary),
                  title: Text(
                    state.clientFranchiseeName.isNotEmpty
                        ? state.clientFranchiseeName
                        : 'Franquicia #${state.clientFranchiseeId}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  subtitle: const Text('Referencia (Ajustes). El cupón lo define el QR.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showAppSettings(context),
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => showAppSettings(context),
                icon: const Icon(Icons.tune_rounded, size: 20),
                label: const Text('Franquicia preferida en Ajustes (opcional)'),
              ),
            ],
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () async {
                final payload = await Navigator.of(context).push<String>(
                  MaterialPageRoute(builder: (_) => const ScanScreen()),
                );
                if (!context.mounted || payload == null || payload.isEmpty) return;
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => RedeemScreen(scannedPayload: payload),
                  ),
                );
              },
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: const Text('Escanear código QR del cupón'),
            ),
          ],
        ),
      ),
    );
  }
}
