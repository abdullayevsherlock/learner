import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/deck.dart' show countOf;
import '../data/sync.dart';
import '../data/versions.dart';
import '../look.dart';
import '../widgets/pieces.dart';

/// Settings: the sync, which version this is, and what changed in each one.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.versions, this.sync});
  final Versions versions;
  final Sync? sync;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.versions.refresh());
  }

  @override
  Widget build(BuildContext context) {
    final versions = widget.versions;
    return InnerPage(
      from: 'Progress',
      children: [
        const Text('Settings', style: Letters.title),
        const SizedBox(height: 24),
        if (widget.sync case final sync?) ...[
          Text('Sync', style: Letters.heading.copyWith(color: Look.of(context).ink)),
          const SizedBox(height: 12),
          Panel(child: ListenableBuilder(listenable: sync, builder: (context, _) => _SyncRow(sync))),
          const SizedBox(height: 28),
        ],
        Text('About', style: Letters.heading.copyWith(color: Look.of(context).ink)),
        const SizedBox(height: 12),
        Panel(
          child: ListenableBuilder(
            listenable: versions,
            builder: (context, _) => Column(
              children: [
                PanelRow(
                  title: 'Version ${versions.mine.name}',
                  line: switch (versions.check) {
                    Check.notYet || Check.checking => 'Looking for a newer one…',
                    Check.newest => 'You have the newest one',
                    Check.old => '${versions.newest.name} is out. Claude sent it to you on Telegram.',
                    Check.noInternet => 'No internet, so it can’t look for a newer one',
                    Check.failed => 'It can’t look for a newer one right now',
                  },
                  icon: switch (versions.check) {
                    Check.newest => LucideIcons.check,
                    Check.old => LucideIcons.arrowDownToLine,
                    _ => LucideIcons.refreshCw,
                  },
                  onTap: versions.refresh,
                ),
                PanelRow(
                  title: 'What changed',
                  line: 'Every version, one by one',
                  icon: LucideIcons.chevronRight,
                  divider: true,
                  onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => VersionsScreen(versions: versions))),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SyncRow extends StatelessWidget {
  const _SyncRow(this.sync);
  final Sync sync;

  String get _last {
    final at = sync.last?.toLocal();
    if (at == null) return 'It has not synced yet.';
    String two(int n) => '$n'.padLeft(2, '0');
    final time = '${two(at.hour)}:${two(at.minute)}', now = DateTime.now();
    final today = at.year == now.year && at.month == now.month && at.day == now.day;
    return 'Last time: ${today ? 'today' : '${at.day} ${_months[at.month - 1]}'} at $time.';
  }

  @override
  Widget build(BuildContext context) => PanelRow(
    title: switch (sync.state) {
      SyncState.notYet || SyncState.syncing => 'Syncing…',
      SyncState.done => 'Everything is synced',
      SyncState.away => 'The monoblock is not reachable',
      SyncState.wrongKey || SyncState.failed => 'The sync does not work',
    },
    line: switch (sync.state) {
      SyncState.notYet || SyncState.syncing || SyncState.done => _last,
      SyncState.away => '${sync.waiting == 0 ? 'Nothing waits' : '${countOf(sync.waiting, 'change')} ${sync.waiting == 1 ? 'waits' : 'wait'}'} for its Wi-Fi. $_last',
      SyncState.wrongKey => 'The monoblock does not know this app’s key. Tell Claude.',
      SyncState.failed => '${sync.problem} Tell Claude.',
    },
    icon: switch (sync.state) {
      SyncState.done => LucideIcons.check,
      SyncState.away => LucideIcons.wifiOff,
      SyncState.wrongKey || SyncState.failed => LucideIcons.triangleAlert,
      _ => LucideIcons.refreshCw,
    },
    onTap: sync.sync,
  );
}

const _months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

/// Every version with its date and one line. A tap opens the details.
class VersionsScreen extends StatefulWidget {
  const VersionsScreen({super.key, required this.versions});
  final Versions versions;

  @override
  State<VersionsScreen> createState() => _VersionsScreenState();
}

class _VersionsScreenState extends State<VersionsScreen> {
  final Set<int> _open = {};

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), quiet = Letters.small.copyWith(color: look.cardInk2), mine = widget.versions.mine;
    return InnerPage(
      from: 'Settings',
      children: [
        const PageTitle('What changed', 'Tap a version to see more'),
        const SizedBox(height: 18),
        for (final (i, v) in widget.versions.all.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  button: true,
                  expanded: _open.contains(v.build),
                  child: InkWell(
                    onTap: () => setState(() => _open.remove(v.build) || _open.add(v.build)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 10,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(v.name, style: Letters.heading),
                                    if (v.build == mine.build) Text('on this phone', style: quiet.copyWith(fontWeight: FontWeight.w700, color: look.mark)),
                                    if (v.build > mine.build) Text('new', style: quiet.copyWith(fontWeight: FontWeight.w700, color: look.mark)),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(v.title),
                                Text('${v.date.day} ${_months[v.date.month - 1]} ${v.date.year}', style: quiet),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          TurningArrow(open: _open.contains(v.build)),
                        ],
                      ),
                    ),
                  ),
                ),
                Unfold(
                  open: _open.contains(v.build),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.only(top: 14, bottom: 18),
                    decoration: BoxDecoration(border: Border(top: BorderSide(color: look.cardInk.withValues(alpha: .1)))),
                    child: Column(
                      spacing: 10,
                      children: [
                        for (final change in v.changes)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('•', style: Letters.body.copyWith(fontWeight: FontWeight.w800, color: look.mark)),
                              const SizedBox(width: 10),
                              Expanded(child: Text(change)),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
