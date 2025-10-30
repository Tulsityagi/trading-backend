import 'package:flutter_test/flutter_test.dart';
import 'package:app_flutter/main.dart';
import 'package:app_flutter/services/auth_service.dart';

void main() {
  testWidgets('App builds without crashing', (WidgetTester tester) async {
    // ✅ Pass authService instead of api
    await tester.pumpWidget(MyApp(authService: AuthService()));

    expect(find.byType(MyApp), findsOneWidget);
  });
}
