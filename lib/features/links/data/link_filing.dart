/// Turns what a person typed into a task's links field into the links that
/// get filed in the channel.
///
/// One link per line. A line is either "title | url" or a bare address; a
/// bare address gets a name from its own last readable part, because a link
/// with no name is one nobody finds again.
class LinkFiling {
  const LinkFiling._();

  static List<Map<String, String>> linksIn(
    String answer,
    String label, {
    String? name,
  }) {
    final out = <Map<String, String>>[];
    for (final line in answer.split(RegExp(r'[\n,]'))) {
      final text = line.trim();
      if (text.isEmpty) continue;
      final match = RegExp(r'https?://\S+').firstMatch(text);
      if (match == null) continue;
      final url = match.group(0)!;
      final before =
          text.substring(0, text.indexOf(url)).replaceAll('|', '').trim();
      final given = name?.trim();
      out.add({
        'name': (given != null && given.isNotEmpty)
            ? given
            : (before.isEmpty ? nameFromUrl(url) : before),
        'description': label,
        'url': url,
      });
    }
    return out;
  }

  static String nameFromUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return url;
    final parts = uri.pathSegments.where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return uri.host;
    final tail = parts.last.replaceAll(RegExp(r'[-_]'), ' ').trim();
    return tail.isEmpty ? uri.host : tail;
  }
}
