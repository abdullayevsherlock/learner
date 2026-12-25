import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/deck.dart';
import '../data/sync.dart';
import '../data/versions.dart';
import '../look.dart';
import '../widgets/pieces.dart';
import 'inbox.dart';
import 'library.dart';
import 'note.dart';
import 'settings.dart';
import 'today.dart';

/// The four tabs and the menu bar under them.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.deck, required this.versions, this.sync});
  final Deck deck;
  final Versions versions;
  final Sync? sync;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _draft = TextEditingController(); // what is written under "+" stays until it is saved
  late final _life = AppLifecycleListener(
    onResume: () {
      widget.deck.refresh();
      widget.sync?.open();
    },
    onHide: () => widget.sync?.close(),
  );

  @override
  void initState() {
    super.initState();
    _life; // starts listening
    widget.sync?.open();
    widget.deck.onSaveFailed = () {
      if (mounted) showNote(context, 'The phone could not save that. Is it full?');
    };
  }

  @override
  void dispose() {
    _life.dispose();
    _draft.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final saved = await writeNote(
      context,
      title: 'What did you learn?',
      text: _draft,
      save: 'Save to Inbox',
      onSave: (text) => switch (widget.deck.add(text)) {
        null => 'Saved in the Inbox.',
        0 => 'These cards are already here.',
        final n => '${countOf(n, 'new card')} in the Inbox.',
      },
    );
    if (saved == null || !mounted) return;
    _draft.clear();
    showNote(context, saved);
  }

  void _go(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _tab == 0, // back goes to Today first, then out
    onPopInvokedWithResult: (left, _) => left ? null : _go(0),
    child: Ground(
      menu: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: _MenuBar(
          tab: _tab,
          onTab: _go,
          onAdd: _add,
          deck: widget.deck,
        ),
        body: IndexedStack(
          index: _tab,
          children: [
            TodayScreen(deck: widget.deck, onInbox: () => _go(2)),
            LibraryScreen(deck: widget.deck),
            InboxScreen(deck: widget.deck),
            _Progress(widget.versions, widget.sync),
          ],
        ),
      ),
    ),
  );
}

/// Not built yet, except the way to Settings.
class _Progress extends StatelessWidget {
  const _Progress(this.versions, this.sync);
  final Versions versions;
  final Sync? sync;

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      const PageTitle('Progress', 'Not built yet'),
      const SizedBox(height: 18),
      const Panel(
        child: Padding(padding: EdgeInsets.all(20), child: Text('What you remember, and what keeps slipping, will be here.')),
      ),
      const SizedBox(height: 18),
      Panel(
        child: PanelRow(
          title: 'Settings',
          line: 'Version ${versions.mine.name}',
          icon: LucideIcons.settings,
          onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => SettingsScreen(versions: versions, sync: sync))),
        ),
      ),
    ],
  );
}

class _MenuBar extends StatelessWidget {
  const _MenuBar({required this.tab, required this.onTab, required this.onAdd, required this.deck});
  final int tab;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;
  final Deck deck;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    Widget item(int i, String label, IconData icon) {
      final on = i == tab, colour = on ? look.mark : look.cardInk2;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          child: InkResponse(
            onTap: () => onTab(i),
            radius: 40,
            child: SizedBox(
              height: 56,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  i == 2 ? _Count(deck, child: Icon(icon, size: 22, color: colour)) : Icon(icon, size: 22, color: colour),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1),
                    style: TextStyle(fontSize: 12.5, height: 1.42, fontWeight: on ? FontWeight.w800 : FontWeight.w700, color: colour),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: look.card,
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: look.cardInk.withValues(alpha: .12)))),
        child: Padding(
          padding: EdgeInsets.fromLTRB(8, 7, 8, 5 + MediaQuery.viewPaddingOf(context).bottom),
          child: Row(
            children: [
              item(0, 'Today', LucideIcons.sun),
              item(1, 'Library', LucideIcons.library),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Semantics(
                  label: 'Add',
                  button: true,
                  child: Material(
                    color: look.accent,
                    borderRadius: BorderRadius.circular(Corner.button),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onAdd,
                      child: SizedBox.square(dimension: 52, child: Icon(LucideIcons.plus, size: 22, color: look.accentInk)),
                    ),
                  ),
                ),
              ),
              item(2, 'Inbox', LucideIcons.inbox),
              item(3, 'Progress', LucideIcons.chartNoAxesColumn),
            ],
          ),
        ),
      ),
    );
  }
}

/// How many new cards wait, on the Inbox icon.
class _Count extends StatelessWidget {
  const _Count(this.deck, {required this.child});
  final Deck deck;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return ListenableBuilder(
      listenable: deck,
      child: child,
      builder: (context, child) {
        final n = deck.inbox.length;
        return Badge(
          isLabelVisible: n > 0,
          backgroundColor: look.accent,
          textColor: look.accentInk,
          label: Text(n > 99 ? '99+' : '$n', textScaler: TextScaler.noScaling),
          child: child,
        );
      },
    );
  }
}
