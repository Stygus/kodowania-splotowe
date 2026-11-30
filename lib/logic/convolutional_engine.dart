import 'dart:math';

/// Pojedynczy takt pracy kodera splotowego (K=3, rate 1/2).
class EncoderStepRecord {
  const EncoderStepRecord({
    required this.takt,
    required this.wejscie,
    required this.pamiecPrzed,
    required this.v1,
    required this.v2,
  });

  final int takt;
  final int wejscie;
  final List<int> pamiecPrzed;
  final int v1;
  final int v2;

  List<int> get wyjscie => [v1, v2];
}

/// Wynik pełnej symulacji: kodowanie → BSC → dekoder alpha.
class SimulationResult {
  const SimulationResult({
    required this.wejscie,
    required this.zakodowany,
    required this.zaszumiony,
    required this.indeksyBledow,
    required this.zdekodowany,
    required this.historiaKodera,
    required this.ber,
    required this.liczbaBledow,
  });

  final List<int> wejscie;
  final List<int> zakodowany;
  final List<int> zaszumiony;
  final List<int> indeksyBledow;
  final List<int> zdekodowany;
  final List<EncoderStepRecord> historiaKodera;
  final double ber;
  final int liczbaBledow;
}

/// Silnik kodowania splotowego, kanału BSC i dekodera roboczego (alpha).
class ConvolutionalEngine {
  ConvolutionalEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const List<int> g1 = [1, 1, 1];
  static const List<int> g2 = [1, 0, 1];

  /// Koduje ciąg bitów; rejestr startuje od [0, 0].
  ({List<int> strumien, List<EncoderStepRecord> historia}) encode(
    List<int> wejscie,
  ) {
    final mem = <int>[0, 0];
    final strumien = <int>[];
    final historia = <EncoderStepRecord>[];

    for (var i = 0; i < wejscie.length; i++) {
      final bit = wejscie[i] & 1;
      final pamiecPrzed = List<int>.from(mem);
      final v1 = bit ^ mem[0] ^ mem[1];
      final v2 = bit ^ mem[1];
      strumien.addAll([v1, v2]);
      historia.add(
        EncoderStepRecord(
          takt: i + 1,
          wejscie: bit,
          pamiecPrzed: pamiecPrzed,
          v1: v1,
          v2: v2,
        ),
      );
      mem[1] = mem[0];
      mem[0] = bit;
    }

    return (strumien: strumien, historia: historia);
  }

  /// Kanał BSC: niezależne przekłamania z prawdopodobieństwem [pBsc] (0..0.3).
  ({List<int> strumien, List<int> indeksyBledow}) binarySymmetricChannel(
    List<int> strumien,
    double pBsc,
  ) {
    final p = pBsc.clamp(0.0, 0.3);
    final out = <int>[];
    final bledy = <int>[];

    for (var i = 0; i < strumien.length; i++) {
      var b = strumien[i] & 1;
      if (_random.nextDouble() < p) {
        b ^= 1;
        bledy.add(i);
      }
      out.add(b);
    }

    return (strumien: out, indeksyBledow: bledy);
  }

  /// Dekoder alpha: sekwencyjne dopasowanie par (r1,r2) do możliwych wyjść kodera.
  /// Pełny algorytm Viterbiego — planowany w kolejnej wersji.
  List<int> decodeAlpha(List<int> zaszumiony) {
    final mem = <int>[0, 0];
    final zdekodowany = <int>[];

    for (var i = 0; i < zaszumiony.length; i += 2) {
      if (i + 1 >= zaszumiony.length) break;

      final r1 = zaszumiony[i] & 1;
      final r2 = zaszumiony[i + 1] & 1;

      var najlepszyBit = 0;
      var najmniejszaOdleglosc = 999;

      for (final kandydat in [0, 1]) {
        final v1 = kandydat ^ mem[0] ^ mem[1];
        final v2 = kandydat ^ mem[1];
        final odleglosc = (v1 ^ r1) + (v2 ^ r2);
        if (odleglosc < najmniejszaOdleglosc) {
          najmniejszaOdleglosc = odleglosc;
          najlepszyBit = kandydat;
        }
      }

      zdekodowany.add(najlepszyBit);
      mem[1] = mem[0];
      mem[0] = najlepszyBit;
    }

    return zdekodowany;
  }

  double obliczBer(List<int> oryginal, List<int> odtworzony) {
    final n = min(oryginal.length, odtworzony.length);
    if (n == 0) return 0;
    var bledy = 0;
    for (var i = 0; i < n; i++) {
      if ((oryginal[i] & 1) != (odtworzony[i] & 1)) bledy++;
    }
    return bledy / n;
  }

  SimulationResult uruchomSymulacje(List<int> wejscie, double pBsc) {
    final kod = encode(wejscie);
    final kanal = binarySymmetricChannel(kod.strumien, pBsc);
    final zdekodowany = decodeAlpha(kanal.strumien);
    final ber = obliczBer(wejscie, zdekodowany);
    final liczbaBledow = (ber * wejscie.length).round();

    return SimulationResult(
      wejscie: wejscie,
      zakodowany: kod.strumien,
      zaszumiony: kanal.strumien,
      indeksyBledow: kanal.indeksyBledow,
      zdekodowany: zdekodowany,
      historiaKodera: kod.historia,
      ber: ber,
      liczbaBledow: liczbaBledow,
    );
  }

  static List<int> losujBity(int n, {Random? random}) {
    final r = random ?? Random();
    return List.generate(n, (_) => r.nextInt(2));
  }

  static List<int>? parseBitString(String tekst) {
    final trimmed = tekst.replaceAll(RegExp(r'\s'), '');
    if (trimmed.isEmpty) return null;
    if (!RegExp(r'^[01]+$').hasMatch(trimmed)) return null;
    return trimmed.split('').map((c) => c == '1' ? 1 : 0).toList();
  }
}