import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/data.dart';
import '../core/routes.dart';
import '../core/ui.dart';
import 'entry.dart';

enum ResultKind { email, error, success }

class ResultPage extends StatelessWidget {
  const ResultPage(this.kind, {super.key});
  final ResultKind kind;

  @override
  Widget build(BuildContext context) {
    final (title, description, art, primary, secondary) = switch (kind) {
      ResultKind.email => (
        'Check Your Email',
        'We have sent a password recover instructions to your email.',
        'email_art',
        'OPEN EMAIL APP',
        'CONFIRM LATER',
      ),
      ResultKind.error => (
        'Something Went Wrong',
        'It seems you are offline, please check your internet connection and try again.',
        'error_art',
        'TRY AGAIN',
        null,
      ),
      ResultKind.success => (
        'Add Training Success',
        'Workout has been successfully added to your training, you can start it now.',
        'success_art',
        'GO TO TRAINING',
        'CLOSE',
      ),
    };
    return Screen(
      toolbar: ToolBar(
        leading: Icons.close,
        onBack: () => context.backOr(
          kind == ResultKind.success ? QuadPage.home : QuadPage.login,
        ),
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ActionButton(primary, () {
            switch (kind) {
              case ResultKind.email:
                context.open(QuadPage.password);
              case ResultKind.error:
                context.backOr(QuadPage.login);
              case ResultKind.success:
                context.reset(QuadPage.training);
            }
          }),
          if (secondary != null) ...[
            gap(15),
            ActionButton(
              secondary,
              () => context.backOr(
                kind == ResultKind.success ? QuadPage.home : QuadPage.login,
              ),
              outline: true,
            ),
          ],
        ],
      ),
      scroll: false,
      child: LayoutBuilder(
        builder: (context, bounds) => Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 299),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Picture(art, width: 107, height: 107, fit: BoxFit.contain),
                  gap(16),
                  Heading(title, description, align: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MembershipPage extends StatefulWidget {
  const MembershipPage(this.data, {super.key});
  final QuadData data;
  @override
  State<MembershipPage> createState() => _MembershipPageState();
}

class _MembershipPageState extends State<MembershipPage> {
  static const plans = [
    ('SILVER', '3 Months of Membership', '\$29.97', '\$9.99 / month'),
    ('GOLD', '6 Months of Membership', '\$53.94', '\$8.99 / month'),
    ('PLATINUM', '12 Months of Membership', '\$95.88', '\$7.99 / month'),
  ];
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.only(bottom: math.max(inset.bottom, 22)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 271,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const Picture('membership'),
                      const Shade(
                        colors: [Colors.transparent, canvas],
                        stops: [.48, 1],
                      ),
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: 10,
                        child: Text(
                          'Commit to Your Fitness Goal',
                          style: type(23, weight: FontWeight.w700),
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
                      Text(
                        'There are +500 workout program you can joining in to achieve your fitness goal. Unlimited workout, anytime, anywhere. Join membership now.',
                        style: type(13, color: muted),
                      ),
                      gap(20),
                      for (var i = 0; i < plans.length; i++) ...[
                        Surface(
                          color: elevated,
                          border: selected == i ? cyan : stroke,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 9,
                          ),
                          onTap: () => setState(() => selected = i),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          plans[i].$1,
                                          style: type(
                                            14,
                                            weight: FontWeight.w700,
                                          ),
                                        ),
                                        if (i == 1) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: cyan,
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Text(
                                              'POPULAR',
                                              style: type(
                                                9,
                                                weight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      plans[i].$2,
                                      style: type(12, color: muted),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    plans[i].$3,
                                    style: type(15, weight: FontWeight.w700),
                                  ),
                                  Text(
                                    plans[i].$4,
                                    style: type(12, color: muted),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        gap(12),
                      ],
                      gap(6),
                      ActionButton(
                        widget.data.membership
                            ? 'MEMBERSHIP ACTIVE'
                            : 'TRY FREE & SUBSCRIBE',
                        widget.data.membership ? null : subscribe,
                      ),
                      gap(8),
                      Text(
                        'Payment will be processed via Google Play',
                        textAlign: TextAlign.center,
                        style: type(11, color: muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: inset.top,
            left: 0,
            right: 0,
            child: ToolBar(
              leading: Icons.close,
              onBack: () => context.backOr(QuadPage.home),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> subscribe() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('${plans[selected].$1} membership'),
        content: const Text(
          'Activate a local trial for this demo? No payment is processed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Activate trial'),
          ),
        ],
      ),
    );
    if (accepted == true && mounted) setState(widget.data.setMembership);
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage(this.data, {super.key, this.previewNotice = false});
  final QuadData data;
  final bool previewNotice;

  @override
  Widget build(BuildContext context) {
    final base = ListenableBuilder(
      listenable: data,
      builder: (context, _) => Screen(
        toolbar: ToolBar(
          title: 'Notification',
          leading: Icons.arrow_back,
          onBack: () => context.backOr(QuadPage.home),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            gap(16),
            for (var index = 0; index < notices.length; index++) ...[
              Surface(
                color: index < 2 && !data.visitedNotices.contains(index)
                    ? panel
                    : elevated,
                border: stroke,
                onTap: () => openNotice(context, index),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notices[index].$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type(15, weight: FontWeight.w700),
                          ),
                          gap(3),
                          Text(
                            notices[index].$2,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: type(12, color: muted),
                          ),
                        ],
                      ),
                    ),
                    if (index < 2 && !data.visitedNotices.contains(index)) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.circle, color: cyan, size: 9),
                    ],
                  ],
                ),
              ),
              gap(16),
            ],
          ],
        ),
      ),
    );

    return previewNotice
        ? PreviewSheet(
            background: base,
            child: NoticeSheet(0, () => context.reset(QuadPage.training)),
          )
        : base;
  }

  Future<void> openNotice(BuildContext context, int index) async {
    data.markNotice(index);
    final navigate = await quadSheet<bool>(
      context,
      NoticeSheet(index, () => Navigator.of(context).pop(true)),
    );
    if (navigate == true && context.mounted) {
      if (index == 2) {
        context.open(QuadPage.membership);
      } else if (index == 3) {
        context.open(QuadPage.workout, stability);
      } else {
        context.reset(QuadPage.training);
      }
    }
  }
}

