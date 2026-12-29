import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/features/links/data/link_filing.dart';

void main() {
  test('a bare address is filed with a name taken from its own path', () {
    final links = LinkFiling.linksIn(
      'https://deepmind.google/research/alphafold-notes',
      'Research',
    );
    expect(links, hasLength(1));
    expect(links.single['url'], 'https://deepmind.google/research/alphafold-notes');
    expect(links.single['name'], 'alphafold notes');
    expect(links.single['description'], 'Research');
  });

  test('a title before the address becomes the name', () {
    final links = LinkFiling.linksIn(
      'Design file | https://figma.com/file/abc',
      'Design',
    );
    expect(links.single['name'], 'Design file');
    expect(links.single['url'], 'https://figma.com/file/abc');
  });

  test('several links, one per line, and a line with no address is skipped',
      () {
    final links = LinkFiling.linksIn(
      'First | https://example.com/a\nnot a link\nhttps://example.com/b',
      'Docs',
    );
    expect(links, hasLength(2));
    expect(links.first['name'], 'First');
    expect(links.last['url'], 'https://example.com/b');
  });

  test('nothing typed files nothing', () {
    expect(LinkFiling.linksIn('   ', 'Docs'), isEmpty);
    expect(LinkFiling.linksIn('just words', 'Docs'), isEmpty);
  });

  test('the caption the uploader wrote is the name the link files under', () {
    final links = LinkFiling.linksIn(
      'https://example.com/a',
      'Research',
      name: 'The circuit we will work on',
    );
    expect(links.single['name'], 'The circuit we will work on');
    expect(links.single['url'], 'https://example.com/a');
  });
}
