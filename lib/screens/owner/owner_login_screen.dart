import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../settings_drawer.dart';

class OwnerLoginScreen extends StatefulWidget {
  const OwnerLoginScreen({super.key});

  @override
  State<OwnerLoginScreen> createState() => _OwnerLoginScreenState();
}

class _OwnerLoginScreenState extends State<OwnerLoginScreen> {
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final state = context.read<AppState>();
    if (!state.hasOwnerPasswordConfigured) {
      setState(() => _error = 'Primero define la contraseña en Ajustes.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final ok = await state.tryOwnerLogin(_passCtrl.text);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _loading = false;
        _error = 'Contraseña incorrecta';
      });
      return;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final needsSetup = !state.hasOwnerPasswordConfigured;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => state.setActiveRole(null),
        ),
        title: const Text('Acceso negocio'),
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
              needsSetup
                  ? 'Configura una contraseña para el modo negocio en Ajustes. El modo cliente no requiere contraseña.'
                  : 'Introduce la contraseña del negocio. Las franquicias las gestionas en Ajustes (no se descargan solas).',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (needsSetup) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => showAppSettings(context),
                icon: const Icon(Icons.tune_rounded),
                label: const Text('Abrir Ajustes'),
              ),
            ] else ...[
              const SizedBox(height: 28),
              TextField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                onSubmitted: _loading ? null : (_) => _submit(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Entrar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
