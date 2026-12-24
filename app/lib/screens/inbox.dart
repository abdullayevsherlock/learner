import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/deck.dart';
import '../data/models.dart';
import '../look.dart';
import '../widgets/pieces.dart';
import 'note.dart';
import 'sort.dart';

/// New cards that wait for a yes or no, and the rough notes.
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key, required this.deck});
  final Deck deck;

  Future<void> _open(BuildContext context, Note note) async {
    final text = TextEditingController(text: note.text);
    final saved = await writeNote(
      context,
      title: 'Your note',
      text: text,
      save: 'Save',
      onSave: (text) {
        deck.changeNote(note, text);
        return 'Saved.';
      },
      onDelete: () => deck.deleteNote(note),
    );
    if (saved != null && context.mounted) showNote(context, saved);
  }

  /// Like in the Library; cards without a place come last.
  int _order(Category c) => c == noCategory ? deck.categories.length : deck.categories.indexOf(c);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: deck,
    builder: (context, _) {
      final look = Look.of(context), cards = deck.inbox, notes = deck.notes;
      return PageBody(
        bottom: cards.isEmpty
            ? null
            : BigKey(
                'Look through them',
                onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => SortScreen(deck: deck, cards: cards))),
              ),
        children: [
          PageTitle(cards.isEmpty ? 'Inbox' : countOf(cards.length, 'new card'), cards.isEmpty ? 'No new cards' : 'Keep the good ones, drop the rest'),
          const SizedBox(height: 18),
          if (cards.isEmpty)
            const Panel(
              child: Padding(padding: EdgeInsets.all(20), child: Text('Ask Claude for cards, copy them, and paste them under “+”. They land here first.')),
            )
          else
            for (final (i, category) in ({for (final c in cards) c.sub.home}.toList()..sort((a, b) => _order(a) - _order(b))).indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              Panel(
                child: BandRow(
                  category: category,
                  title: category.name,
                  line: {for (final c in cards) if (c.sub.home == category) c.sub.name}.join(', '),
                  trailing: Text('${cards.where((c) => c.sub.home == category).length}', style: Letters.count),
                ),
              ),
            ],
          const SizedBox(height: 28),
          Text('Rough notes', style: Letters.heading.copyWith(color: look.ink)),
          const SizedBox(height: 2),
          Text(
            notes.isEmpty ? 'Press “+” when you learn something. Rough is fine.' : 'Claude turns these into cards later',
            style: Letters.small.copyWith(color: look.ink2),
          ),
          const SizedBox(height: 12),
          if (notes.isNotEmpty)
            Panel(
              child: Column(
                children: [
                  for (final (i, note) in notes.indexed)
                    InkWell(
                      onTap: () => _open(context, note),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 52),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: look.cardInk.withValues(alpha: .1)))),
                        child: Row(
                          children: [
                            Expanded(child: Text(note.text, maxLines: 3, overflow: TextOverflow.ellipsis)),
                            const SizedBox(width: 12),
                            Icon(LucideIcons.pencil, size: 18, color: look.cardInk2),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}
