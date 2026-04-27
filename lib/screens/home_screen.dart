import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'client/client_home_screen.dart';
import 'owner/owner_home_screen.dart';
import 'owner/owner_login_screen.dart';
import 'settings_drawer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final role = state.activeRole;
        if (role == AppRole.owner) {
          if (!state.ownerSessionActive) {
            return const OwnerLoginScreen();
          }
          return const OwnerHomeScreen();
        }
        if (role == AppRole.client) {
          return const ClientHomeScreen();
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Fidelitity'),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => showAppSettings(context),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Cupones por factura',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Elige cómo usar la app: gestión en el local o canje como cliente.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 32),
                  _RoleCard(
                    icon: Icons.storefront_rounded,
                    title: 'Soy del negocio',
                    subtitle: 'Crear cupón con factura, descuento o regalía, y mostrar QR.',
                    onTap: () => state.setActiveRole(AppRole.owner),
                  ),
                  const SizedBox(height: 16),
                  _RoleCard(
                    icon: Icons.qr_code_scanner_rounded,
                    title: 'Soy cliente',
                    subtitle: 'Canjear cupones únicamente escaneando el QR del negocio.',
                    onTap: () => state.setActiveRole(AppRole.client),
                  ),
                  const Spacer(),
                  Text(
                    'Modo negocio: contraseña y franquicias que tú creas en Ajustes; todo se guarda solo en este teléfono. Modo cliente: sin login.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 32, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}
