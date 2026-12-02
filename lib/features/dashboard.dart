import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/routes.dart';
import '../core/ui.dart';
import 'workouts.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage(this.data, this.initialTab, {super.key});
  final QuadData data;
  final int initialTab;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late int current = widget.initialTab;
  static const tabs = ['Home', 'Discover', 'Training', 'Profile'];
  static const icons = [
    Icons.home_outlined,
    Icons.search,
    Icons.fitness_center,
    Icons.person_outline,
  ];
  String category = '';

  void selectTab(int tab) => setState(() {
    current = tab;
    if (tab != 1) category = '';
  });

  void discover(String filter) => setState(() {
    category = filter;
    current = 1;
  });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.data,
    builder: (context, _) => Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (current != 0)
              ToolBar(
                centered: true,
                title: tabs[current],
                trailing: switch (current) {
                  2 => IconButton(
                    tooltip: 'Workout calendar',
                    icon: const Icon(Icons.calendar_today_outlined),
                    onPressed: () => context.open(QuadPage.schedule, stability),
                  ),
                  3 => IconButton(
                    tooltip: 'Settings',
                    icon: const Icon(Icons.more_horiz),
                    onPressed: () => context.open(QuadPage.settings),
                  ),
                  _ => null,
                },
              ),
            Expanded(
              child: IndexedStack(
                index: current,
                children: [
                  scroll('home', HomeContent(widget.data, discover, selectTab)),
                  scroll(
                    'discover',
                    DiscoverContent(
                      widget.data,
                      category,
                      key: ValueKey(category),
                    ),
                  ),
                  scroll('training', TrainingList(widget.data)),
                  scroll('profile', ProfileContent(widget.data)),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ColoredBox(
        color: panel,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 67,
            child: Row(
              children: List.generate(tabs.length, (index) {
                final selected = index == current;
                return Expanded(
                  child: Semantics(
                    selected: selected,
                    button: true,
                    child: InkWell(
                      onTap: () => selectTab(index),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            icons[index],
                            color: selected ? cyan : muted,
                            size: 23,
                          ),
                          gap(3),
                          Text(
                            tabs[index],
                            style: type(
                              11,
                              color: selected ? cyan : muted,
                              weight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    ),
  );

  Widget scroll(String key, Widget child) => SingleChildScrollView(
    key: PageStorageKey(key),
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
    child: child,
  );
}

class HomeContent extends StatelessWidget {
  const HomeContent(this.data, this.discover, this.openTab, {super.key});
  final QuadData data;
  final ValueChanged<String> discover;
  final OpenTab openTab;

  static const categories = [
    ('Cardio', Icons.directions_run),
    ('Upper Body', Icons.fitness_center),
    ('Lower Body', Icons.accessibility_new),
    ('Core', Icons.sports_gymnastics),
    ('More', Icons.grid_view_rounded),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hi, Good Morning', style: type(13, color: muted)),
                Text(data.name, style: type(20, weight: FontWeight.w700)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => context.open(QuadPage.notifications),
            tooltip: 'Notifications',
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (data.visitedNotices.length < 2)
                  const Positioned(
                    right: 1,
                    top: 0,
                    child: Icon(Icons.circle, color: cyan, size: 7),
                  ),
              ],
            ),
          ),
        ],
      ),
      gap(15),
      Surface(
        child: Column(
          children: [
            SectionTitle(
              'Daily Activities',
              action: 'See Stats',
              onTap: () => openTab(3),
            ),
            gap(12),
            Row(
              children: [
                activity(
                  Icons.local_fire_department,
                  const Color(0xffffbe4c),
                  '430 kcal',
                  'Calories',
                ),
                activity(
                  Icons.fitness_center,
                  const Color(0xffd78cff),
                  '${8 + data.completed.length} workouts',
                  'Trainings',
                ),
                activity(Icons.timelapse, Colors.white, '20 mins', 'Durations'),
              ],
            ),
          ],
        ),
      ),
      gap(19),
      rail(
        context,
        'Continue Workout',
        const [hiit, power, yoga],
        () => openTab(2),
        progress: true,
      ),
      gap(20),
      const SectionTitle('Workout Categories'),
      gap(8),
      Row(
        children: [
          for (final (name, icon) in categories)
            Expanded(
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => discover(name == 'More' ? '' : name),
                  borderRadius: cardRadius,
                  child: Column(
                    children: [
                      SizedBox(
                        width: 56,
                        height: 55,
                        child: Surface(
                          padding: EdgeInsets.zero,
                          child: Icon(icon, size: 24),
                        ),
                      ),
                      gap(6),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type(10, color: muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      gap(20),
      rail(context, 'New Workouts', const [
        stability,
        muscular,
        burn,
      ], () => discover('')),
      gap(24),
      SizedBox(
        height: 168,
        child: ClipRRect(
          borderRadius: cardRadius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Picture('banner'),
              const Shade(
                colors: [Colors.transparent, Color(0xd522252f)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: .48,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Don’t Take it Easy, Take it Seriously',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: type(14, weight: FontWeight.w700),
                        ),
                        gap(6),
                        Text(
                          'Join more workout programs to achieve your goals',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type(11, color: muted),
                        ),
                        gap(8),
                        ActionButton(
                          'JOIN NOW',
                          () => context.open(QuadPage.membership),
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      gap(24),
      rail(context, 'Popular Workouts', const [
        battle,
        calorie,
        burn,
      ], () => discover('')),
      gap(21),
      const SectionTitle('Featured Trainers'),
      gap(8),
      TrainerRail(onTap: (name) => discover(name)),
    ],
  );

  Widget activity(IconData icon, Color color, String value, String label) =>
      Expanded(
        child: Column(
          children: [
            Icon(icon, size: 31, color: color),
            gap(5),
            Text(value, maxLines: 1, style: type(13, weight: FontWeight.w700)),
            Text(label, style: type(11, color: muted)),
          ],
        ),
      );

  Widget rail(
    BuildContext context,
    String title,
    List<Workout> workouts,
    VoidCallback onTap, {
    bool progress = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionTitle(title, action: 'See all', onTap: onTap),
      gap(7),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.hardEdge,
        child: Row(
          children: [
            for (int i = 0; i < workouts.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  right: i == workouts.length - 1 ? 0 : 16,
                ),
                child: WorkoutCard(
                  workouts[i],
                  progress: progress
                      ? data.completed[workouts[i]] ?? workouts[i].progress
                      : null,
                  onTap: () => progress
                      ? context.open(QuadPage.start, (workouts[i], 0))
                      : context.open(QuadPage.workout, workouts[i]),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

class TrainerRail extends StatelessWidget {
  const TrainerRail({super.key, required this.onTap});
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final (name, role, photo) in trainers)
          Padding(
            padding: const EdgeInsets.only(right: 13),
            child: InkWell(
              onTap: () => onTap(name),
              borderRadius: cardRadius,
              child: SizedBox(
                width: 79,
                child: Column(
                  children: [
                    ClipOval(child: Picture(photo, width: 61, height: 61)),
                    gap(5),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: type(11, weight: FontWeight.w700),
                    ),
                    Text(role, style: type(10, color: muted)),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class DiscoverContent extends StatefulWidget {
  const DiscoverContent(this.data, this.initialQuery, {super.key});
  final QuadData data;
  final String initialQuery;
  @override
  State<DiscoverContent> createState() => _DiscoverContentState();
}

class _DiscoverContentState extends State<DiscoverContent> {
  late final search = TextEditingController(text: widget.initialQuery);
  String get query => search.text.trim().toLowerCase();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void use(String value) {
    search.text = value;
    widget.data.storeSearch(value);
    FocusScope.of(context).unfocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final List<Workout> results;
    final matchingTrainers = trainers
        .where(
          (item) =>
              item.$1.toLowerCase().contains(query) ||
              item.$2.toLowerCase().contains(query),
        )
        .toList();
    if (query.isEmpty) {
      results = [stability, hiit, simpleYoga];
    } else {
      results = workoutCatalog.where((item) {
        final keywords = '${item.name} ${item.summary}';
        return keywords.toLowerCase().contains(query) ||
            (query == 'cardio' && [hiit, calorie, battle].contains(item)) ||
            (query == 'core' && [stability, yoga, simpleYoga].contains(item)) ||
            (query == 'full body workout' && item.body == 'Full Body') ||
            (query == 'bodyweight' && [hiit, burn, yoga].contains(item));
      }).toList();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabelField(
          'Workout, trainer, or equipment',
          Icons.search,
          controller: search,
          onChanged: (_) => setState(() {}),
          onSubmitted: use,
          compact: true,
        ),
        gap(20),
        if (query.isEmpty) ...[
          const SectionTitle('Recent Searches'),
          for (final item in widget.data.searches)
            InkWell(
              onTap: () => use(item),
              child: SizedBox(
                height: 43,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(item, style: type(14, color: muted)),
                    ),
                    const Icon(Icons.chevron_right, size: 18, color: muted),
                  ],
                ),
              ),
            ),
          gap(18),
        ],
        SectionTitle(
          query.isEmpty ? 'Recommend Workouts' : 'Workout Results',
          action: query.isEmpty ? null : 'Clear',
          onTap: () => setState(search.clear),
        ),
        gap(10),
        if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text('No matching workouts', style: type(14, color: muted)),
          ),
        for (final item in results) ...[
          WorkoutRow(
            item.name,
            '${item.summary} • ${item.weeks} Weeks',
            item == stability ? 'discover_ball' : item.image,
            onTap: () => context.open(QuadPage.workout, item),
          ),
          gap(16),
        ],
        if (query.isEmpty) ...[
          const SectionTitle('Recommend Trainers'),
          gap(10),
          TrainerRail(onTap: use),
        ] else if (matchingTrainers.isNotEmpty) ...[
          const SectionTitle('Trainer Results'),
          gap(10),
          for (final (name, role, photo) in matchingTrainers)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: WorkoutRow(
                name,
                role,
                photo,
                onTap: () => showTrainer(context, name, role, photo),
              ),
            ),
        ],
      ],
    );
  }

  void showTrainer(
    BuildContext context,
    String name,
    String role,
    String photo,
  ) => quadSheet<void>(
    context,
    Sheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(child: Picture(photo, width: 77, height: 77)),
          gap(12),
          Heading(name, role, align: TextAlign.center),
        ],
      ),
    ),
  );
}

class ProfileContent extends StatefulWidget {
  const ProfileContent(this.data, {super.key});
  final QuadData data;
  @override
  State<ProfileContent> createState() => _ProfileContentState();
}

class _ProfileContentState extends State<ProfileContent> {
  int period = 1;

  double measurement(PickerKind kind, double fallback) {
    final value = widget.data.details[kind];
    if (value == null) return fallback;
    final number = double.tryParse(value.split(' ').first) ?? fallback;
    if (value.endsWith('lbs')) return number * .45359237;
    if (value.endsWith('feet')) return number * 30.48;
    return number;
  }

  String ageLabel() {
    final value = widget.data.details[PickerKind.birth];
    if (value == null) return '29 y.o';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final parts = value.split(' ');
    final birth = DateTime(
      int.parse(parts[2]),
      months.indexOf(parts[1]) + 1,
      int.parse(parts[0]),
    );
    final today = DateTime.now();
    final hadBirthday = !DateTime(
      today.year,
      birth.month,
      birth.day,
    ).isAfter(today);
    return '${math.max(0, today.year - birth.year - (hadBirthday ? 0 : 1))} y.o';
  }

  @override
  Widget build(BuildContext context) {
    final weight = measurement(PickerKind.weight, 72);
    final height = measurement(PickerKind.height, 180);
    final bmi = weight / math.pow(height / 100, 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: cyan, width: 2),
                ),
                child: const ClipOval(
                  child: Picture('profile', width: 94, height: 94),
                ),
              ),
              Positioned(
                bottom: -1,
                right: -3,
                child: Material(
                  color: cyan,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Edit profile',
                    visualDensity: VisualDensity.compact,
                    onPressed: () =>
                        context.open<void>(QuadPage.settings, 'profile'),
                    icon: const Icon(Icons.edit, size: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
        gap(10),
        Text(
          widget.data.name,
          textAlign: TextAlign.center,
          style: type(23, weight: FontWeight.w700),
        ),
        Text(
          'Indonesia',
          textAlign: TextAlign.center,
          style: type(13, color: muted),
        ),
        gap(19),
        Row(
          children: [
            measure(
              widget.data.details[PickerKind.weight] ?? '72 kg',
              'Weight',
            ),
            const SizedBox(width: 10),
            measure(
              widget.data.details[PickerKind.height] ?? '180 cm',
              'Height',
            ),
            const SizedBox(width: 10),
            measure(ageLabel(), 'Age'),
          ],
        ),
        gap(16),
        Surface(
          child: Column(
            children: [
              scale(
                'Weight',
                '${compactNumber(weight)} kg',
                [const Color(0xff99e1f8), cyan, const Color(0xffd58855)],
                ['0.5', '50.4', '68.1'],
              ),
              gap(15),
              scale(
                'BMI',
                bmi.toStringAsFixed(1),
                [
                  const Color(0xff9be6a0),
                  const Color(0xff98c478),
                  const Color(0xffe59a61),
                ],
                ['0.1', '18.5', '25.0'],
              ),
              gap(11),
              Row(
                children: [
                  for (final (tone, label) in [
                    (const Color(0xff9be6a0), 'Low'),
                    (cyan, 'Normal'),
                    (const Color(0xffe59a61), 'High'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Row(
                        children: [
                          Icon(Icons.circle, size: 7, color: tone),
                          const SizedBox(width: 4),
                          Text(label, style: type(10, color: muted)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        gap(17),
        Surface(
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(child: SectionTitle('Workout Stats')),
                  const Icon(
                    Icons.local_fire_department,
                    size: 17,
                    color: Color(0xffffbe4c),
                  ),
                  Text(
                    '${3450 + widget.data.completed.length * 75} Kcal',
                    style: type(13, color: muted),
                  ),
                ],
              ),
              gap(13),
              Row(
                children: List.generate(
                  3,
                  (i) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoicePill(
                        ['Daily', 'Week', 'Month'][i],
                        selected: period == i,
                        onTap: () => setState(() => period = i),
                      ),
                    ),
                  ),
                ),
              ),
              gap(14),
              Semantics(
                label: 'Workout activity chart',
                child: SizedBox(
                  height: 103,
                  child: CustomPaint(
                    painter: ActivityChart(period),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              Row(
                children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                    .map(
                      (day) => Expanded(
                        child: Center(
                          child: Text(day, style: type(11, color: muted)),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget measure(String value, String label) => Expanded(
    child: Surface(
      padding: const EdgeInsets.all(13),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type(19, weight: FontWeight.w700),
          ),
          Text(label, style: type(12, color: muted)),
        ],
      ),
    ),
  );

  Widget scale(
    String title,
    String value,
    List<Color> shades,
    List<String> labels,
  ) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: Text(title, style: type(14, weight: FontWeight.w700)),
          ),
          Text(value, style: type(14, weight: FontWeight.w700)),
        ],
      ),
      gap(7),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          height: 5,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < shades.length; i++)
                Expanded(
                  flex: i == 2 ? 3 : 2,
                  child: ColoredBox(color: shades[i]),
                ),
            ],
          ),
        ),
      ),
      gap(4),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: labels
            .map((label) => Text(label, style: type(10, color: muted)))
            .toList(),
      ),
    ],
  );
}

class ActivityChart extends CustomPainter {
  const ActivityChart(this.period);
  final int period;
  static const curves = [
    [.61, .47, .62, .26, .41, .55, .2],
    [.57, .26, .61, .74, .25, .19, .47],
    [.74, .65, .53, .69, .32, .23, .35],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final values = curves[period];
    final dx = size.width / (values.length - 1);
    final grid = Paint()..color = stroke;
    for (int i = 0; i < values.length; i++) {
      canvas.drawLine(Offset(i * dx, 0), Offset(i * dx, size.height), grid);
    }
    final line = Path()..moveTo(0, values.first * size.height);
    for (int i = 1; i < values.length; i++) {
      final mid = (i - .5) * dx;
      line.cubicTo(
        mid,
        values[i - 1] * size.height,
        mid,
        values[i] * size.height,
        i * dx,
        values[i] * size.height,
      );
    }
    final fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x4500b5ee), Colors.transparent],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = cyan
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(ActivityChart oldDelegate) => oldDelegate.period != period;
}
