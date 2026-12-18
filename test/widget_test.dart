import 'package:flutter_test/flutter_test.dart';
import 'package:tecno_grade5_master/main.dart';

void main() {
  testWidgets('Grade 5 dashboard loads offline Sinhala subjects', (tester) async {
    await tester.pumpWidget(const TecnoGrade5App());
    await tester.pumpAndSettle();
    expect(find.text('TECNO GRADE 5 MASTER'), findsOneWidget);
    expect(find.text('ආයුබෝවන්! 👋'), findsOneWidget);
    expect(find.text('විෂය අනුව පාඩම්'), findsOneWidget);
    expect(find.text('සිංහල'), findsOneWidget);
    expect(find.text('ගණිතය'), findsOneWidget);
  });
}
