import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/loyalty_models.dart';
import '../../state/app_state.dart';
import 'qr_coupon_screen.dart';

class CreateCouponScreen extends StatefulWidget {
  const CreateCouponScreen({super.key});

  @override
  State<CreateCouponScreen> createState() => _CreateCouponScreenState();
}

class _CreateCouponScreenState extends State<CreateCouponScreen> {
  final _invoiceCtrl = TextEditingController();
  final _pctCtrl = TextEditingController();
  final _amtCtrl = TextEditingController();
  final _rewardCtrl = TextEditingController();
  final _locationNoteCtrl = TextEditingController();

  bool _discountMode = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _invoiceCtrl.dispose();
    _pctCtrl.dispose();
    _amtCtrl.dispose();
    _rewardCtrl.dispose();
    _locationNoteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final state = context.read<AppState>();
    final fid = state.ownerFranchiseeId;
    if (fid == null) return;

    final inv = _invoiceCtrl.text.trim();
    if (inv.isEmpty) {
      setState(() => _error = 'Indica el número de factura');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      double? pct;
      double? amt;
      String? reward;
      if (_discountMode) {
        final ps = _pctCtrl.text.trim();
        final as = _amtCtrl.text.trim();
        if (ps.isNotEmpty) pct = double.tryParse(ps.replaceAll(',', '.'));
        if (as.isNotEmpty) amt = double.tryParse(as.replaceAll(',', '.'));
        if (pct == null && amt == null) {
          throw LocalLoyaltyException('Indica porcentaje o monto de descuento');
        }
      } else {
        reward = _rewardCtrl.text.trim();
        if (reward.isEmpty) {
          throw LocalLoyaltyException('Describe la regalía');
        }
      }

      final coupon = await state.createCoupon(
        franchiseeId: fid,
        invoiceNumber: inv,
        kind: _discountMode ? 'discount' : 'reward',
        discountPercent: pct,
        discountAmount: amt,
        rewardDescription: reward,
        locationNote: _locationNoteCtrl.text.trim().isEmpty ? null : _locationNoteCtrl.text,
      );

      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => QrCouponScreen(coupon: coupon),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo cupón')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextField(
              controller: _invoiceCtrl,
              decoration: const InputDecoration(
                labelText: 'Número de factura',
                hintText: 'Ej. 001-00001-00001001',
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 20),
            Text('Tipo de beneficio', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Descuento'), icon: Icon(Icons.percent_rounded)),
                ButtonSegment(value: false, label: Text('Regalía'), icon: Icon(Icons.card_giftcard_rounded)),
              ],
              selected: {_discountMode},
              onSelectionChanged: (s) => setState(() => _discountMode = s.first),
            ),
            const SizedBox(height: 20),
            if (_discountMode) ...[
              TextField(
                controller: _pctCtrl,
                decoration: const InputDecoration(
                  labelText: 'Porcentaje (opcional)',
                  hintText: 'Ej. 10',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amtCtrl,
                decoration: const InputDecoration(
                  labelText: 'Monto fijo (opcional)',
                  hintText: 'Ej. 2500',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 8),
              Text(
                'Al menos uno de los dos (porcentaje o monto).',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ] else ...[
              TextField(
                controller: _rewardCtrl,
                decoration: const InputDecoration(
                  labelText: 'Descripción de la regalía',
                  hintText: 'Ej. Café mediano gratis',
                ),
                maxLines: 2,
              ),
            ],
            const SizedBox(height: 24),
            Text('¿Dónde aplica? (opcional)', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            TextField(
              controller: _locationNoteCtrl,
              decoration: const InputDecoration(
                labelText: 'Nota de ubicación o local',
                hintText: 'Ej. Sucursal centro, mostrador…',
              ),
              maxLines: 2,
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Generar cupón y QR'),
            ),
          ],
        ),
      ),
    );
  }
}
