import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/normalize_urdu.dart';

/// Verification states (v6 brief). Text is always shown, never colour alone.
enum VerificationStatus { verified, inReview, comingSoon }

extension VerificationStatusX on VerificationStatus {
  String get label {
    switch (this) {
      case VerificationStatus.verified:
        return 'تصدیق شدہ';
      case VerificationStatus.inReview:
        return 'تصدیق جاری ہے';
      case VerificationStatus.comingSoon:
        return 'جلد آ رہا ہے';
    }
  }

  static VerificationStatus fromJson(String value) {
    switch (value) {
      case 'verified':
        return VerificationStatus.verified;
      case 'coming_soon':
        return VerificationStatus.comingSoon;
      default:
        return VerificationStatus.inReview;
    }
  }
}

class Sher {
  final int order;
  final int? band;
  final String misra1;
  final String? misra2;

  const Sher({
    required this.order,
    required this.band,
    required this.misra1,
    required this.misra2,
  });

  factory Sher.fromJson(Map<String, dynamic> json) => Sher(
        order: json['order'] as int,
        band: json['band'] as int?,
        misra1: json['misra1'] as String,
        misra2: json['misra2'] as String?,
      );

  String get text => misra2 == null ? misra1 : '$misra1\n$misra2';
}

class Kalam {
  final String id;
  final String slug;
  final String qistId;
  final String title;
  final VerificationStatus status;
  final String language;
  final String? occasionNote;
  final String? note;
  final String? sourceBook;
  final String? sourceSilsila;
  final bool isIncomplete;
  final String? openingVerse;
  final List<Sher> shers;

  /// Locked (PDF-only) Kalam carry no verse text at all.
  final bool locked;
  final bool titleUncertain;
  final String? firstLine;

  const Kalam({
    required this.id,
    required this.slug,
    required this.qistId,
    required this.title,
    required this.status,
    required this.language,
    this.occasionNote,
    this.note,
    this.sourceBook,
    this.sourceSilsila,
    this.isIncomplete = false,
    this.openingVerse,
    this.shers = const [],
    this.locked = false,
    this.titleUncertain = false,
    this.firstLine,
  });

  factory Kalam.readable(Map<String, dynamic> json) {
    final shers = (json['shers'] as List)
        .map((e) => Sher.fromJson(e as Map<String, dynamic>))
        .toList();
    return Kalam(
      id: json['id'] as String,
      slug: json['slug'] as String,
      qistId: json['qist'] as String,
      title: json['title'] as String,
      status: VerificationStatusX.fromJson(json['status'] as String),
      language: json['language'] as String? ?? 'ur',
      occasionNote: json['occasionNote'] as String?,
      note: json['note'] as String?,
      sourceBook: json['sourceBook'] as String?,
      sourceSilsila: json['sourceSilsila'] as String?,
      isIncomplete: json['isIncomplete'] as bool? ?? false,
      openingVerse: json['openingVerse'] as String?,
      shers: shers,
      titleUncertain: json['titleUncertain'] as bool? ?? false,
    );
  }

  factory Kalam.locked(Map<String, dynamic> json) => Kalam(
        id: json['id'] as String,
        slug: json['slug'] as String,
        qistId: json['qist'] as String,
        title: json['title'] as String,
        status: VerificationStatusX.fromJson(json['status'] as String),
        language: json['language'] as String? ?? 'ur',
        locked: true,
        titleUncertain: json['titleUncertain'] as bool? ?? false,
        firstLine: json['firstLine'] as String?,
      );

  /// Normalised search haystack: title + opening verse + all shers.
  String get searchText {
    if (locked) return normalizeUrdu(title);
    final parts = <String>[title];
    if (openingVerse != null) parts.add(openingVerse!);
    for (final s in shers) {
      parts.add(s.misra1);
      if (s.misra2 != null) parts.add(s.misra2!);
    }
    return normalizeUrdu(parts.join(' '));
  }
}

class Qist {
  final String id;
  final String slug;
  final String title;
  final String theme;
  final VerificationStatus state;
  final int? kalamCount;
  final bool locked;
  final String compiler;
  final String? lockedNote;

  const Qist({
    required this.id,
    required this.slug,
    required this.title,
    required this.theme,
    required this.state,
    required this.kalamCount,
    required this.locked,
    required this.compiler,
    this.lockedNote,
  });

  factory Qist.fromJson(Map<String, dynamic> json) => Qist(
        id: json['id'] as String,
        slug: json['slug'] as String,
        title: json['title'] as String,
        theme: json['theme'] as String? ?? '',
        state: VerificationStatusX.fromJson(json['state'] as String),
        kalamCount: json['kalamCount'] as int?,
        locked: json['locked'] as bool? ?? false,
        compiler: json['compiler'] as String? ?? '',
        lockedNote: json['lockedNote'] as String?,
      );
}

class Catalogue {
  final List<Qist> qists;
  final List<Kalam> kalam;
  final List<Kalam> lockedKalam;
  final String verificationNote;

  const Catalogue({
    required this.qists,
    required this.kalam,
    required this.lockedKalam,
    required this.verificationNote,
  });

  static Future<Catalogue> load() async {
    final raw = await rootBundle.loadString('assets/data/catalogue.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return Catalogue(
      qists: (json['qists'] as List)
          .map((e) => Qist.fromJson(e as Map<String, dynamic>))
          .toList(),
      kalam: (json['kalam'] as List)
          .map((e) => Kalam.readable(e as Map<String, dynamic>))
          .toList(),
      lockedKalam: (json['lockedKalam'] as List)
          .map((e) => Kalam.locked(e as Map<String, dynamic>))
          .toList(),
      verificationNote: json['verificationNote'] as String? ?? '',
    );
  }

  Qist qistById(String id) => qists.firstWhere((q) => q.id == id);

  List<Kalam> kalamOfQist(String qistId) =>
      kalam.where((k) => k.qistId == qistId).toList();

  List<Kalam> lockedOfQist(String qistId) =>
      lockedKalam.where((k) => k.qistId == qistId).toList();

  Kalam? byId(String id) {
    for (final k in kalam) {
      if (k.id == id) return k;
    }
    for (final k in lockedKalam) {
      if (k.id == id) return k;
    }
    return null;
  }
}
