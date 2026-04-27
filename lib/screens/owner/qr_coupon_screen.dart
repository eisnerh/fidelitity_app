import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/loyalty_models.dart';
import '../../theme/app_theme.dart';

class QrCouponScreen extends StatelessWidget {
  const QrCouponScreen({super.key, required this.coupon});

  final CouponOwnerView coupon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Cupón listo')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(coupon.franchiseeName, style: Theme.of(context).textTheme.titleMedium),
                    if (coupon.locationName != null) Text(coupon.locationName!),
                    const SizedBox(height: 8),
                    Text('Factura: ${coupon.invoiceNumber}'),
                    Text('Tipo: ${coupon.kind == 'discount' ? 'Descuento' : 'Regalía'}'),
                    if (coupon.kind == 'discount') ...[
                      if (coupon.discountPercent != null) Text('${coupon.discountPercent}%'),
                      if (coupon.discountAmount != null) Text('₡ ${coupon.discountAmount}'),
                    ] else if (coupon.rewardDescription != null)
                      Text(coupon.rewardDescription!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.rcBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.rcBorder),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.rcPrimary.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: QrImageView(
                  data: coupon.qrPayload,
                  version: QrVersions.auto,
                  size: 220,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: AppTheme.rcPrimaryLight,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppTheme.rcPrimaryDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'El cliente escanea este código con la app en modo cliente.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: coupon.qrPayload));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Enlace copiado')),
                );
              },
              icon: const Icon(Icons.copy_rounded),
              label: const Text('Copiar datos del QR'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Volver al negocio'),
            ),
          ],
        ),
      ),
    );
  }
}
