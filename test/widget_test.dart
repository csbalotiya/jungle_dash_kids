import 'package:flutter_test/flutter_test.dart';
import 'package:jungle_dash_kids/main.dart';

void main() {
  testWidgets('app opens to Jungle Dash home screen', (tester) async {
    await tester.pumpWidget(const JungleDashApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('JUNGLE DASH'), findsOneWidget);
    expect(find.text('PLAY NOW'), findsOneWidget);
  });
}
