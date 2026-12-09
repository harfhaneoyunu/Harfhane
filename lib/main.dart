import 'dart:async';
import 'package:flutter/material.dart';
import 'game_engine.dart';

void main() => runApp(const HarfhaneApp());

const navy = Color(0xFF08152F);
const navy2 = Color(0xFF10264B);
const gold = Color(0xFFFFD36A);
const green = Color(0xFF269B65);
const orange = Color(0xFFE58A32);
const grey = Color(0xFF586174);

class HarfhaneApp extends StatelessWidget {
  const HarfhaneApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Harfhane',
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: navy,
      colorScheme: const ColorScheme.dark(primary: gold, secondary: gold),
      appBarTheme: const AppBarTheme(backgroundColor: navy),
    ),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool music = true;
  bool effects = true;
  final name = TextEditingController();

  void startDemo() {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => GamePage(playerName: name.text.trim().isEmpty ? 'Oyuncu' : name.text.trim()),
    ));
  }

  @override
  void dispose() { name.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: Column(children: [
        const SizedBox(height: 28),
        Container(width: 112, height: 112, decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28), border: Border.all(color: gold, width: 2),
          gradient: const LinearGradient(colors: [navy2, Color(0xFF1D3762)]),
        ), child: const Center(child: Icon(Icons.emoji_events, color: gold, size: 62))),
        const SizedBox(height: 18),
        const Text('HARFHANE', style: TextStyle(color: gold, fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: 3)),
        const SizedBox(height: 5),
        const Text('Kelimelerin Meydanı!', style: TextStyle(color: Colors.white70, fontSize: 16)),
        const SizedBox(height: 34),
        TextField(controller: name, textInputAction: TextInputAction.done,
          decoration: const InputDecoration(labelText: 'Oyuncu adın', prefixIcon: Icon(Icons.person), border: OutlineInputBorder())),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, child: FilledButton.icon(
          onPressed: startDemo, icon: const Icon(Icons.play_arrow), label: const Text('10 TURLUK OYUNU BAŞLAT'),
          style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, padding: const EdgeInsets.all(16)),
        )),
        const SizedBox(height: 10),
        const Text('Bu sürüm tek cihazda oynanan oyun motorudur. Çevrim içi oda sistemi sonraki aşamada eklenecek.',
          style: TextStyle(color: Colors.white54, fontSize: 12), textAlign: TextAlign.center),
        const Divider(height: 34, color: Colors.white24),
        SwitchListTile(title: const Text('Müzik'), secondary: const Icon(Icons.music_note, color: gold), value: music, onChanged: (v) => setState(() => music = v)),
        SwitchListTile(title: const Text('Efekt sesleri'), secondary: const Icon(Icons.volume_up, color: gold), value: effects, onChanged: (v) => setState(() => effects = v)),
      ])),
    ))),
  );
}

class GamePage extends StatefulWidget {
  final String playerName;
  const GamePage({super.key, required this.playerName});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final HarfhaneGameEngine game;
  final input = TextEditingController();
  Timer? clock;
  Timer? transition;
  bool showingFinal = false;

  @override
  void initState() {
    super.initState();
    game = HarfhaneGameEngine();
    _startClock();
  }

