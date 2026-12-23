import 'package:flutter_test/flutter_test.dart';
import 'package:scam_guard/app.dart';

void main() {
  testWidgets('app opens on the ScamGuard dashboard', (tester) async {
    await tester.pumpWidget(const ScamGuardApp());

    expect(find.text('SCAMGUARD'), findsOneWidget);
    expect(find.text('Analyze a transcript'), findsOneWidget);
  });
}
