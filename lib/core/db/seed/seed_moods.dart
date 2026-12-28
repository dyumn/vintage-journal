/// The 8 default moods (plan §3.2-6). Scores descend in display order so
/// the Mood Score graph reads high = good. Colors are pastel, as in the
/// reference mood calendar.
class MoodSeed {
  const MoodSeed(this.id, this.label, this.iconKey, this.colorHex, this.score);

  final int id;
  final String label;
  final String iconKey;
  final String colorHex;
  final int score;
}

const List<MoodSeed> seedMoods = [
  MoodSeed(1, 'Joy', 'joy', '#B8E3C5', 100),
  MoodSeed(2, 'Satisfied', 'satisfied', '#F7D9B8', 85),
  MoodSeed(3, 'Not bad', 'not_bad', '#F6ECB8', 70),
  MoodSeed(4, 'So-so', 'so_so', '#EDE9D9', 55),
  MoodSeed(5, 'Depressed', 'depressed', '#C9D4F0', 40),
  MoodSeed(6, 'Sad', 'sad', '#DCCFF2', 30),
  MoodSeed(7, 'Unhappy', 'unhappy', '#D9CFCF', 20),
  MoodSeed(8, 'Angry', 'angry', '#F2C6C6', 10),
];