  void _startClock() {
    clock?.cancel();
    clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || game.roundFinished) return;
      setState(() => game.tick());
      if (game.roundFinished) _showRoundSummary();
    });
  }

  void _showRoundSummary() {
    clock?.cancel();
    transition?.cancel();
    transition = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        if (game.round >= HarfhaneGameEngine.totalRounds) {
          game.nextRound();
          showingFinal = true;
        } else {
          game.nextRound();
          input.clear();
          _startClock();
        }
      });
    });
  }

  void _submit() {
    final error = game.submit(input.text);
    if (!mounted) return;
    setState(() {
      if (error == null) input.clear();
      else game.message = error;
    });
    if (game.roundFinished) _showRoundSummary();
  }

  Color _markColor(LetterMark mark) => switch (mark) {
    LetterMark.correct => green,
    LetterMark.misplaced => orange,
    LetterMark.absent => grey,
  };

  @override
  void dispose() {
    clock?.cancel();
    transition?.cancel();
    input.dispose();
    super.dispose();
  }

  Widget _tile(String letter, Color color) => Container(
    width: 43, height: 46, margin: const EdgeInsets.symmetric(horizontal: 3),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
    child: Center(child: Text(letter, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19))),
  );

  @override
  Widget build(BuildContext context) {
    if (showingFinal) return _finalScreen();
    final latest = game.results.isEmpty ? null : game.results.last;
    return Scaffold(
      appBar: AppBar(title: const Text('HARFHANE', style: TextStyle(color: gold, fontWeight: FontWeight.bold, letterSpacing: 2)),
        actions: [IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close))]),
      body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620), child: Padding(
        padding: const EdgeInsets.all(18), child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('TUR ${game.round} / 10', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
            Text('${game.wordLength} HARF', style: const TextStyle(color: Colors.white70)),
            Row(children: [const Icon(Icons.timer, color: gold), const SizedBox(width: 5),
              Text('00:${game.secondsLeft.toString().padLeft(2, '0')}', style: TextStyle(color: game.secondsLeft <= 10 ? Colors.redAccent : Colors.white, fontWeight: FontWeight.bold, fontSize: 18))]),
          ]),
          const SizedBox(height: 14),
          LinearProgressIndicator(value: game.secondsLeft / 30, color: gold, backgroundColor: Colors.white12),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(widget.playerName, style: const TextStyle(color: Colors.white70)),
            Text('Puan: ${game.totalScore}', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 14),
          Expanded(child: ListView(children: [
            for (final guess in game.guesses) Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [for (var i = 0; i < guess.word.length; i++) _tile(guess.word[i], _markColor(guess.marks[i]))],
            )),
          for (var row = 0; row < HarfhaneGameEngine.maxGuesses; row++)
  Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var col = 0; col < game.wordLength; col++)
          _tile(
            row < game.guesses.length
                ? game.guesses[row].word[col]
                : '',
            row < game.guesses.length
                ? _markColor(game.guesses[row].marks[col])
                : navy2,
          ),
      ],
    ),
  ),
            if (game.roundFinished) Padding(padding: const EdgeInsets.only(top: 18), child: Card(color: navy2, child: Padding(
              padding: const EdgeInsets.all(16), child: Column(children: [
                Text(game.roundWon ? 'TUR SENİN!' : 'TUR TAMAMLANDI', style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 19)),
                const SizedBox(height: 8), Text('Kelime: ${game.answer}', style: const TextStyle(fontSize: 22, letterSpacing: 2)),
                const SizedBox(height: 6), Text(game.message, textAlign: TextAlign.center),
                const SizedBox(height: 8), Text('+${latest?.points ?? 0} puan', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6), const Text('Sonraki tura geçiliyor...', style: TextStyle(color: Colors.white54, fontSize: 12)),
              ]),
            ))),
          ])),
          if (!game.roundFinished) ...[
            Text(game.message, textAlign: TextAlign.center, style: const TextStyle(color: gold)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: TextField(controller: input, maxLength: game.wordLength, textCapitalization: TextCapitalization.characters,
                onSubmitted: (_) => _submit(), decoration: InputDecoration(counterText: '', hintText: '${game.wordLength} harfli kelime', border: const OutlineInputBorder()))),
              const SizedBox(width: 8),
              FilledButton(onPressed: _submit, style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, padding: const EdgeInsets.all(16)), child: const Icon(Icons.send)),
            ]),
          ],
          const SizedBox(height: 8),
          Text('Deneme: ${game.guesses.length}/8   •   Kalan: ${game.guessesLeft}', style: const TextStyle(color: Colors.white54)),
        ]),
      )))),
    );
  }

  Widget _finalScreen() => Scaffold(
    appBar: AppBar(title: const Text('OYUN SONU', style: TextStyle(color: gold, fontWeight: FontWeight.bold))),
    body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: Padding(
      padding: const EdgeInsets.all(22), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.emoji_events, color: gold, size: 76),
        const SizedBox(height: 12), const Text('HARİKA OYUN!', style: TextStyle(color: gold, fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8), Text(widget.playerName, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 8), Text('Toplam puan: ${game.totalScore}', style: const TextStyle(color: gold, fontSize: 22, fontWeight: FontWeight.bold)),
        const Divider(height: 30, color: Colors.white24),
        const Text('TUR SONUÇLARI', style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Expanded(child: ListView(children: [for (final r in game.results) ListTile(
          dense: true, leading: CircleAvatar(backgroundColor: r.won ? green : grey, child: Text('${r.round}')),
          title: Text('${r.answer}  •  ${r.won ? 'Doğru' : 'Bulunamadı'}'),
          trailing: Text('+${r.points}', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
          subtitle: Text('${r.guessesUsed}/8 deneme'),
        )])),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(context),
          style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy, padding: const EdgeInsets.all(15)), child: const Text('ANA MENÜ'))),
      ]),
    )))),
  );
}
