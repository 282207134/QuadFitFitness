import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/routes.dart';
import '../core/ui.dart';

class WorkoutCard extends StatelessWidget {
  const WorkoutCard(
    this.workout, {
    super.key,
    required this.onTap,
    this.progress,
    this.large = false,
  });
  final Workout workout;
  final VoidCallback onTap;
  final int? progress;
  final bool large;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: large ? double.infinity : 238,
    height: large ? 167 : 136,
    child: Material(
      borderRadius: cardRadius,
      clipBehavior: Clip.antiAlias,
      color: panel,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Picture(workout.image),
            const Shade(
              colors: [Colors.transparent, Color(0xe822252f)],
              stops: [.2, 1],
            ),
            if (progress == null && workout.free)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: cyan,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('Free', style: type(11, weight: FontWeight.w700)),
                ),
              ),
            Positioned(
              bottom: 13,
              left: 13,
              right: 13,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          workout.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type(15, weight: FontWeight.w700),
                        ),
                        gap(2),
                        Text(
                          '${workout.summary}${progress == null ? ' • ${workout.weeks} Weeks' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type(11, color: muted),
                        ),
                      ],
                    ),
                  ),
                  if (progress case final value?) ProgressRing(value),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class WorkoutRow extends StatelessWidget {
  const WorkoutRow(
    this.title,
    this.subtitle,
    this.image, {
    super.key,
    this.onTap,
    this.trailing,
    this.selected = false,
    this.large = true,
  });
  final String title, subtitle, image;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool selected, large;

  @override
  Widget build(BuildContext context) => Surface(
    color: selected ? panel : elevated,
    border: selected ? cyan : stroke,
    onTap: onTap,
    padding: EdgeInsets.all(large ? 15 : 10),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Picture(image, width: 64, height: 64),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: type(14, weight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: type(11, color: muted),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class ProgramPage extends StatefulWidget {
  const ProgramPage(this.workout, {super.key});
  final Workout workout;

  @override
  State<ProgramPage> createState() => _ProgramPageState();
}

class _ProgramPageState extends State<ProgramPage> {
  bool expanded = false, saved = false;
  int week = 0;
  Workout get workout => widget.workout;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: math.max(24, MediaQuery.paddingOf(context).bottom),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 274,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Picture(workout.image),
                      const Shade(
                        colors: [Color(0x5022252f), Colors.transparent, canvas],
                        stops: [0, .4, 1],
                      ),
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: 11,
                        child: Heading(
                          workout.name,
                          '1.245 people join this program',
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: gutters,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          metric('12', 'Workouts'),
                          const SizedBox(width: 8),
                          metric('${workout.weeks}', 'Weeks'),
                          const SizedBox(width: 8),
                          metric(workout.level, 'Difficulty'),
                        ],
                      ),
                      gap(24),
                      const SectionTitle('Overview'),
                      gap(8),
                      Text.rich(
                        TextSpan(
                          style: type(13, color: muted),
                          children: [
                            TextSpan(
                              text: expanded
                                  ? 'You know them, you’ve used them, you probably have one collecting dust in your basement right now. Build strength and balance with this guided workout program. '
                                  : 'You know them, you’ve used them, you probably have one collecting dust in your basement rig… ',
                            ),
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => expanded = !expanded),
                                child: Text(
                                  expanded ? 'Read Less' : 'Read More',
                                  style: type(
                                    13,
                                    color: cyan,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      gap(8),
                      info('Trainer', 'Edward William', image: 'edward'),
                      info('Average Duration', '20 Minutes'),
                      info('Equipments', 'Ball'),
                      gap(20),
                      SectionTitle(
                        'Workout Schedule',
                        action: 'See Calendar',
                        onTap: add,
                      ),
                      gap(8),
                      Row(
                        children: List.generate(
                          4,
                          (i) => Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: i == 3 ? 0 : 6),
                              child: ChoicePill(
                                'Week ${i + 1}',
                                selected: i == week,
                                onTap: () => setState(() => week = i),
                              ),
                            ),
                          ),
                        ),
                      ),
                      gap(12),
                      for (var i = 0; i < exercises.length; i++) ...[
                        WorkoutRow(
                          exercises[i].name,
                          exercises[i].subtitle,
                          exercises[i].image,
                          onTap: () =>
                              context.open(QuadPage.start, (workout, i)),
                        ),
                        gap(15),
                      ],
                      ActionButton('ADD PROGRAM', add),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: safe,
            left: 0,
            right: 0,
            child: ToolBar(
              title: 'Program Details',
              leading: Icons.arrow_back,
              onBack: () => context.backOr(QuadPage.home),
              trailing: IconButton(
                icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                tooltip: saved ? 'Remove bookmark' : 'Bookmark',
                onPressed: () => setState(() => saved = !saved),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void add() => context.open(QuadPage.schedule, workout);

  Widget metric(String value, String label) => Expanded(
    child: Surface(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type(16, weight: FontWeight.w700),
          ),
          Text(label, style: type(11, color: muted)),
        ],
      ),
    ),
  );

  Widget info(String label, String value, {String? image}) => Container(
    height: 32,
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: stroke)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: type(13, weight: FontWeight.w700)),
        ),
        if (image != null)
          ClipOval(child: Picture(image, width: 18, height: 18)),
        if (image != null) const SizedBox(width: 5),
        Text(value, style: type(13, color: muted)),
      ],
    ),
  );
}

