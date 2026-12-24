import 'dart:convert';

import 'models.dart';

/// Pasted cards that can't be used. [message] is for the owner.
class BadCards implements Exception {
  const BadCards(this.message);
  final String message;
}

/// Reads cards that Claude wrote as JSON: `{"cards": [{"kind": "word", "sub": "New words", "body": {…}}]}`.
/// Null when the text is not that, so it is a normal note. All the cards are good, or none is taken.
/// The place is `sub_id` like in the contract, or `sub` with its name.
List<Flashcard>? readCards(String text, {required List<Sub> subs, required DateTime now}) {
  final start = text.indexOf('{'), end = text.lastIndexOf('}');
  if (!RegExp(r'^\s*(```\w*\s*)?\{\s*"cards"\s*:').hasMatch(text)) return null;
  final Object? json;
  try {
    json = jsonDecode(text.substring(start, end + 1));
  } on Object {
    throw const BadCards('These cards are cut off or broken. Copy them again.');
  }
  final list = (json as Map)['cards'];
  if (list is! List || list.isEmpty) throw const BadCards('There are no cards in it.');

  final at = stamp(now);
  return [
    for (final (i, item) in list.indexed)
      if (item case {'body': {'title': final String title}} when title.trim().isNotEmpty)
        Flashcard(
          id: switch (item['id']) {
            final String id when _uuid.hasMatch(id) => id.toLowerCase(),
            _ => newId(),
          },
          sub: subs.where((s) => s.id == item['sub_id'] || s.name.toLowerCase() == '${item['sub']}'.toLowerCase()).firstOrNull ?? noSub,
          kindName: item['kind'] is String ? item['kind'] as String : Kind.question.name,
          body: (item['body'] as Map).cast(),
          state: CardState.inbox,
          createdAt: at,
          updatedAt: at,
        )
      else
        throw BadCards('Card ${i + 1} has no title.'),
  ];
}

final _uuid = RegExp(r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$', caseSensitive: false);
