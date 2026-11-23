import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/scroll.dart';

enum SyncState { synced, pending, syncing, conflict }

class _Note {
  final int id;
  String title;
  SyncState state;
  String? serverTitle;
  _Note(this.id, this.title, this.state);
}

const _sampleTitles = <String>[
  'Level 2 slab inspection',
  'Rebar check — Block C',
  'Safety walkthrough',
  'Concrete pour log',
  'Crane sign-off',
  'Site photo upload',
  'Scaffold tag review',
];

/// A tiny, honest demo of what offline-first means: work keeps flowing with
/// no network, changes queue locally, and conflicts get resolved on reconnect.
class OfflineLab extends StatefulWidget {
  const OfflineLab({super.key});

  @override
  State<OfflineLab> createState() => _OfflineLabState();
}

class _OfflineLabState extends State<OfflineLab> {
  bool _online = true;
  int _nextId = 4;
  int _titleIdx = 3;
  final List<_Note> _notes = [
    _Note(1, 'Foundation survey', SyncState.synced),
    _Note(2, 'Material delivery check', SyncState.synced),
    _Note(3, 'Elevator shaft measurements', SyncState.synced),
  ];
  final List<String> _log = ['[boot] local database ready', '[net] online'];
  final List<Timer> _timers = [];

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  void _later(int ms, VoidCallback fn) {
    _timers.add(
      Timer(Duration(milliseconds: ms), () {
        if (mounted) setState(fn);
      }),
    );
  }

  void _say(String m) {
    _log.add(m);
    if (_log.length > 6) _log.removeAt(0);
  }

  int get _pending => _notes.where((n) => n.state == SyncState.pending).length;
  int get _syncing => _notes.where((n) => n.state == SyncState.syncing).length;
  int get _conflicts =>
      _notes.where((n) => n.state == SyncState.conflict).length;

  void _toggleNetwork() {
    setState(() {
      _online = !_online;
      _say(
        _online
            ? '[net] back online'
            : '[net] connection lost — working locally',
      );
    });
    if (_online) _flush();
  }

  void _flush() {
    final queued = _notes.where((n) => n.state == SyncState.pending).toList();
    if (queued.isEmpty) return;
    setState(
      () => _say(
        '[sync] pushing ${queued.length} queued change${queued.length == 1 ? '' : 's'}',
      ),
    );
    for (var i = 0; i < queued.length; i++) {
      final n = queued[i];
      _later(500 + i * 750, () {
        if (!_online) return;
        n.state = SyncState.syncing;
      });
      _later(500 + i * 750 + 650, () {
        if (n.state == SyncState.syncing) {
          n.state = SyncState.synced;
          _say('[api] 200 OK · "${n.title}"');
        }
      });
    }
  }

  void _addNote() {
    final title = _sampleTitles[_titleIdx++ % _sampleTitles.length];
    final n = _Note(
      _nextId++,
      title,
      _online ? SyncState.syncing : SyncState.pending,
    );
    setState(() {
      _notes.insert(0, n);
      _say('[db] saved locally · "$title"');
      if (!_online) _say('[queue] +1 pending (offline)');
    });
    if (_online) {
      _later(900, () {
        if (n.state == SyncState.syncing) {
          n.state = SyncState.synced;
          _say('[api] 200 OK · "${n.title}"');
        }
      });
    }
  }

  void _simulateConflict() {
    final target = _notes.firstWhere(
      (n) => n.state == SyncState.synced,
      orElse: () => _notes.first,
    );
    if (target.state == SyncState.conflict) return;
    setState(() {
      target.state = SyncState.conflict;
      target.serverTitle = '${target.title} · revised on server';
      target.title = '${target.title} · edited offline';
      _say('[sync] 409 conflict · "${target.id}" changed on both sides');
    });
  }

