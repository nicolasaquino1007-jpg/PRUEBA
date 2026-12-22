import 'package:flutter_test/flutter_test.dart';
import 'package:god_finder/main.dart';

void main() {
  testWidgets('GOD FINDER starts with branded home', (tester) async {
    await tester.pumpWidget(const GodFinderApp());
    expect(find.text('GOD FINDER'), findsWidgets);
    expect(find.text('Explora más.\\nEncuentra todo.'), findsOneWidget);
  });
}
