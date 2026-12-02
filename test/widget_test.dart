// Widget smoke test for the Nine Men's Morris app.
//
// The home screen reads Supabase.instance during initState/build, so the
// test must initialize Supabase before pumping the app. EmptyLocalStorage
// keeps the test hermetic: no platform storage and no persisted session,
// so the app renders in its logged-out state.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:nine_mens_morris/config/supabase_config.dart';
import 'package:nine_mens_morris/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Supabase's auth storage is backed by SharedPreferences, which has no
    // platform implementation in the test environment; mock it in-memory.
    SharedPreferences.setMockInitialValues({});

    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
      ),
    );
  });

  testWidgets('Nine Men\'s Morris app smoke test', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const NineMensMorrisApp());
    await tester.pump();

    // Verify the home screen's main menu is displayed.
    expect(find.text('Play Offline'), findsOneWidget);
    expect(find.text('Play Online'), findsOneWidget);
  });
}
