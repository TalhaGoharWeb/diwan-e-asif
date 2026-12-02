/// Urdu search normalisation (display text is never normalised — only the
/// search index and the query are).
///
/// Maps Arabic letter forms to their Urdu forms, unifies hamza/alef
/// variants, strips diacritics, tatweel and zero-width joiners, and
/// collapses whitespace. Based on the v6/v7 design spec; the mapping is a
/// standard character rule, written here in our own code.
String normalizeUrdu(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    var c = rune;
    // Arabic yeh / farsi yeh / alef maksura -> Urdu yeh (ی U+06CC).
    if (c == 0x064A || c == 0x06D2 || c == 0x0649) c = 0x06CC;
    // Arabic kaf -> Urdu kaf (ک U+06A9).
    if (c == 0x0643) c = 0x06A9;
    // heh variants -> Urdu heh (ہ U+06C1).
    if (c == 0x06BE || c == 0x0629 || c == 0x06C3) c = 0x06C1;
    // Alef variants -> plain alef.
    if (c == 0x0622 || c == 0x0623 || c == 0x0625 || c == 0x0671) c = 0x0627;
    // Waw with hamza -> waw.
    if (c == 0x0624) c = 0x0648;
    // Yeh with hamza -> yeh.
    if (c == 0x0626) c = 0x06CC;
    // Strip diacritics (zabar/zer/pesh/shadd/sukun, hamza above/below,
    // etc.), superscript alef, tatweel and zero-width characters.
    if ((c >= 0x064B && c <= 0x065F) ||
        c == 0x0670 ||
        c == 0x0640 ||
        c == 0x200C ||
        c == 0x200D ||
        c == 0xFEFF) {
      continue;
    }
    buffer.writeCharCode(c);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}
