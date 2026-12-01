import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/core/storage/memory_save_gateway.dart';
import 'package:puzzlora/core/storage/save_gateway.dart';
import 'package:puzzlora/data/models/save_data.dart';
import 'package:puzzlora/main.dart';

void main() {
  testWidgets('Le bouton Toucher incrémente le compteur et sauvegarde',
      (tester) async {
    final gateway = MemorySaveGateway();
    await tester.pumpWidget(
      PuzzloraApp(
        gateway: gateway,
        initial: LoadResult(SaveData.defaults(), SaveLoadStatus.fresh),
      ),
    );

    expect(find.text('Touches : 0'), findsOneWidget);

    await tester.tap(find.text('Toucher'));
    await tester.pump();

    expect(find.text('Touches : 1'), findsOneWidget);
    final saved = await gateway.load();
    expect(saved.data.debugTouches, 1);
  });

  testWidgets('La progression sauvegardée est restaurée à l\'ouverture',
      (tester) async {
    final gateway = MemorySaveGateway();
    await tester.pumpWidget(
      PuzzloraApp(
        gateway: gateway,
        initial: LoadResult(
          SaveData.defaults().copyWith(debugTouches: 5),
          SaveLoadStatus.loaded,
        ),
      ),
    );

    expect(find.text('Touches : 5'), findsOneWidget);
    expect(find.text('Sauvegarde : données chargées'), findsOneWidget);

    await tester.tap(find.text('Toucher'));
    await tester.pump();

    final saved = await gateway.load();
    expect(saved.data.debugTouches, 6);
  });
}
