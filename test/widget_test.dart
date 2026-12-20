import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:story_app/di/injection.dart' as di;
import 'package:story_app/main.dart';
import 'package:story_app/presentation/page/login_page.dart';

void main() {
  tearDown(() => di.locator.reset());

  testWidgets('should leave the splash and show login on first launch', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await di.init();

    await tester.pumpWidget(const StoryApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('should switch the language and keep it after a restart', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('en')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    SharedPreferences.setMockInitialValues({});
    await di.init();

    await tester.pumpWidget(const StoryApp());
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsWidgets);

    await tester.tap(find.byTooltip('Change language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bahasa Indonesia'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsWidgets);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const StoryApp());
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsWidgets);
  });
}
