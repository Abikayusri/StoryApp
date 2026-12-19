import 'package:flutter_test/flutter_test.dart';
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
}
