import 'package:flutter_test/flutter_test.dart';

import 'package:kodowania_splotowe/logic/convolutional_engine.dart';
import 'package:kodowania_splotowe/main.dart';

void main() {
  testWidgets('Aplikacja startuje z ekranem symulatora', (WidgetTester tester) async {
    await tester.pumpWidget(const KodowanieSplotoweApp());
    await tester.pumpAndSettle();

    expect(find.text('URUCHOM SYMULACJĘ'), findsOneWidget);
    expect(find.text('Oscyloskop'), findsOneWidget);
  });

  test('Koder rate 1/2 dla pierwszego bitu w stanie zerowym', () {
    final engine = ConvolutionalEngine();
    final wynik = engine.encode([1]);
    expect(wynik.historia.single.pamiecPrzed, [0, 0]);
    expect(wynik.strumien, [1, 1]);
  });

  test('BSC z p=0 nie zmienia strumienia', () {
    final engine = ConvolutionalEngine();
    final kod = engine.encode([1, 0]).strumien;
    final kanal = engine.binarySymmetricChannel(kod, 0);
    expect(kanal.strumien, kod);
    expect(kanal.indeksyBledow, isEmpty);
  });
}