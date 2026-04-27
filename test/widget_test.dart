import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fidelitity_app/main.dart';
import 'package:fidelitity_app/state/app_state.dart';

void main() {
  testWidgets('App loads home', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const FidelitityApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fidelitity'), findsOneWidget);
    expect(find.text('Soy del negocio'), findsOneWidget);
  });
}
