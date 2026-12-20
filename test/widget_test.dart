import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tecno_grade5_master/main.dart';

void main() {
  testWidgets('unlicensed startup shows mandatory V2 activation gate', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const TecnoGrade5App());
    await tester.pumpAndSettle();

    expect(find.text('TECNO GRADE 5 MASTER'), findsOneWidget);
    expect(find.text('Send Activation Request'), findsOneWidget);
    expect(find.textContaining('Dashboard එක විවෘත නොවේ'), findsOneWidget);
  });
}
