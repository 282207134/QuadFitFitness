import 'dart:async';

import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/routes.dart';
import '../core/ui.dart';

String? emailError(String? input) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(input?.trim() ?? '')
    ? null
    : 'Enter a valid email address';

String? passwordError(String? input) =>
    (input?.length ?? 0) >= 8 ? null : 'Must be at least 8 characters';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.preview});
  final bool preview;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    if (!widget.preview) {
      timer = Timer(const Duration(milliseconds: 1250), next);
    }
  }

  void next() {
    if (mounted) context.replace(QuadPage.introOne);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: GestureDetector(
      onTap: next,
      behavior: HitTestBehavior.opaque,
      child: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            const Center(
              child: Padding(
                padding: gutters,
                child: Picture('logo_mark', width: 363, fit: BoxFit.contain),
              ),
            ),
            const Center(
              child: Picture(
                'logo',
                width: 148,
                height: 41,
                fit: BoxFit.contain,
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(
                  '© QuadFit Company 2021',
                  style: type(14, color: muted),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class IntroPage extends StatefulWidget {
  const IntroPage(this.initialPage, {super.key});
  final int initialPage;

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  static const cards = [
    (
      'Workout On Your Terms',
      'Thousands of workout programs coached by professional trainers',
    ),
    (
      'Get Fit Don’t Quit',
      'Find workout that suit for you at home or at fitness studio',
    ),
    (
      'Energize Your Life',
      'Take workout anywhere & anywhen with your virtual fitness buddy',
    ),
  ];

  late int current = widget.initialPage;
  late final pages = PageController(
    initialPage: current,
    viewportFraction: .93,
  );

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          gap(16),
          Expanded(
            child: PageView.builder(
              controller: pages,
              itemCount: cards.length,
              onPageChanged: (value) => setState(() => current = value),
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ClipRRect(
                  borderRadius: cardRadius,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Picture('intro${index + 1}'),
                      const Shade(
                        colors: [
                          Colors.transparent,
                          Colors.transparent,
                          Color(0xf5000000),
                        ],
                        stops: [0, .55, 1],
                      ),
                      Positioned(
                        left: 14,
                        right: 14,
                        bottom: 26,
                        child: Heading(
                          cards[index].$1,
                          cards[index].$2,
                          align: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          gap(12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              cards.length,
              (i) => Semantics(
                label: 'Introduction ${i + 1}',
                selected: i == current,
                button: true,
                child: InkWell(
                  onTap: () => pages.animateToPage(
                    i,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOut,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 7,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: i == current ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == current ? cyan : stroke,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          gap(20),
          Padding(
            padding: gutters,
            child: ActionButton(
              'GET STARTED',
              () => context.replace(QuadPage.login),
            ),
          ),
          gap(24),
        ],
      ),
    ),
  );
}

enum CredentialsKind { login, account, forgot, password }

class CredentialsPage extends StatefulWidget {
  const CredentialsPage(
    this.kind,
    this.data, {
    super.key,
    this.preview = false,
  });
  final CredentialsKind kind;
  final QuadData data;
  final bool preview;

  @override
  State<CredentialsPage> createState() => _CredentialsPageState();
}

class _CredentialsPageState extends State<CredentialsPage> {
  final form = GlobalKey<FormState>();
  late final email = TextEditingController(
    text: widget.preview && widget.kind == CredentialsKind.account
        ? 'jonathan@website.com'
        : '',
  );
  final secret = TextEditingController();
  bool agreed = false;

  CredentialsKind get kind => widget.kind;

  @override
  void dispose() {
    email.dispose();
    secret.dispose();
    super.dispose();
  }

  void submit() {
    FocusScope.of(context).unfocus();
    if (!form.currentState!.validate()) return;
    if (kind == CredentialsKind.account && !agreed) {
      message('Accept the terms and privacy policy to continue.');
      return;
    }
    switch (kind) {
      case CredentialsKind.login:
        widget.data.email = email.text.trim();
        context.reset(QuadPage.home);
      case CredentialsKind.account:
        widget.data.email = email.text.trim();
        context.open(QuadPage.personal);
      case CredentialsKind.forgot:
        context.open(QuadPage.email);
      case CredentialsKind.password:
        context.reset(QuadPage.login);
    }
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget emailField([String label = 'Email']) => LabelField(
    label,
    Icons.email_outlined,
    controller: email,
    keyboard: TextInputType.emailAddress,
    validator: emailError,
  );

  Widget secretField([String label = 'Password']) => LabelField(
    label,
    Icons.lock_outline,
    controller: secret,
    password: true,
    validator: passwordError,
  );

  @override
  Widget build(BuildContext context) {
    final content = Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          switch (kind) {
            CredentialsKind.login => const Heading(
              'Login to Your Account',
              'Welcome back, it’s never too late to feel great.',
            ),
            CredentialsKind.account => const Heading(
              'Create an Account',
              'Your credential for signing in to your account',
            ),
            CredentialsKind.forgot => const Heading(
              'Reset Password',
              'Enter the email address associated with your account and we will send an email with instructions to reset your password.',
            ),
            CredentialsKind.password => const Heading(
              'Create New Password',
              'Your new password must be different from your previous used password.',
            ),
          },
          gap(24),
          if (kind != CredentialsKind.password)
            emailField(
              kind == CredentialsKind.forgot ? 'Email Address' : 'Email',
            ),
          if (kind == CredentialsKind.login ||
              kind == CredentialsKind.account) ...[
            gap(16),
            secretField(),
          ],
          if (kind == CredentialsKind.login) ...[
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => context.open(QuadPage.forgot),
                child: Text('Forgot Password?', style: type(13, color: cyan)),
              ),
            ),
            gap(10),
            ActionButton('LOGIN', submit),
            gap(14),
            ActionButton(
              'LOGIN WITH GOOGLE',
              () => context.open(QuadPage.error),
              outline: true,
            ),
          ],
          if (kind == CredentialsKind.account) ...[
            gap(16),
            LabelField(
              'Phone Number',
              Icons.phone_android,
              keyboard: TextInputType.phone,
              validator: (v) {
                final value = (v ?? '').replaceAll(RegExp(r'\D'), '');
                return value.length >= 7 && value.length <= 15
                    ? null
                    : 'Enter a valid phone number';
              },
            ),
            gap(14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  height: 28,
                  child: Checkbox(
                    value: agreed,
                    onChanged: (value) =>
                        setState(() => agreed = value ?? false),
                    visualDensity: VisualDensity.compact,
                    activeColor: cyan,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => agreed = !agreed),
                    child: Text.rich(
                      TextSpan(
                        style: type(13, color: muted),
                        children: [
                          const TextSpan(
                            text: 'By joining QuadFit, you agree with our ',
                          ),
                          TextSpan(
                            text: 'Terms of Services',
                            style: type(13, color: cyan),
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy.',
                            style: type(13, color: cyan),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (kind == CredentialsKind.password) ...[
            secretField('New Password'),
            gap(5),
            Text(
              'Must be at least 8 characters',
              style: type(12, color: muted),
            ),
            gap(16),
            LabelField(
              'Confirm New Password',
              Icons.lock_outline,
              password: true,
              validator: (value) =>
                  value == secret.text && secret.text.isNotEmpty
                  ? null
                  : 'Passwords must match',
            ),
            gap(5),
            Text(
              'Must be at least 8 characters',
              style: type(12, color: muted),
            ),
          ],
        ],
      ),
    );

    if (kind == CredentialsKind.login) {
      final top = MediaQuery.paddingOf(context).top;
      return Screen(
        padding: EdgeInsets.zero,
        footer: GestureDetector(
          onTap: () => context.open(QuadPage.account),
          child: Center(
            child: Text.rich(
              TextSpan(
                style: type(14, color: muted),
                children: [
                  const TextSpan(text: 'Don’t have an account? '),
                  TextSpan(
                    text: 'Sign Up',
                    style: type(14, color: cyan, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 203 - top,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const Picture('login', alignment: Alignment.topCenter),
                  const Shade(
                    colors: [Colors.transparent, canvas],
                    stops: [.42, 1],
                  ),
                  Center(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: top / 2),
                      child: const Picture(
                        'logo',
                        width: 148,
                        height: 41,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            gap(24),
            Padding(padding: gutters, child: content),
          ],
        ),
      );
    }

    return Screen(
      toolbar: kind == CredentialsKind.account
          ? const SignupBar(1)
          : ToolBar(
              leading: kind == CredentialsKind.password
                  ? Icons.close
                  : Icons.arrow_back,
              onBack: () => context.backOr(QuadPage.login),
            ),
      footer: ActionButton(switch (kind) {
        CredentialsKind.account => 'NEXT',
        CredentialsKind.forgot => 'SEND INSTRUCTIONS',
        _ => 'RESET PASSWORD',
      }, submit),
      child: Padding(padding: const EdgeInsets.only(top: 16), child: content),
    );
  }
}

class SignupBar extends StatelessWidget {
  const SignupBar(this.step, {super.key});
  final int step;

  @override
  Widget build(BuildContext context) => ToolBar(
    title: 'Sign Up',
    leading: Icons.arrow_back,
    onBack: () => context.backOr(QuadPage.login),
    trailing: Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Row(
        children: List.generate(3, (i) {
          final active = i + 1 == step;
          return Container(
            margin: const EdgeInsets.only(left: 8),
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active
                  ? cyan
                  : i + 1 < step
                  ? panel
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: active ? cyan : stroke),
            ),
            child: Text(
              '${i + 1}',
              style: type(
                13,
                weight: FontWeight.w700,
                color: active ? Colors.white : quiet,
              ),
            ),
          );
        }),
      ),
    ),
  );
}

class PersonalPage extends StatefulWidget {
  const PersonalPage(this.data, {super.key, this.previewPicker});
  final QuadData data;
  final PickerKind? previewPicker;

  @override
  State<PersonalPage> createState() => _PersonalPageState();
}

class _PersonalPageState extends State<PersonalPage> {
  late final name = TextEditingController(
    text: widget.data.name == 'Jonathan Fritz' ? '' : widget.data.name,
  );
  late final selections = Map<PickerKind, String>.from(widget.data.details);

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  void saveAndContinue() {
    widget.data.editProfile(name.text, selections);
    context.open(QuadPage.goal);
  }

  Future<void> choose(PickerKind kind) async {
    FocusScope.of(context).unfocus();
    final value = await quadSheet<String>(context, ProfilePicker(kind));
    if (value != null && mounted) setState(() => selections[kind] = value);
  }

  Widget pickerField(PickerKind kind) {
    const icons = [
      Icons.calendar_today_outlined,
      Icons.people_outline,
      Icons.monitor_weight_outlined,
      Icons.height,
    ];
    return Surface(
      onTap: () => choose(kind),
      border: stroke,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 13),
      child: Row(
        children: [
          Icon(icons[kind.index], size: 19, color: muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              selections[kind] ?? kind.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type(14, color: muted),
            ),
          ),
          const Icon(Icons.keyboard_arrow_down, color: quiet, size: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final base = Screen(
      toolbar: const SignupBar(2),
      footer: ActionButton('NEXT', saveAndContinue),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          gap(16),
          const Heading(
            'Personal Details',
            'This info helps us design training that suits for you',
          ),
          gap(24),
          LabelField(
            'Full Name',
            Icons.person_outline,
            controller: name,
            keyboard: TextInputType.name,
          ),
          gap(12),
          pickerField(PickerKind.birth),
          gap(12),
          pickerField(PickerKind.gender),
          gap(12),
          Row(
            children: [
              Expanded(child: pickerField(PickerKind.weight)),
              const SizedBox(width: 12),
              Expanded(child: pickerField(PickerKind.height)),
            ],
          ),
        ],
      ),
    );
    if (widget.previewPicker case final picker?) {
      return PreviewSheet(
        background: base,
        child: ProfilePicker(picker, preview: true),
      );
    }
    return base;
  }
}

class ProfilePicker extends StatefulWidget {
  const ProfilePicker(this.kind, {super.key, this.preview = false});
  final PickerKind kind;
  final bool preview;

  @override
  State<ProfilePicker> createState() => _ProfilePickerState();
}

class _ProfilePickerState extends State<ProfilePicker> {
  static const months = [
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
  int day = 16, month = 10, year = 1989, gender = 0;
  bool metric = true;
  double amount = 70;
  late final dayWheel = FixedExtentScrollController(initialItem: day - 1);
  late final monthWheel = FixedExtentScrollController(initialItem: month - 1);
  late final yearWheel = FixedExtentScrollController(initialItem: year - 1900);

  bool get height => widget.kind == PickerKind.height;
  double get step => height && !metric ? .1 : 1;
  List<String> get units => height ? ['Cm', 'Feet'] : ['Kg', 'Lbs'];

  @override
  void initState() {
    super.initState();
    if (height) amount = 170;
  }

  @override
  void dispose() {
    if (widget.kind == PickerKind.birth) {
      dayWheel.dispose();
      monthWheel.dispose();
      yearWheel.dispose();
    }
    super.dispose();
  }

  void changeUnit(bool useMetric) {
    if (metric == useMetric) return;
    final factor = height ? 30.48 : .45359237;
    setState(() {
      amount = useMetric ? (amount * factor).roundToDouble() : amount / factor;
      if (useMetric || !height) amount = amount.roundToDouble();
      metric = useMetric;
    });
  }

  Widget wheel(
    FixedExtentScrollController controller,
    int total,
    int selected,
    String Function(int) label,
    ValueChanged<int> onChange,
  ) => Expanded(
    child: SizedBox(
      height: 122,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        physics: const FixedExtentScrollPhysics(),
        itemExtent: 38,
        diameterRatio: 1.65,
        onSelectedItemChanged: onChange,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: total,
          builder: (context, index) => Center(
            child: Text(
              label(index),
              style: type(
                19,
                color: index == selected ? cyan : quiet,
                weight: index == selected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  void select() {
    if (widget.preview) return;
    final lastDay = DateUtils.getDaysInMonth(year, month);
    final result = switch (widget.kind) {
      PickerKind.birth => '${day.clamp(1, lastDay)} ${months[month - 1]} $year',
      PickerKind.gender => gender == 0 ? 'Male' : 'Female',
      _ => '${compactNumber(amount)} ${units[metric ? 0 : 1].toLowerCase()}',
    };
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) => Sheet(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.kind.title,
          textAlign: TextAlign.center,
          style: type(20, weight: FontWeight.w700),
        ),
        gap(14),
        if (widget.kind == PickerKind.birth)
          Row(
            children: [
              wheel(
                dayWheel,
                31,
                day - 1,
                (i) => '${i + 1}',
                (i) => setState(() => day = i + 1),
              ),
              wheel(
                monthWheel,
                12,
                month - 1,
                (i) => months[i],
                (i) => setState(() => month = i + 1),
              ),
              wheel(
                yearWheel,
                DateTime.now().year - 1900 + 1,
                year - 1900,
                (i) => '${1900 + i}',
                (i) => setState(() => year = 1900 + i),
              ),
            ],
          )
        else if (widget.kind == PickerKind.gender)
          SizedBox(
            height: 122,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 2; i++) ...[
                  if (i > 0) const SizedBox(width: 16),
                  Surface(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 25,
                      vertical: 12,
                    ),
                    color: elevated,
                    border: gender == i ? cyan : stroke,
                    onTap: () => setState(() => gender = i),
                    child: Column(
                      children: [
                        Icon(
                          i == 0 ? Icons.male : Icons.female,
                          color: gender == i ? cyan : quiet,
                          size: 35,
                        ),
                        Text(i == 0 ? 'Male' : 'Female', style: type(14)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          )
        else ...[
          GestureDetector(
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity.abs() > 20) {
                updateAmount(velocity > 0 ? -step : step);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => InkWell(
                    onTap: () => updateAmount((i - 2) * step),
                    child: SizedBox(
                      width: i == 2 ? 49 : 41,
                      child: Column(
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              compactNumber(amount + (i - 2) * step),
                              maxLines: 1,
                              softWrap: false,
                              style: type(
                                i == 2 ? 25 : 14,
                                color: i == 2 ? Colors.white : quiet,
                                weight: i == 2
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          gap(6),
                          Icon(
                            i == 2 ? Icons.arrow_drop_up : Icons.more_horiz,
                            size: 16,
                            color: i == 2 ? cyan : quiet,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          gap(10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              2,
              (i) => SizedBox(
                width: 103,
                child: ChoicePill(
                  units[i],
                  selected: metric == (i == 0),
                  filled: false,
                  onTap: () => changeUnit(i == 0),
                ),
              ),
            ),
          ),
        ],
        gap(26),
        ActionButton('SELECT', select),
      ],
    ),
  );

  void updateAmount(double delta) {
    final min = height && !metric ? 2.0 : 10.0;
    final max = height ? (metric ? 260.0 : 8.5) : (metric ? 500.0 : 1100.0);
    setState(() => amount = (amount + delta).clamp(min, max));
  }
}

class GoalPage extends StatefulWidget {
  const GoalPage({super.key});
  @override
  State<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  int selected = 0;
  static const goals = [
    ('Lose Weight', 'Burn fat and get lean'),
    ('Getting Fitter', 'Tone up and feel healthy'),
    ('Gain Muscle', 'Build mass and strength'),
  ];

  @override
  Widget build(BuildContext context) => Screen(
    toolbar: const SignupBar(3),
    footer: ActionButton('NEXT', () => context.open(QuadPage.otp)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        gap(16),
        const Heading(
          'Fitness Goal',
          'Whether you want to lose weight or build muscle',
        ),
        gap(22),
        for (var i = 0; i < goals.length; i++) ...[
          Surface(
            color: elevated,
            border: i == selected ? cyan : stroke,
            onTap: () => setState(() => selected = i),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goals[i].$1,
                        style: type(16, weight: FontWeight.w700),
                      ),
                      Text(goals[i].$2, style: type(13, color: muted)),
                    ],
                  ),
                ),
                if (i == selected)
                  const Icon(Icons.check, color: cyan, size: 22),
              ],
            ),
          ),
          gap(14),
        ],
      ],
    ),
  );
}

class OtpPage extends StatefulWidget {
  const OtpPage({super.key});
  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  String digits = '';
  int resend = 1;
  bool invalid = false;

  void press(int value) {
    if (value == 10) {
      if (digits.isNotEmpty) {
        setState(() {
          digits = digits.substring(0, digits.length - 1);
          invalid = false;
        });
      }
      return;
    }
    if (digits.length == 4) digits = '';
    final next = '$digits$value';
    setState(() {
      digits = next;
      invalid = next.length == 4 && next != '1234';
    });
    if (next == '1234') context.reset(QuadPage.home);
  }

  @override
  Widget build(BuildContext context) => Screen(
    toolbar: ToolBar(
      leading: Icons.arrow_back,
      onBack: () => context.backOr(QuadPage.goal),
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 288),
        child: Column(
          children: [
            gap(16),
            const Heading(
              'Verification Code',
              'Enter verification code that has been sent to your phone number +62 **** **** 914',
              align: TextAlign.center,
            ),
            gap(22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                4,
                (i) => SizedBox(
                  width: 54,
                  height: 54,
                  child: Surface(
                    padding: EdgeInsets.zero,
                    border: i == digits.length ? cyan : stroke,
                    child: Center(
                      child: Text(
                        i < digits.length ? digits[i] : '•',
                        style: type(21, weight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            gap(12),
            Text(
              invalid
                  ? 'Use code 1234 for this demo.'
                  : 'Didn’t receive the code?',
              style: type(13, color: invalid ? Colors.orangeAccent : muted),
            ),
            TextButton(
              onPressed: resend == 3
                  ? null
                  : () => setState(() {
                      resend++;
                      invalid = false;
                      digits = '';
                    }),
              child: Text('RESEND ($resend/3)'),
            ),
            gap(18),
            for (final row in [
              [1, 2, 3],
              [4, 5, 6],
              [7, 8, 9],
              [-1, 0, 10],
            ])
              Row(
                children: [
                  for (final number in row)
                    Expanded(
                      child: SizedBox(
                        height: 75,
                        child: number < 0
                            ? null
                            : TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => press(number),
                                child: number == 10
                                    ? const Icon(Icons.backspace_outlined)
                                    : Text(
                                        '$number',
                                        style: type(
                                          26,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}
