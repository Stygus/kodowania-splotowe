import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../logic/convolutional_engine.dart';
import '../widgets/digital_waveform_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  static const _domyslnyCiag = '1011001011';

  late TabController _tabController;
  late TextEditingController _bitController;
  late ConvolutionalEngine _engine;

  double _pBsc = 0.15;
  SimulationResult? _wynik;
  String? _bladWalidacji;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _bitController = TextEditingController(text: _domyslnyCiag);
    _engine = ConvolutionalEngine(random: Random());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _bitController.dispose();
    super.dispose();
  }

  void _losuj10Bitow() {
    final bity = ConvolutionalEngine.losujBity(10);
    _bitController.text = bity.join();
    setState(() {
      _bladWalidacji = null;
      _wynik = null;
    });
  }

  void _uruchomSymulacje() {
    final parsed = ConvolutionalEngine.parseBitString(_bitController.text);
    if (parsed == null) {
      setState(() {
        _bladWalidacji = 'Dozwolone są wyłącznie cyfry 0 i 1.';
        _wynik = null;
      });
      return;
    }

    setState(() {
      _bladWalidacji = null;
      _wynik = _engine.uruchomSymulacje(parsed, _pBsc);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kodowanie splotowe — symulator v0.5'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.show_chart), text: 'Oscyloskop'),
            Tab(icon: Icon(Icons.table_rows), text: 'Rejestr przesuwny'),
          ],
        ),
      ),
      body: Column(
        children: [
          _PanelSterowania(
            bitController: _bitController,
            pBsc: _pBsc,
            blad: _bladWalidacji,
            onPBscChanged: (v) => setState(() {
              _pBsc = v;
              _wynik = null;
            }),
            onLosuj: _losuj10Bitow,
            onUruchom: _uruchomSymulacje,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _OscyloskopTab(wynik: _wynik),
                _RejestrTab(wynik: _wynik),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            'K=3 · Rate 1/2 · G₁=[1,1,1] · G₂=[1,0,1] · BSC',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: cs.outline,
                ),
          ),
        ),
      ),
    );
  }
}

class _PanelSterowania extends StatelessWidget {
  const _PanelSterowania({
    required this.bitController,
    required this.pBsc,
    required this.blad,
    required this.onPBscChanged,
    required this.onLosuj,
    required this.onUruchom,
  });

  final TextEditingController bitController;
  final double pBsc;
  final String? blad;
  final ValueChanged<double> onPBscChanged;
  final VoidCallback onLosuj;
  final VoidCallback onUruchom;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Material(
      color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Dane wejściowe',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: bitController,
                    decoration: InputDecoration(
                      labelText: 'Ciąg bitów',
                      hintText: 'np. 1011001011',
                      errorText: blad,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.text,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[01\s]')),
                    ],
                    maxLines: 1,
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: onLosuj,
                  child: const Text('Losuj\n10 bitów'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Szum BSC: ${(pBsc * 100).toStringAsFixed(0)}%',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Slider(
                    value: pBsc,
                    min: 0,
                    max: 0.30,
                    divisions: 30,
                    label: '${(pBsc * 100).toStringAsFixed(0)}%',
                    onChanged: onPBscChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            FilledButton.icon(
              onPressed: onUruchom,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('URUCHOM SYMULACJĘ'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: cs.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OscyloskopTab extends StatelessWidget {
  const _OscyloskopTab({required this.wynik});

  final SimulationResult? wynik;

  static const _niebieski = Color(0xFF4DA3FF);
  static const _zielony = Color(0xFF3DDC97);
  static const _pomarancz = Color(0xFFFF9F43);
  static const _fiolet = Color(0xFFB388FF);

  @override
  Widget build(BuildContext context) {
    final w = wynik;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DigitalWaveformCard(
            title: '1. Sygnał wejściowy',
            subtitle: 'Surowe dane użytkownika',
            bits: w?.wejscie ?? const [],
            color: _niebieski,
          ),
          DigitalWaveformCard(
            title: '2. Strumień po koderze (Rate 1/2)',
            subtitle: 'Podwojona liczba bitów — nadmiarowość kanału',
            bits: w?.zakodowany ?? const [],
            color: _zielony,
          ),
          DigitalWaveformCard(
            title: '3. Kanał zaszumiony BSC',
            subtitle: w != null
                ? 'Błędy kanału: ${w.indeksyBledow.length} (czerwone markery)'
                : 'Model binarnego kanału symetrycznego',
            bits: w?.zaszumiony ?? const [],
            color: _pomarancz,
            errorIndices: w != null ? w.indeksyBledow.toSet() : const {},
          ),
          DigitalWaveformCard(
            title: '4. Wyjście dekodera (Wersja Alpha)',
            subtitle: 'WIP — uproszczone rozplątywanie; pełny Viterbi w kolejnej wersji',
            bits: w?.zdekodowany ?? const [],
            color: _fiolet,
            trailing: w != null
                ? _BerChip(ber: w.ber, liczbaBledow: w.liczbaBledow)
                : null,
          ),
          if (w != null) ...[
            const SizedBox(height: 4),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.engineering,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
                title: const Text('Status dekodera'),
                subtitle: Text(
                  'Moduł Alpha naprawia większość pojedynczych błędów BSC. '
                  'Przy wysokim szumie lub na końcach sekwencji możliwe są resztkowe błędy. '
                  'Planowana rozbudowa: pełny graf stanów (Trellis) i algorytm Viterbiego.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                isThreeLine: true,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BerChip extends StatelessWidget {
  const _BerChip({required this.ber, required this.liczbaBledow});

  final double ber;
  final int liczbaBledow;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const Icon(Icons.analytics_outlined, size: 18),
      label: Text(
        'BER: ${(ber * 100).toStringAsFixed(1)}% ($liczbaBledow bł.)',
        style: const TextStyle(fontSize: 11),
      ),
    );
  }
}

class _RejestrTab extends StatelessWidget {
  const _RejestrTab({required this.wynik});

  final SimulationResult? wynik;

  @override
  Widget build(BuildContext context) {
    final historia = wynik?.historiaKodera;

    if (historia == null || historia.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Tabela taktów kodera pojawi się po uruchomieniu symulacji.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: DataTable(
          headingRowColor: WidgetStatePropertyAll(
            Theme.of(context).colorScheme.surfaceContainerHigh,
          ),
          columns: const [
            DataColumn(label: Text('Takt')),
            DataColumn(label: Text('Wejście')),
            DataColumn(label: Text('Pamięć [S₁, S₂]')),
            DataColumn(label: Text('Wyjście (v₁, v₂)')),
          ],
          rows: [
            for (final krok in historia)
              DataRow(
                cells: [
                  DataCell(Text('${krok.takt}')),
                  DataCell(
                    Text(
                      '${krok.wejscie}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      '[${krok.pamiecPrzed[0]}, ${krok.pamiecPrzed[1]}]',
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                  DataCell(
                    Text(
                      '(${krok.v1}, ${krok.v2})',
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}