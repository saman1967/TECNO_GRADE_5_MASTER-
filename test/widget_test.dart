import 'package:flutter_test/flutter_test.dart';
import 'package:tecno_grade5_master/main.dart';

void main() {
  testWidgets('Grade 5 dashboard loads in Sinhala', (tester) async {
    await tester.pumpWidget(const TecnoGrade5App());
    expect(find.text('TECNO GRADE 5 MASTER'), findsOneWidget);
    expect(find.text('ආයුබෝවන්! 👋'), findsOneWidget);
    expect(find.text('ඉගෙනුම් මධ්‍යස්ථානය'), findsOneWidget);
  });
}