  void _resolve(_Note n, String how) {
    setState(() {
      switch (how) {
        case 'mine':
          break;
        case 'server':
          n.title = n.serverTitle ?? n.title;
          break;
        default:
          n.title = '${n.title.split(' · ').first} · merged';
      }
      n.serverTitle = null;
      n.state = _online ? SyncState.syncing : SyncState.pending;
      _say('[resolver] strategy: $how');
    });
    if (_online) {
      _later(800, () {
        if (n.state == SyncState.syncing) {
          n.state = SyncState.synced;
          _say('[api] 200 OK · "${n.title}"');
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = Responsive.pick(
      context,
      mobile: 40.0,
      tablet: 58.0,
      desktop: 76.0,
    );
    final desktop = Responsive.width(context) >= 960;

    final left = _LabInfo(
      online: _online,
      pending: _pending,
      syncing: _syncing,
      conflicts: _conflicts,
      log: _log,
    );
    final right = _Device(
      online: _online,
      notes: _notes,
      onToggle: _toggleNetwork,
      onAdd: _addNote,
      onConflict: _simulateConflict,
      onResolve: _resolve,
    );

    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            index: '04',
            label: 'The lab',
            title: [
              const TextSpan(text: 'Go offline. '),
              accent('Nothing breaks.', size),
            ],
            subtitle: 'Offline-first is what I build. Don\'t take my word for it — kill the network on the device below and keep working.',
          ),
          SizedBox(
            height: Responsive.pick(context, mobile: 36.0, desktop: 64.0),
          ),
          if (desktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: left),
                const SizedBox(width: 56),
                Expanded(flex: 5, child: Center(child: right)),
              ],
            )
          else ...[
            Center(child: right),
            const SizedBox(height: 40),
            left,
          ],
        ],
      ),
    );
  }
}

// ───────────────────────── left: pipeline + console ─────────────────────────

class _LabInfo extends StatelessWidget {
  final bool online;
  final int pending;
  final int syncing;
  final int conflicts;
  final List<String> log;
  const _LabInfo({
    required this.online,
    required this.pending,
    required this.syncing,
    required this.conflicts,
    required this.log,
  });