class SchedulePage extends StatefulWidget {
  const SchedulePage(
    this.workout,
    this.data, {
    super.key,
    required this.preview,
  });
  final Workout workout;
  final QuadData data;
  final bool preview;
  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  static const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  late final today = widget.preview
      ? DateTime(2021, 9, 5)
      : DateUtils.dateOnly(DateTime.now());
  late final existing = widget.data.schedule[widget.workout];
  late final anchor = existing?.start ?? today;
  late DateTime start = widget.preview ? DateTime(2021, 9, 8) : anchor;
  late DateTime end = widget.preview
      ? DateTime(2021, 9, 22)
      : existing?.end ?? anchor;
  bool choosingEnd = false;

  void pick(DateTime day) => setState(() {
    if (!choosingEnd) {
      start = day;
      end = day;
    } else if (day.isBefore(start)) {
      end = start;
      start = day;
    } else {
      end = day;
    }
    choosingEnd = !choosingEnd;
  });

  @override
  Widget build(BuildContext context) => Screen(
    toolbar: ToolBar(
      title: 'Select Schedule',
      leading: Icons.close,
      onBack: () => context.backOr(QuadPage.workout),
    ),
    footer: ActionButton('ADD PROGRAM', () {
      widget.data.planWorkout(widget.workout, start, end);
      context.replace(QuadPage.success);
    }),
    child: Column(
      children: [
        gap(16),
        for (int i = 0; i < 12; i++)
          calendar(DateTime(anchor.year, anchor.month + i)),
      ],
    ),
  );

