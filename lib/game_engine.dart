import 'dart:math';

enum LetterMark { correct, misplaced, absent }

class GuessResult {
  final String word;
  final List<LetterMark> marks;
  const GuessResult(this.word, this.marks);
}

class RoundResult {
  final int round;
  final String answer;
  final bool won;
  final int guessesUsed;
  final int points;
  const RoundResult({required this.round, required this.answer, required this.won, required this.guessesUsed, required this.points});
}

class HarfhaneGameEngine {
  static const int totalRounds = 10;
  static const int secondsPerRound = 30;
  static const int maxGuesses = 8;

  // İlk oynanabilir sürümün örnek sözlüğü. Sonraki aşamada 200+200 kelimeye genişletilecek.
  static const List<String> fiveLetterWords = [
    'BAHAR', 'DENİZ', 'KİTAP', 'MASAL', 'KALEM', 'ÇİÇEK', 'BULUT', 'GÜNEŞ',
    'DOSTU', 'SEVGİ', 'ORMAN', 'KÖPEK', 'ŞEKER', 'DÜŞÜN', 'KUMRU', 'YAZAR',
    'SABAH', 'AKŞAM', 'TOPUZ', 'KAVUN', 'YÜREK', 'SİNEK', 'KURAL', 'KAYIK',
  ];
  static const List<String> sixLetterWords = [
    'YILDIZ', 'DOSTUM', 'KAPALI', 'BULUTU', 'KALEMİ', 'ÇİÇEĞİ', 'GÜNEŞİ',
    'SABAHI', 'AKŞAMI', 'KİTABI', 'DENİZİ', 'BAHARI', 'KÖPEĞİ', 'ŞEKERİ',
    'UMUTLU', 'OYUNCU', 'RENKLİ', 'GÜZELİ', 'KUMSAL', 'ÇORABI',
  ];

  final Random _random;
  final Set<String> _usedAnswers = {};
  final List<GuessResult> guesses = [];
  final List<RoundResult> results = [];
  int round = 1;
  int secondsLeft = secondsPerRound;
  int totalScore = 0;
  late String answer;
  bool roundFinished = false;
  bool gameFinished = false;
  bool roundWon = false;
  String message = 'Kelimeyi tahmin et!';

  HarfhaneGameEngine({Random? random}) : _random = random ?? Random() {
    _startRound();
  }

  int get wordLength => round <= 5 ? 5 : 6;
  int get guessesLeft => maxGuesses - guesses.length;
  List<String> get _pool => round <= 5 ? fiveLetterWords : sixLetterWords;

  void _startRound() {
    guesses.clear();
    secondsLeft = secondsPerRound;
    roundFinished = false;
    roundWon = false;
    message = 'Kelimeyi tahmin et!';
    final available = _pool.where((w) => !_usedAnswers.contains(w)).toList();
    if (available.isEmpty) {
      // Sözlük tükenirse oyun kilitlenmesin; aynı maç içinde tekrar kullanımı önlemek için hata ver.
      throw StateError('Bu tur grubu için yeterli benzersiz kelime yok.');
    }
    answer = available[_random.nextInt(available.length)];
    _usedAnswers.add(answer);
  }

  bool isValidWord(String raw) {
    final word = normalize(raw);
    return word.length == wordLength && _pool.contains(word);
  }

  String normalize(String value) => value.trim().replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

  String? submit(String raw) {
    if (roundFinished || gameFinished) return 'Bu tur tamamlandı.';
    final word = normalize(raw);
    if (word.runes.length != wordLength) return 'Bu turda $wordLength harfli kelime gir.';
    if (!_pool.contains(word)) return 'Bu kelime örnek sözlükte bulunamadı.';
    if (guesses.any((g) => g.word == word)) return 'Bu kelimeyi zaten denedin.';

    final marks = evaluateGuess(answer, word);
    guesses.add(GuessResult(word, marks));
    if (word == answer) {
      roundWon = true;
      _finishRound('Harika! Doğru bildin.');
    } else if (guesses.length >= maxGuesses) {
      _finishRound('Deneme hakkın bitti. Kelime: $answer');
    } else {
      message = 'Güzel deneme! $guessesLeft hakkın kaldı.';
    }
    return null;
  }

  void tick() {
    if (roundFinished || gameFinished) return;
    if (secondsLeft > 0) secondsLeft--;
    if (secondsLeft == 0) _finishRound('Süre doldu! Kelime: $answer');
  }

  void _finishRound(String endMessage) {
    if (roundFinished) return;
    roundFinished = true;
    message = endMessage;
    final points = roundWon ? 100 + secondsLeft + (maxGuesses - guesses.length) * 5 : 0;
    totalScore += points;
    results.add(RoundResult(round: round, answer: answer, won: roundWon, guessesUsed: guesses.length, points: points));
  }

  bool nextRound() {
    if (!roundFinished) return false;
    if (round >= totalRounds) {
      gameFinished = true;
      return false;
    }
    round++;
    _startRound();
    return true;
  }

  static List<LetterMark> evaluateGuess(String answer, String guess) {
    final result = List<LetterMark>.filled(guess.length, LetterMark.absent);
    final remaining = <String, int>{};
    // Önce tam konum eşleşmelerini ayır.
    for (var i = 0; i < answer.length; i++) {
      if (guess[i] == answer[i]) {
        result[i] = LetterMark.correct;
      } else {
        remaining[answer[i]] = (remaining[answer[i]] ?? 0) + 1;
      }
    }
    // Sonra yalnızca kalan adet kadar yanlış konumdaki harfi işaretle.
    for (var i = 0; i < guess.length; i++) {
      if (result[i] == LetterMark.correct) continue;
      final count = remaining[guess[i]] ?? 0;
      if (count > 0) {
        result[i] = LetterMark.misplaced;
        remaining[guess[i]] = count - 1;
      }
    }
    return result;
  }
}
