import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../settings_drawer.dart';
import 'create_coupon_screen.dart';

class OwnerHomeScreen extends StatefulWidget {
  const OwnerHomeScreen({super.key});

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  bool _checking = false;
  String? _checkError;

  Future<void> _validateLocalFranchise() async {
    final state = context.read<AppState>();
    setState(() {
      _checking = true;
      _checkError = null;
    });
    try {
      final fid = state.ownerFranchiseeId;
      if (fid == null) {
        return;
      }
      final ok = state.franchisees.any((f) => f.id == fid);
      if (!ok) {
        await state.setOwnerFranchisee(null);
        if (mounted) {
          setState(() {
            _checkError = 'La franquicia elegida ya no está en la lista. Elígela de nuevo en Ajustes.';
          });
        }
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final hasFranchise = state.ownerFranchiseeId != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => state.setActiveRole(null),
        ),
        title: const Text('Negocio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Comprobar franquicia seleccionada',
            onPressed: _validateLocalFranchise,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Cerrar sesión del negocio',
            onPressed: () => context.read<AppState>().ownerLogout(),
          ),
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
              'Franquicia',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Las sucursales se crean en Ajustes. Elige cuál usar para los cupones allí.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            if (_checking)
              const LinearProgressIndicator()
            else if (_checkError != null)
              Text(_checkError!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13)),
            if (hasFranchise) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.store_mall_directory_rounded, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cupones para',
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            Text(
                              state.ownerFranchiseeName.isNotEmpty
                                  ? state.ownerFranchiseeName
                                  : 'Franquicia #${state.ownerFranchiseeId}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              OutlinedButton.icon(
                onPressed: () => showAppSettings(context),
                icon: const Icon(Icons.tune_rounded),
                label: const Text('Franquicias y preferencias en Ajustes'),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              'Esa franquicia quedará en el cupón y en el QR que escanee el cliente.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: !hasFranchise
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CreateCouponScreen(),
                        ),
                      );
                    },
              icon: const Icon(Icons.add_card_rounded),
              label: const Text('Nuevo cupón con factura'),
            ),
          ],
        ),
      ),
    );
  }
}
