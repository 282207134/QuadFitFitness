import 'package:flutter/foundation.dart';

class Workout {
  const Workout(
    this.name,
    this.body,
    this.level,
    this.weeks,
    this.image, {
    this.progress = 0,
    this.free = true,
  });
  final String name, body, level, image;
  final int weeks, progress;
  final bool free;
  String get summary => '$body • $level';
}

const stability = Workout(
  'Stability Ball Workout',
  'Full Body',
  'Medium',
  2,
  'stability',
);
const hiit = Workout(
  'HIIT Adaptive Training',
  'Upper Body',
  'Low',
  1,
  'hiit',
  progress: 25,
);
const power = Workout(
  'Power Body Workout',
  'Lower Body',
  'Medium',
  2,
  'power',
  progress: 25,
);
const yoga = Workout(
  'Peaceful Yoga Training',
  'Full Body',
  'Low',
  1,
  'yoga',
  progress: 25,
);
const muscular = Workout(
  'Muscular Workout',
  'Upper Body',
  'Medium',
  4,
  'muscular',
  progress: 75,
);
const burn = Workout('Butty Burn Workout', 'Lower Body', 'Easy', 1, 'burn');
const battle = Workout(
  'Battle Rope Workout',
  'Upper Body',
  'Medium',
  4,
  'battle',
  free: false,
);
const calorie = Workout('Calorie Burn Workout', 'Full Body', 'Low', 4, 'burn');
const powerYoga = Workout(
  'Power Yoga Workout',
  'Full Body',
  'Medium',
  2,
  'power_yoga',
  progress: 25,
);
const simpleYoga = Workout(
  'Simple Yoga Training',
  'Full Body',
  'Low',
  1,
  'yoga',
);

const workoutCatalog = [
  stability,
  hiit,
  simpleYoga,
  muscular,
  power,
  yoga,
  burn,
  battle,
  calorie,
  powerYoga,
];

class Exercise {
  const Exercise(this.name, this.subtitle, this.image, this.seconds);
  final String name, subtitle, image;
  final int seconds;
}

const exercises = [
  Exercise('Warming Up', '30 reps / 1.5 mins', 'warmup', 90),
  Exercise('Stability Ball Squat', '20 reps / 1 min', 'squat', 60),
  Exercise('Stability Ball V-Up', '10 reps / 20 secs', 'vup', 20),
  Exercise('Stability Ball Seated Press', '90 reps / 2 mins', 'press', 120),
];

const trainers = [
  ('Edward W.', 'HIIT', 'edward'),
  ('Rich Errol', 'Strength', 'rich'),
  ('Elliana R.', 'Yoga', 'elliana'),
  ('Jhonny Evan', 'Boxing', 'jhonny'),
  ('Stefany', 'Cardio', 'stefany'),
];

const notices = [
  ('It’s Time to Workout', 'Remember, yesterday you said tomorrow'),
  (
    'Finish What You Started',
    'Your Stability Ball Workout is still not finished yet',
  ),
  ('30% OFF for Gold Membership Plan', 'Limited time offer, grab it now'),
  ('Workout Recommend for You', 'Stability Ball Workout is suitable for you'),
  ('Don’t Miss It!', 'You almost miss your workout program. Start Now!'),
  (
    'Start Your Day with Simple Workouts',
    'Find various of workouts that simple',
  ),
  ('Let’s Start', 'Begin your workout today'),
];

enum PickerKind {
  birth('Date of Birth', 'What’s Your Birth Date?'),
  gender('Gender', 'What’s Your Gender?'),
  weight('Weight', 'What’s Your Weight?'),
  height('Height', 'What’s Your Height?');

  const PickerKind(this.label, this.title);
  final String label, title;
}

class QuadData extends ChangeNotifier {
  String name = 'Jonathan Fritz';
  String email = '';
  bool push = true;
  bool reminders = true;
  bool membership = false;
  final details = <PickerKind, String>{};
  final visitedNotices = <int>{};
  final schedule = <Workout, ({DateTime start, DateTime end})>{};
  final completed = <Workout, int>{};
  final searches = ['Bodyweight', 'Full Body Workout', 'Rich Errol'];

  void editProfile(String value, Map<PickerKind, String> selections) {
    if (value.trim().isNotEmpty) name = value.trim();
    details.addAll(selections);
    notifyListeners();
  }

  void planWorkout(Workout workout, DateTime start, DateTime end) {
    schedule[workout] = (start: start, end: end);
    notifyListeners();
  }

  void finishExercise(Workout workout, int index) {
    final progress = ((index + 1) * 100 / exercises.length).round();
    if (progress > (completed[workout] ?? 0)) {
      completed[workout] = progress;
      notifyListeners();
    }
  }

  void markNotice(int index) {
    visitedNotices.add(index);
    notifyListeners();
  }

  void storeSearch(String input) {
    final query = input.trim();
    if (query.isEmpty) return;
    searches.removeWhere((entry) => entry.toLowerCase() == query.toLowerCase());
    searches.insert(0, query);
    if (searches.length > 5) searches.removeLast();
    notifyListeners();
  }

  void setMembership() {
    membership = true;
    notifyListeners();
  }

  void setNotification({required bool reminder, required bool value}) {
    if (reminder) {
      reminders = value;
    } else {
      push = value;
    }
    notifyListeners();
  }
}

typedef OpenTab = void Function(int tab);
