// Why a search found a record (packages/zeeba_shared … domain/timeline/feed.dart, `searchSnippet`): when the
// row's title does not hold the word she typed, the row shows her own words from that word on. Kept here, not in
// the package's own test folder, because the checks on GitHub run the tests in this folder.
import 'package:flutter_test/flutter_test.dart';
import 'package:zeeba_shared/zeeba_shared.dart';

AppointmentItem _appointment({String why = '', String told = ''}) =>
    AppointmentItem(
      Rec<AppointmentData>(
        id: 'a1',
        data: AppointmentData(
          date: '2026-09-22',
          who: 'Hospital clinic',
          why: why,
          told: told,
        ),
        createdAt: '2026-09-01T09:00:00.000Z',
      ),
    );

SymptomItem _note(String words) => SymptomItem(
  Rec<SymptomData>(
    id: 'n1',
    data: SymptomData(date: '2026-09-24', words: words),
    createdAt: '2026-09-24T09:00:00.000Z',
  ),
);

void main() {
  const title = 'Appointment · Hospital clinic';

  test('quotes her words from the word that matched', () {
    final item = _appointment(
      why: 'Pelvic pain and bleeding between periods since March',
    );
    expect(matchesSearch(searchText(item), 'bleeding'), isTrue);
    expect(
      searchSnippet(item, 'bleeding', title),
      '…bleeding between periods since March',
    );
    // The start of a word is enough, as it is for the search itself.
    expect(
      searchSnippet(item, 'bleed', title),
      '…bleeding between periods since March',
    );
  });

  test('a long answer is cut between words', () {
    final item = _appointment(
      told:
          'Bleeding this heavy for this long needs a scan, and I will refer '
          'you to the gynaecology clinic at the hospital',
    );
    final s = searchSnippet(item, 'bleeding', title);
    // From the start of her answer, so no "…" before it; cut at the last whole word within 40 characters.
    expect(s, 'Bleeding this heavy for this long needs…');
  });

  test('nothing to add when the title already shows the word', () {
    final item = _appointment(why: 'The hospital asked me to come back');
    expect(searchSnippet(item, 'hospital', title), '');
    expect(searchSnippet(item, 'appointment clinic', title), '');
  });

  test('a match on the day or on the kind of record has no words to quote', () {
    final item = _appointment(why: 'Check-up');
    // Found by its day, and by what it is.
    expect(matchesSearch(searchText(item), '22 sep'), isTrue);
    expect(searchSnippet(item, '22 sep', title), '');
    expect(searchSnippet(item, '22/09', title), '');
    final note = _note('Cramps all evening. Later some spotting too.');
    expect(matchesSearch(searchText(note), 'note'), isTrue);
    expect(searchSnippet(note, 'note', 'Cramps all evening'), '');
  });

  test('a note: the words past its first sentence', () {
    final note = _note('Cramps all evening. Later some spotting too.');
    // Little follows the word, so the words just before it are there too.
    expect(
      searchSnippet(note, 'spotting', 'Cramps all evening'),
      '…Later some spotting too.',
    );
  });

  test('the matched word is never alone: a few words before it when it ends her answer', () {
    final item = _appointment(
      why: 'Very sharp pain during my periods and heavy bleeding',
    );
    expect(searchSnippet(item, 'bleeding', title), '…and heavy bleeding');
    // A short answer is quoted whole, with nothing cut.
    expect(
      searchSnippet(_appointment(why: 'Heavy bleeding'), 'bleeding', title),
      'Heavy bleeding',
    );
  });
}
