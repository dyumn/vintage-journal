/// One Inspiration category with its reflection prompts (plan §3.2-4).
class InspirationSeed {
  const InspirationSeed(this.id, this.category, this.prompts);

  final int id;
  final String category;
  final List<String> prompts;
}

/// The 5 Inspiration categories, 8-9 prompts each.
const List<InspirationSeed> inspirationCategories = [
  InspirationSeed(101, 'Study', [
    'What did I understand today that was fuzzy yesterday?',
    'Which study method actually worked for me this week?',
    'What topic keeps pulling my attention back?',
    'Where did I get stuck, and what would unstuck me?',
    'What is one thing I can teach someone else after today?',
    'How did my focus feel during my best session today?',
    'What distraction cost me the most time, and how can I shrink it?',
    'What am I proud of in my studies lately?',
    'What will my next study session look like, ideally?',
  ]),
  InspirationSeed(102, 'Work', [
    'What did I get done today that actually mattered?',
    'Which task kept slipping, and why?',
    'Who helped me today, and how can I thank them?',
    'What is one thing I would do differently in tomorrow\'s meeting?',
    'Where did I waste energy, and what would protect it?',
    'What skill did I use today that I want to sharpen?',
    'What made me proud at work this week?',
    'What is one small win from today?',
    'What does a good workday look like for me?',
  ]),
  InspirationSeed(103, 'Life', [
    'What small moment today made me smile?',
    'What did I notice on my way somewhere today?',
    'Who did I spend time with, and how did it feel?',
    'What is something I am looking forward to?',
    'What did I eat or drink that I truly enjoyed?',
    'What is one thing I want to remember about this week?',
    'Where did I feel most at ease today?',
    'What have I been putting off that I could start tomorrow?',
    'What is going well in my life right now?',
  ]),
  InspirationSeed(104, 'Emotions', [
    'How am I feeling right now, in three words?',
    'What triggered the strongest emotion today?',
    'Which emotion am I avoiding, and why?',
    'What helped me feel calmer recently?',
    'Who or what drains my energy, and who refills it?',
    'What am I anxious about, and is it within my control?',
    'What am I grateful for today?',
    'When did I last laugh without holding back?',
    'What would I tell a friend who felt the way I do now?',
  ]),
  InspirationSeed(105, 'Sports', [
    'How did my body feel during today\'s movement?',
    'What workout did I enjoy most this week, and why?',
    'What progress, however small, can I notice?',
    'Where am I still stiff, sore or tired?',
    'What is one habit that keeps me consistent?',
    'What is my next small goal?',
    'What did I do well in my last session?',
    'How did exercise change my mood today?',
  ]),
];
