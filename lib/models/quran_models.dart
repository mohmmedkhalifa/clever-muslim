class Ayah {
  final int index;
  final String text;
  final String? bismillah;

  Ayah({
    required this.index,
    required this.text,
    this.bismillah,
  });
}

class Surah {
  final int index;
  final String name;
  final List<Ayah> ayahs;

  Surah({
    required this.index,
    required this.name,
    required this.ayahs,
  });

  int get totalAyahs => ayahs.length;
}