  Widget calendar(DateTime month) {
    final offset = month.weekday % 7;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final rows = ((offset + days) / 7).ceil();

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${months[month.month - 1]} ${month.year}',
            style: type(16, weight: FontWeight.w700),
          ),
          gap(10),
          Row(
            children: [
              for (final day in [
                'Sun',
                'Mon',
                'Tue',
                'Wed',
                'Thu',
                'Fri',
                'Sat',
              ])
                Expanded(
                  child: Center(
                    child: Text(day, style: type(12, color: muted)),
                  ),
                ),
            ],
          ),
          gap(5),
          for (int line = 0; line < rows; line++)
            Row(
              children: [
                for (int column = 0; column < 7; column++)
                  dayCell(
                    DateTime(
                      month.year,
                      month.month,
                      line * 7 + column - offset + 1,
                    ),
                    month.month,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget dayCell(DateTime day, int month) {
    final inMonth = day.month == month;
    final starts = inMonth && DateUtils.isSameDay(day, start);
    final ends = inMonth && DateUtils.isSameDay(day, end);
    final active = starts || ends;
    final isRange =
        inMonth && !day.isBefore(start) && !day.isAfter(end) && start != end;
    final enabled = inMonth && !day.isBefore(today);
    return Expanded(
      child: Semantics(
        selected: active,
        label: '${months[day.month - 1]} ${day.day}, ${day.year}',
        child: InkWell(
          onTap: enabled ? () => pick(day) : null,
          borderRadius: BorderRadius.circular(26),
          child: SizedBox(
            height: 37,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (isRange)
                  Align(
                    alignment: starts
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: active ? .5 : 1,
                      child: const SizedBox(
                        height: 29,
                        child: ColoredBox(color: Color(0x4000b5ee)),
                      ),
                    ),
                  ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? cyan : Colors.transparent,
                  ),
                  child: Text(
                    '${day.day}',
                    style: type(
                      14,
                      color: (enabled || day.month == month)
                          ? Colors.white
                          : quiet,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TrainingList extends StatelessWidget {
  const TrainingList(this.data, {super.key});
  final QuadData data;

  @override
  Widget build(BuildContext context) {
    final workouts = {...data.schedule.keys, muscular, powerYoga, hiit};
    return Column(
      children: [
        for (final workout in workouts) ...[
          Surface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                WorkoutCard(
                  workout,
                  large: true,
                  progress: data.completed[workout] ?? workout.progress,
                  onTap: () => context.open(QuadPage.start, (workout, 0)),
                ),
                InkWell(
                  onTap: () => context.open(QuadPage.schedule, workout),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 9),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Workout Schedule',
                            style: type(13, weight: FontWeight.w700),
                          ),
                        ),
                        for (var day = 0; day < 7; day++)
                          Padding(
                            padding: const EdgeInsets.only(left: 11),
                            child: Column(
                              children: [
                                Text(
                                  'SMTWTFS'[day],
                                  style: type(10, color: muted),
                                ),
                                gap(3),
                                Icon(
                                  Icons.circle,
                                  size: 5,
                                  color: scheduled(workout, day)
                                      ? cyan
                                      : quiet.withValues(alpha: .35),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          gap(16),
        ],
      ],
    );
  }

  bool scheduled(Workout workout, int day) {
    final dates = data.schedule[workout];
    if (dates == null) return [2, 4, 6].contains(day);
    final offset = (day - dates.start.weekday % 7 + 7) % 7;
    return !DateUtils.addDaysToDate(dates.start, offset).isAfter(dates.end);
  }
}

class PlayerPage extends StatefulWidget {
  const PlayerPage(
    this.workout,
    this.data, {
    super.key,
    this.initialExercise = 0,
    this.started = false,
    this.preview = false,
  });
  final Workout workout;
  final QuadData data;
  final int initialExercise;
  final bool started, preview;

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  Timer? timer;
  late int index = widget.initialExercise;
  late bool begun = widget.started;
  bool playing = false;
  int elapsed = 0;
  Exercise get exercise => exercises[index];

  @override
  void initState() {
    super.initState();
    if (begun && !widget.preview) toggle();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void toggle() {
    if (playing) {
      timer?.cancel();
      setState(() => playing = false);
      return;
    }
    if (elapsed == exercise.seconds) elapsed = 0;
    setState(() {
      playing = true;
      begun = true;
    });
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => elapsed++);
      if (elapsed >= exercise.seconds) {
        widget.data.finishExercise(widget.workout, index);
        toggle();
      }
    });
  }

  void jump(int next) {
    if (next == index || next < 0 || next >= exercises.length) return;
    setState(() {
      index = next;
      elapsed = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Picture(
            widget.workout == stability ? 'player' : widget.workout.image,
          ),
          const Shade(
            colors: [Color(0x4022252f), Colors.transparent, canvas],
            stops: [0, .32, 1],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: inset.top),
              child: ToolBar(
                title: widget.workout.name,
                leading: Icons.arrow_back,
                onBack: () => context.backOr(QuadPage.training),
                trailing: Text(
                  minuteClock(elapsed),
                  style: type(14, weight: FontWeight.w700),
                ),
              ),
            ),
          ),
          if (!begun)
            Align(
              alignment: const Alignment(0, -.1),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: toggle,
                    tooltip: 'Begin Workout',
                    iconSize: 96,
                    icon: const Icon(
                      Icons.play_circle_outline,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Begin Workout',
                    style: type(19, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          Positioned(
            left: 24,
            right: 0,
            bottom: math.max(inset.bottom, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (begun)
                  Padding(
                    padding: const EdgeInsets.only(right: 24),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: playing ? 'Pause' : 'Play',
                          padding: EdgeInsets.zero,
                          onPressed: toggle,
                          icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                        ),
                        Text(minuteClock(elapsed), style: type(12)),
                        Expanded(
                          child: Slider(
                            value: elapsed.toDouble(),
                            max: exercise.seconds.toDouble(),
                            onChanged: (value) {
                              if (playing &&
                                  value.round() == exercise.seconds) {
                                toggle();
                              }
                              setState(() => elapsed = value.round());
                            },
                          ),
                        ),
                        Text(
                          elapsed == 0 &&
                                  index == 0 &&
                                  widget.preview &&
                                  widget.started
                              ? '00:00'
                              : minuteClock(exercise.seconds),
                          style: type(12),
                        ),
                        IconButton(
                          tooltip: 'Next exercise',
                          onPressed: index == exercises.length - 1
                              ? null
                              : () => jump(index + 1),
                          icon: const Icon(Icons.skip_next),
                        ),
                      ],
                    ),
                  ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(
                      exercises.length,
                      (i) => Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: SizedBox(
                          width: 238,
                          child: WorkoutRow(
                            exercises[i].name,
                            exercises[i].subtitle,
                            exercises[i].image,
                            selected: index == i,
                            onTap: () => jump(i),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
