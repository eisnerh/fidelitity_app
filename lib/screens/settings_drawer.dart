import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../models/loyalty_models.dart';
import '../state/app_state.dart';

Future<void> showAppSettings(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet();

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  late final TextEditingController _ownerNewPassCtrl;
  late final TextEditingController _ownerConfirmPassCtrl;
  late final TextEditingController _ownerOldPassCtrl;
  int? _ownerFranchiseeId;
  int? _clientFranchiseeId;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _obscureOld = true;
  String? _passMsg;
  bool _passError = false;
  bool _franchiseBusy = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _ownerNewPassCtrl = TextEditingController();
    _ownerConfirmPassCtrl = TextEditingController();
    _ownerOldPassCtrl = TextEditingController();
    _ownerFranchiseeId = state.ownerFranchiseeId;
    _clientFranchiseeId = state.clientFranchiseeId;
  }

  @override
  void dispose() {
    _ownerNewPassCtrl.dispose();
    _ownerConfirmPassCtrl.dispose();
    _ownerOldPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _applyOwnerPassword() async {
    final state = context.read<AppState>();
    setState(() {
      _passMsg = null;
      _passError = false;
    });
    final n = _ownerNewPassCtrl.text;
    final c = _ownerConfirmPassCtrl.text;
    if (n.length < 4) {
      setState(() {
        _passMsg = 'La contraseña debe tener al menos 4 caracteres.';
        _passError = true;
      });
      return;
    }
    if (n != c) {
      setState(() {
        _passMsg = 'Las contraseñas no coinciden.';
        _passError = true;
      });
      return;
    }
    if (state.hasOwnerPasswordConfigured) {
      final old = _ownerOldPassCtrl.text;
      if (old.isEmpty) {
        setState(() {
          _passMsg = 'Indica la contraseña actual.';
          _passError = true;
        });
        return;
      }
      final ok = await state.verifyOwnerPassword(old);
      if (!ok) {
        setState(() {
          _passMsg = 'Contraseña actual incorrecta.';
          _passError = true;
        });
        return;
      }
    }
    await state.setOwnerAccessPassword(n);
    _ownerNewPassCtrl.clear();
    _ownerConfirmPassCtrl.clear();
    _ownerOldPassCtrl.clear();
    if (mounted) {
      setState(() {
        _passMsg = 'Contraseña del negocio guardada.';
        _passError = false;
      });
    }
  }

  Future<void> _showFranchiseDialog({Franchisee? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final formKey = GlobalKey<FormState>();
    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Nueva franquicia' : 'Editar franquicia'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: codeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Código (opcional)',
                  hintText: 'Ej. 001',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (created != true || !mounted) return;
    setState(() => _franchiseBusy = true);
    final state = context.read<AppState>();
    try {
      if (existing == null) {
        await state.createFranchise(nameCtrl.text, code: codeCtrl.text.trim().isEmpty ? null : codeCtrl.text);
      } else {
        await state.updateFranchise(existing.id, nameCtrl.text, code: codeCtrl.text);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      nameCtrl.dispose();
      codeCtrl.dispose();
      if (mounted) setState(() => _franchiseBusy = false);
    }
  }

  Future<void> _confirmDelete(Franchisee f) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitar franquicia'),
        content: Text(
          'Se eliminarán los cupones de «${f.name}» en este teléfono y se quitará de la lista. ¿Continuar?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Quitar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _franchiseBusy = true);
    try {
      await context.read<AppState>().removeFranchise(f.id);
      setState(() {
        if (_ownerFranchiseeId == f.id) _ownerFranchiseeId = null;
        if (_clientFranchiseeId == f.id) _clientFranchiseeId = null;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _franchiseBusy = false);
    }
  }

  Future<void> _save() async {
    final state = context.read<AppState>();
    final list = state.franchisees;
    var ownerName = '';
    if (_ownerFranchiseeId != null) {
      final m = list.where((x) => x.id == _ownerFranchiseeId);
      if (m.isNotEmpty) ownerName = m.first.name;
    }
    if (_ownerFranchiseeId == null) {
      await state.setOwnerFranchisee(null);
    } else {
      await state.setOwnerFranchisee(_ownerFranchiseeId, ownerName);
    }
    var clientName = '';
    if (_clientFranchiseeId != null) {
      final m = list.where((x) => x.id == _clientFranchiseeId);
      if (m.isNotEmpty) clientName = m.first.name;
    }
    if (_clientFranchiseeId == null) {
      await state.setClientPreferredFranchisee(null);
    } else {
      await state.setClientPreferredFranchisee(_clientFranchiseeId, clientName);
    }
    if (!mounted) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final list = state.franchisees;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(left: 24, right: 24, top: 8, bottom: bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Configuración', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Todo queda en este dispositivo: franquicias, cupones y canjes. No hay conexión a ningún servidor. El modo cliente no usa contraseña.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            Text('Seguridad — modo negocio', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Text(
              state.hasOwnerPasswordConfigured
                  ? 'Cambia la contraseña si lo necesitas.'
                  : 'Define una contraseña para acceder al modo negocio.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 12),
            if (state.hasOwnerPasswordConfigured) ...[
              TextField(
                controller: _ownerOldPassCtrl,
                obscureText: _obscureOld,
                decoration: InputDecoration(
                  labelText: 'Contraseña actual',
                  suffixIcon: IconButton(
                    icon: Icon(_obscureOld ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                    onPressed: () => setState(() => _obscureOld = !_obscureOld),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _ownerNewPassCtrl,
              obscureText: _obscureNew,
              decoration: InputDecoration(
                labelText: state.hasOwnerPasswordConfigured ? 'Nueva contraseña' : 'Contraseña',
                suffixIcon: IconButton(
                  icon: Icon(_obscureNew ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                  onPressed: () => setState(() => _obscureNew = !_obscureNew),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ownerConfirmPassCtrl,
              obscureText: _obscureConfirm,
              decoration: InputDecoration(
                labelText: 'Confirmar contraseña',
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirm ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                  onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                ),
              ),
            ),
            if (_passMsg != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _passMsg!,
                  style: TextStyle(
                    color: _passError ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary,
                    fontSize: 13,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _applyOwnerPassword,
              child: Text(state.hasOwnerPasswordConfigured ? 'Actualizar contraseña' : 'Guardar contraseña'),
            ),
            const Divider(height: 32),
            Row(
              children: [
                Expanded(child: Text('Franquicias', style: Theme.of(context).textTheme.titleSmall)),
                IconButton.filledTonal(
                  onPressed: _franchiseBusy ? null : () => _showFranchiseDialog(),
                  icon: const Icon(Icons.add_rounded),
                  tooltip: 'Nueva franquicia',
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Solo en este teléfono. Otro dispositivo no verá estas franquicias ni los cupones creados aquí.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 12),
            if (_franchiseBusy) const LinearProgressIndicator(),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Aún no hay franquicias. Pulsa + para crear la primera.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
              )
            else
              ...list.map(
                (f) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(f.name),
                    subtitle: f.code.isNotEmpty ? Text('Código: ${f.code}') : null,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: _franchiseBusy ? null : () => _showFranchiseDialog(existing: f),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline_rounded, color: Theme.of(context).colorScheme.error),
                          onPressed: _franchiseBusy ? null : () => _confirmDelete(f),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const Divider(height: 32),
            Text('Modo negocio', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              value: _ownerFranchiseeId != null && list.any((f) => f.id == _ownerFranchiseeId)
                  ? _ownerFranchiseeId
                  : null,
              decoration: const InputDecoration(
                labelText: 'Franquicia para cupones',
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Ninguna'),
                ),
                ...list.map(
                  (f) => DropdownMenuItem<int?>(
                    value: f.id,
                    child: Text('${f.name}${f.code.isNotEmpty ? ' (${f.code})' : ''}'),
                  ),
                ),
              ],
              onChanged: list.isEmpty
                  ? null
                  : (v) => setState(() => _ownerFranchiseeId = v),
            ),
            const SizedBox(height: 24),
            Text('Modo cliente', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              value: _clientFranchiseeId != null && list.any((f) => f.id == _clientFranchiseeId)
                  ? _clientFranchiseeId
                  : null,
              decoration: const InputDecoration(
                labelText: 'Franquicia preferida (opcional)',
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Sin preferencia'),
                ),
                ...list.map(
                  (f) => DropdownMenuItem<int?>(
                    value: f.id,
                    child: Text(f.name),
                  ),
                ),
              ],
              onChanged: list.isEmpty
                  ? null
                  : (v) => setState(() => _clientFranchiseeId = v),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _save,
              child: const Text('Guardar preferencias'),
            ),
          ],
        ),
      ),
    );
  }
}