  @override
  Widget build(BuildContext context) {
    final steps = <(String, String, IconData, bool, Color)>[
      (
        'Local database',
        'Every change is saved on the device first.',
        Icons.sd_storage_rounded,
        true,
        AppColors.blue,
      ),
      (
        'Sync queue',
        'Offline edits wait in line — nothing is lost.',
        Icons.queue_rounded,
        pending > 0,
        AppColors.amber,
      ),
      (
        'API',
        'On reconnect, changes flow to the server in order.',
        Icons.cloud_upload_rounded,
        syncing > 0,
        AppColors.teal,
      ),
      (
        'Conflict resolver',
        'When both sides changed, you decide who wins.',
        Icons.merge_type_rounded,
        conflicts > 0,
        AppColors.rose,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Reveal(
            delay: Duration(milliseconds: 80 * i),
            child: _Step(
              n: i + 1,
              title: steps[i].$1,
              text: steps[i].$2,
              icon: steps[i].$3,
              active: steps[i].$4,
              color: steps[i].$5,
              last: i == steps.length - 1,
            ),
          ),
        const SizedBox(height: 28),
        Reveal(child: _Console(lines: log)),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  final int n;
  final String title;
  final String text;
  final IconData icon;
  final bool active;
  final Color color;
  final bool last;
  const _Step({
    required this.n,
    required this.title,
    required this.text,
    required this.icon,
    required this.active,
    required this.color,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: color.withValues(alpha: active ? 0.2 : 0.06),
                  border: Border.all(
                    color: active ? color : AppColors.line,
                    width: active ? 1.5 : 1,
                  ),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.45),
                            blurRadius: 24,
                            spreadRadius: -6,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: active ? color : AppColors.textFaint,
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    color: AppColors.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 24, top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '0$n',
                        style: AppText.mono(11, color: AppColors.textFaint),
                      ),
                      const SizedBox(width: 10),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 300),
                        style: AppText.display(
                          20,
                          weight: 600,
                          height: 1.1,
                          spacing: -0.01,
                          color: active ? color : AppColors.text,
                        ),
                        child: Text(title),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(text, style: AppText.body(14.5)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Console extends StatelessWidget {
  final List<String> lines;
  const _Console({required this.lines});

  Color _c(String l) {
    if (l.contains('conflict')) return AppColors.rose;
    if (l.startsWith('[net]')) return AppColors.amber;
    if (l.contains('200')) return AppColors.teal;
    return AppColors.textDim;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: const Color(0xFF070A12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final c in const [
                AppColors.rose,
                AppColors.amber,
                AppColors.teal,
              ])
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(right: 7),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.withValues(alpha: 0.7),
                  ),
                ),
              const SizedBox(width: 8),
              Text(
                'sync.log',
                style: AppText.mono(11, color: AppColors.textFaint),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 6 * 20.0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final l in lines)
                  SizedBox(
                    height: 20,
                    child: Text(
                      l,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.mono(
                        12,
                        color: _c(l),
                        weight: 400,
                        spacing: 0.02,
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

// ───────────────────────── right: the device ─────────────────────────

class _Device extends StatelessWidget {
  final bool online;
  final List<_Note> notes;
  final VoidCallback onToggle;
  final VoidCallback onAdd;
  final VoidCallback onConflict;
  final void Function(_Note, String) onResolve;
  const _Device({
    required this.online,
    required this.notes,
    required this.onToggle,
    required this.onAdd,
    required this.onConflict,
    required this.onResolve,
  });

  @override
  Widget build(BuildContext context) {
    final w = Responsive.width(context);
    final width = w < 460 ? w - 44 : 410.0;
    return Reveal(
      dy: 50,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        width: width,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(44),
          color: const Color(0xFF05070D),
          border: Border.all(
            color: online
                ? AppColors.lineStrong
                : AppColors.amber.withValues(alpha: 0.6),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: (online ? AppColors.teal : AppColors.amber).withValues(
                alpha: 0.16,
              ),
              blurRadius: 80,
              spreadRadius: -12,
              offset: const Offset(0, 30),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: Container(
            color: AppColors.bgSoft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StatusBar(online: online),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Site inspections',
                              style: AppText.display(
                                24,
                                weight: 600,
                                height: 1.1,
                                spacing: -0.02,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Works on phones, tablets & iPads',
                              style: AppText.body(
                                12.5,
                                color: AppColors.textFaint,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _NetSwitch(online: online, onTap: onToggle),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 330,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    physics: const ClampingScrollPhysics(),
                    children: [
                      for (final n in notes)
                        _NoteTile(
                          key: ValueKey(n.id),
                          note: n,
                          onResolve: (how) => onResolve(n, how),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _DeviceBtn(
                          label: 'Add note',
                          icon: Icons.add_rounded,
                          primary: true,
                          onTap: onAdd,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DeviceBtn(
                          label: 'Create conflict',
                          icon: Icons.call_split_rounded,
                          onTap: onConflict,
                        ),
                      ),
                    ],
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

class _StatusBar extends StatelessWidget {
  final bool online;
  const _StatusBar({required this.online});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      color: online
          ? Colors.transparent
          : AppColors.amber.withValues(alpha: 0.12),
      child: Row(
        children: [
          Icon(
            online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
            size: 16,
            color: online ? AppColors.teal : AppColors.amber,
          ),
          const SizedBox(width: 8),
          Text(
            online ? 'ONLINE' : 'OFFLINE · saving locally',
            style: AppText.mono(
              10.5,
              color: online ? AppColors.teal : AppColors.amber,
              spacing: 0.14,
            ),
          ),
          const Spacer(),
          const Icon(
            Icons.battery_5_bar_rounded,
            size: 16,
            color: AppColors.textDim,
          ),
        ],
      ),
    );
  }
}

class _NetSwitch extends StatelessWidget {
  final bool online;
  final VoidCallback onTap;
  const _NetSwitch({required this.online, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          width: 68,
          height: 36,
          padding: const EdgeInsets.all(4),
          alignment: online ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: (online ? AppColors.teal : AppColors.amber).withValues(
              alpha: 0.18,
            ),
            border: Border.all(
              color: online ? AppColors.teal : AppColors.amber,
            ),
          ),
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: online ? AppColors.teal : AppColors.amber,
            ),
            child: Icon(
              online ? Icons.wifi_rounded : Icons.wifi_off_rounded,
              size: 14,
              color: const Color(0xFF04120F),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeviceBtn extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;
  const _DeviceBtn({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  @override
  State<_DeviceBtn> createState() => _DeviceBtnState();
}

class _DeviceBtnState extends State<_DeviceBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final p = widget.primary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: p ? AppColors.gradient : null,
            color: p ? null : Colors.white.withValues(alpha: _h ? 0.08 : 0.04),
            border: p ? null : Border.all(color: AppColors.line),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.icon,
                  size: 18,
                  color: p ? const Color(0xFF04120F) : AppColors.text,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.label,
                  style: AppText.body(
                    13.5,
                    color: p ? const Color(0xFF04120F) : AppColors.text,
                    weight: 600,
                    height: 1,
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

class _NoteTile extends StatelessWidget {
  final _Note note;
  final void Function(String how) onResolve;
  const _NoteTile({super.key, required this.note, required this.onResolve});

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (note.state) {
      SyncState.synced => (
        'Synced',
        AppColors.teal,
        Icons.check_circle_rounded,
      ),
      SyncState.pending => ('Queued', AppColors.amber, Icons.schedule_rounded),
      SyncState.syncing => ('Syncing…', AppColors.blue, Icons.sync_rounded),
      SyncState.conflict => (
        'Conflict',
        AppColors.rose,
        Icons.warning_amber_rounded,
      ),
    };
    final conflict = note.state == SyncState.conflict;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, (1 - v) * -14),
          child: child,
        ),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: color.withValues(alpha: 0.06),
          border: Border.all(
            color: color.withValues(alpha: conflict ? 0.6 : 0.22),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      14.5,
                      color: AppColors.text,
                      weight: 500,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _SyncBadge(
                  label: label,
                  color: color,
                  icon: icon,
                  spin: note.state == SyncState.syncing,
                ),
              ],
            ),
            if (conflict) ...[
              const SizedBox(height: 10),
              Text(
                'Server: ${note.serverTitle}',
                style: AppText.body(
                  12.5,
                  color: AppColors.textFaint,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final o in const [
                    ('mine', 'Keep mine'),
                    ('server', 'Server'),
                    ('merge', 'Merge'),
                  ]) ...[
                    Expanded(
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => onResolve(o.$1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: AppColors.rose.withValues(alpha: 0.15),
                              border: Border.all(
                                color: AppColors.rose.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              o.$2,
                              style: AppText.body(
                                12,
                                color: AppColors.rose,
                                weight: 600,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (o.$1 != 'merge') const SizedBox(width: 8),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SyncBadge extends StatefulWidget {
  final String label;
  final Color color;
  final IconData icon;
  final bool spin;
  const _SyncBadge({
    required this.label,
    required this.color,
    required this.icon,
    required this.spin,
  });

  @override
  State<_SyncBadge> createState() => _SyncBadgeState();
}

class _SyncBadgeState extends State<_SyncBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = Icon(widget.icon, size: 14, color: widget.color);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        widget.spin ? RotationTransition(turns: _c, child: icon) : icon,
        const SizedBox(width: 5),
        Text(
          widget.label,
          style: AppText.mono(10.5, color: widget.color, spacing: 0.04),
        ),
      ],
    );
  }
}