class NoticeSheet extends StatelessWidget {
  const NoticeSheet(this.index, this.onAction, {super.key});
  final int index;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Sheet(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: cardRadius,
          child: Picture(
            index == 0 ? 'notification' : 'stability',
            height: 152,
          ),
        ),
        gap(12),
        Text(notices[index].$1, style: type(22, weight: FontWeight.w700)),
        gap(5),
        Text(
          index == 0
              ? 'Remember, yesterday you said tomorrow. It’s only takes 10 minutes to take your simple workout. If you want to be a hit in life, you gotta be fit and fine.'
              : notices[index].$2,
          style: type(14, color: muted),
        ),
        gap(21),
        ActionButton(
          index == 2
              ? 'VIEW MEMBERSHIP'
              : index == 3
              ? 'VIEW WORKOUT'
              : 'GO TO YOUR TRAINING',
          onAction,
        ),
      ],
    ),
  );
}

class SettingsPage extends StatefulWidget {
  const SettingsPage(this.data, {super.key, this.editOnOpen = false});
  final QuadData data;
  final bool editOnOpen;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  QuadData get data => widget.data;

  @override
  void initState() {
    super.initState();
    if (widget.editOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) edit('Profile Details', false);
      });
    }
  }

  Future<void> edit(String title, bool email) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) =>
          EditSettingsDialog(title, email, email ? data.email : data.name),
    );
    if (result == null || !mounted) return;
    if (email) {
      data.email = result;
    } else {
      data.editProfile(result, const {});
    }
  }

  void info(String title, String description) => showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: Text(description),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: const Text('Close'),
        ),
      ],
    ),
  );

  Future<void> logout() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Return to the QuadFit login screen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (accepted == true && mounted) context.reset(QuadPage.login);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) => Screen(
      toolbar: ToolBar(
        title: 'Settings',
        leading: Icons.arrow_back,
        onBack: () => context.backOr(QuadPage.profile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          gap(16),
          group('Account Info', [
            item('Profile Details', () => edit('Profile Details', false)),
            item('Change Password', () => context.open(QuadPage.password)),
            item(
              'Update Email Address',
              () => edit('Update Email Address', true),
            ),
          ]),
          gap(16),
          group('Training Settings', [
            item('Membership Plan', () => context.open(QuadPage.membership)),
            toggle('Push Notification', false, data.push),
            toggle('Training Reminder', true, data.reminders),
          ]),
          gap(16),
          group('Help & Support', [
            item(
              'Support Center',
              () => info(
                'Support Center',
                'Explore the training guide from the Training tab.',
              ),
            ),
            item(
              'Give Feedbacks',
              () => info(
                'Give Feedbacks',
                'Feedback submission is unavailable in the local demo.',
              ),
            ),
            item(
              'Term of Services',
              () => info(
                'Term of Services',
                'This build is a local QuadFit interface demonstration.',
              ),
            ),
            item(
              'Privacy Policy',
              () => info(
                'Privacy Policy',
                'Inputs are used during this session. Passwords are never retained.',
              ),
            ),
            item(
              'App Version (1.10.0)',
              () => info('App Version', 'QuadFit UI Kit 1.10.0'),
            ),
          ]),
          gap(23),
          ActionButton('Logout', logout, outline: true),
          gap(24),
        ],
      ),
    ),
  );

  Widget group(String title, List<Widget> entries) => Surface(
    color: elevated,
    border: stroke,
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: panel,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
            child: Text(title, style: type(15, weight: FontWeight.w700)),
          ),
        ),
        ...entries,
      ],
    ),
  );

  Widget item(String label, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: type(14, color: muted)),
          ),
          const Icon(Icons.chevron_right, size: 19, color: quiet),
        ],
      ),
    ),
  );

  Widget toggle(String label, bool reminder, bool value) => SwitchListTile(
    dense: true,
    title: Text(label, style: type(14, color: muted)),
    value: value,
    activeThumbColor: cyan,
    onChanged: (value) =>
        data.setNotification(reminder: reminder, value: value),
  );
}

class EditSettingsDialog extends StatefulWidget {
  const EditSettingsDialog(this.title, this.email, this.value, {super.key});
  final String title, value;
  final bool email;

  @override
  State<EditSettingsDialog> createState() => _EditSettingsDialogState();
}

class _EditSettingsDialogState extends State<EditSettingsDialog> {
  late final controller = TextEditingController(text: widget.value);
  final form = GlobalKey<FormState>();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: Form(
      key: form,
      child: LabelField(
        widget.email ? 'Email' : 'Full Name',
        widget.email ? Icons.email_outlined : Icons.person_outline,
        controller: controller,
        keyboard: widget.email
            ? TextInputType.emailAddress
            : TextInputType.name,
        validator: widget.email
            ? emailError
            : (value) => (value ?? '').trim().isEmpty ? 'Enter a name' : null,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(
        onPressed: () {
          if (form.currentState!.validate()) {
            Navigator.pop(context, controller.text.trim());
          }
        },
        child: const Text('Save'),
      ),
    ],
  );
}
