import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:univ_equip_mobile/main.dart';
import 'package:univ_equip_mobile/state/auth_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('UnivEquip app launch smoke test', (WidgetTester tester) async {
    final authProvider = AuthProvider();
    await authProvider.checkInitialAuth();

    await tester.pumpWidget(UnivEquipApp(authProvider: authProvider));
    await tester.pump();

    // Verify Login screen or splash elements render properly
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
