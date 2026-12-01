import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/main.dart';

void main() {
  testWidgets('Le bouton Toucher incrémente le compteur', (tester) async {
    await tester.pumpWidget(const PuzzloraApp());

    expect(find.text('Touches : 0'), findsOneWidget);

    await tester.tap(find.text('Toucher'));
    await tester.pump();

    expect(find.text('Touches : 1'), findsOneWidget);
  });
}
