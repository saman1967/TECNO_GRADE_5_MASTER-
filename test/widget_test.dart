import 'package:flutter_test/flutter_test.dart';
import 'package:tecno_grade5_master/main.dart';

void main() {
  testWidgets('Grade 5 dashboard renders', (tester) async {
    await tester.pumpWidget(const TecnoGrade5App());
    // The dashboard has an indeterminate loading indicator while the
    // bundled offline JSON is read. Do not use pumpAndSettle here because
    // an indeterminate animation is intentionally never settled.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('TECNO GRADE 5 MASTER'), findsOneWidget);
  });
}
