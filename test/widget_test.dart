import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:media_attendance/main.dart';
import 'package:media_attendance/storage_service.dart';

void main() {
  testWidgets('Media Attendance app loads smoke test', (WidgetTester tester) async {
    // Setup Mock SharedPreferences
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storageService = StorageService(prefs);

    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(storageService: storageService));

    // Verify that the title 'MEDIA.ATTEND' is present.
    expect(find.text('MEDIA.ATTEND'), findsOneWidget);
    expect(find.text('START ATTENDANCE'), findsOneWidget);
  });
}
