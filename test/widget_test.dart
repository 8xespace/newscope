import 'package:flutter_test/flutter_test.dart';
import 'package:newscope/main.dart';

void main() {
  testWidgets('newscope starts with intro', (tester) async {
    await tester.pumpWidget(const NewscopeApp());
    expect(find.text('頂極制作所'), findsOneWidget);
    expect(find.text('療愈萬花筒'), findsOneWidget);
  });
}
