import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/loyalty_models.dart';
import '../../state/app_state.dart';
import '../../utils/qr_token.dart';

/// Pantalla de canje: solo accesible con el token leído del QR (no hay entrada manual).
class RedeemScreen extends StatefulWidget {
  const RedeemScreen({super.key, required this.scannedPayload});

  /// Texto crudo devuelto por el escáner (URL o token).
  final String scannedPayload;

  @override
  State<RedeemScreen> createState() => _RedeemScreenState();
}

class _RedeemScreenState extends State<RedeemScreen> {
  late final String _token;

  CouponClientView? _coupon;
  bool _loading = true;
  bool _redeeming = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _token = extractCouponToken(widget.scannedPayload);
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolve());
  }

  void _resolve() {
    final state = context.read<AppState>();
    if (_token.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Código QR no válido';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _coupon = null;
    });
    final c = state.resolveToken(_token);
    if (!mounted) return;
    if (c == null) {
      setState(() {
        _coupon = null;
        _error = 'Cupón no encontrado';
        _loading = false;
      });
    } else {
      setState(() {
        _coupon = c;
        _loading = false;
      });
    }
  }

  Future<void> _redeem() async {
    final state = context.read<AppState>();
    if (_token.isEmpty) return;
    setState(() {
      _redeeming = true;
      _error = null;
    });
    try {
      final c = await state.redeemToken(_token);
      if (!mounted) return;
      setState(() => _coupon = c);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cupón canjeado correctamente')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _redeeming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = _coupon;

    return Scaffold(
      appBar: AppBar(title: const Text('Canjear cupón')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Este cupón solo se puede usar escaneando el código QR del negocio.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (state.clientFranchiseeId != null) ...[
              const SizedBox(height: 16),
              Text(
                'Tu franquicia preferida: ${state.clientFranchiseeName}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
            if (_loading) ...[
              const SizedBox(height: 32),
              const Center(child: CircularProgressIndicator()),
            ],
            if (_error != null && !_loading) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Escanear de nuevo'),
              ),
            ],
            if (c != null && !_loading) ...[
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.franchiseeName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (c.locationName != null && c.locationName!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('Ubicación: ${c.locationName}'),
                        ),
                      const Divider(height: 24),
                      Text('Factura: ${c.invoiceNumber}'),
                      Text('Estado: ${_statusLabel(c.status)}'),
                      const SizedBox(height: 12),
                      if (c.kind == 'discount') ...[
                        if (c.discountPercent != null) Text('Descuento: ${c.discountPercent}%'),
                        if (c.discountAmount != null) Text('Descuento: ₡ ${c.discountAmount}'),
                      ] else if (c.rewardDescription != null)
                        Text('Regalía: ${c.rewardDescription}'),
                    ],
                  ),
                ),
              ),
              if (c.status == 'active') ...[
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _redeeming ? null : _redeem,
                  child: _redeeming
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Canjear ahora'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

String _statusLabel(String s) {
  switch (s) {
    case 'active':
      return 'Activo';
    case 'redeemed':
      return 'Canjeado';
    case 'cancelled':
      return 'Cancelado';
    default:
      return s;
  }
}
