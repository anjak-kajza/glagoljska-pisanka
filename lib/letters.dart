class GlagoliticLetter {
  /// Malo glagoljsko slovo (Unicode U+2C30..U+2C4E).
  final String glagolitic;

  /// Hrvatsko latinično slovo.
  final String latin;

  /// Konkretna riječ koja počinje tim slovom.
  final String word;

  /// Slika prikazana uz riječ (emoji u prototipu).
  final String emoji;

  const GlagoliticLetter(this.glagolitic, this.latin, this.word, this.emoji);
}

/// Hrvatski abecedni redoslijed. Jedna kartica po glagoljskom znaku.
/// Napomena: j i đ dijele isti znak (đerv), pa đ nema zasebnu karticu.
const List<GlagoliticLetter> kLetters = [
  GlagoliticLetter('ⰰ', 'A', 'auto', '🚗'),
  GlagoliticLetter('ⰱ', 'B', 'balon', '🎈'),
  GlagoliticLetter('ⱌ', 'C', 'cvijet', '🌸'),
  GlagoliticLetter('ⱍ', 'Č', 'čokolada', '🍫'),
  GlagoliticLetter('ⱋ', 'Ć', 'ćuk', '🦉'),
  GlagoliticLetter('ⰴ', 'D', 'drvo', '🌳'),
  GlagoliticLetter('ⰵ', 'E', 'ekran', '📱'),
  GlagoliticLetter('ⱇ', 'F', 'frizbi', '🥏'),
  GlagoliticLetter('ⰳ', 'G', 'gljiva', '🍄'),
  GlagoliticLetter('ⱈ', 'H', 'hobotnica', '🐙'),
  GlagoliticLetter('ⰹ', 'I', 'igračka', '🧸'),
  GlagoliticLetter('ⰼ', 'J', 'jabuka', '🍎'),
  GlagoliticLetter('ⰽ', 'K', 'kuća', '🏠'),
  GlagoliticLetter('ⰾ', 'L', 'lopta', '⚽'),
  GlagoliticLetter('ⰿ', 'M', 'mačka', '🐱'),
  GlagoliticLetter('ⱀ', 'N', 'nos', '👃'),
  GlagoliticLetter('ⱁ', 'O', 'olovka', '✏️'),
  GlagoliticLetter('ⱂ', 'P', 'pas', '🐶'),
  GlagoliticLetter('ⱃ', 'R', 'riba', '🐟'),
  GlagoliticLetter('ⱄ', 'S', 'sunce', '☀️'),
  GlagoliticLetter('ⱎ', 'Š', 'šuma', '🌲'),
  GlagoliticLetter('ⱅ', 'T', 'torba', '👜'),
  GlagoliticLetter('ⱆ', 'U', 'uho', '👂'),
  GlagoliticLetter('ⰲ', 'V', 'voda', '💧'),
  GlagoliticLetter('ⰸ', 'Z', 'zub', '🦷'),
  GlagoliticLetter('ⰶ', 'Ž', 'žaba', '🐸'),
];
