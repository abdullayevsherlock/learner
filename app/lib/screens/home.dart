import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/deck.dart';
import '../look.dart';
import '../widgets/pieces.dart';
import 'library.dart';
import 'today.dart';

/// The four tabs and the menu bar under them.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.deck});
  final Deck deck;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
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
          onAdd: () => showNote(context, 'Adding cards comes in the next step.'),
        ),
        body: IndexedStack(
          index: _tab,
          children: [
            TodayScreen(deck: widget.deck),
            LibraryScreen(deck: widget.deck),
            const _Later('Inbox', 'New cards from Claude will land here. You keep the good ones.'),
            const _Later('Progress', 'What you remember, and what keeps slipping, will be here.'),
          ],
        ),
      ),
    ),
  );
}

/// A tab that is not built yet.
class _Later extends StatelessWidget {
  const _Later(this.title, this.line);
  final String title, line;

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      PageTitle(title, 'Not built yet'),
      const SizedBox(height: 18),
      Panel(child: Padding(padding: const EdgeInsets.all(20), child: Text(line))),
    ],
  );
}

class _MenuBar extends StatelessWidget {
  const _MenuBar({required this.tab, required this.onTab, required this.onAdd});
  final int tab;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;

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
                  Icon(icon, size: 22, color: colour),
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
