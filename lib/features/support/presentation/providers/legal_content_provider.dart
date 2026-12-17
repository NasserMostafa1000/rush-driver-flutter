import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/json_utils.dart';

class LegalSection extends Equatable {
  const LegalSection({required this.title, required this.body});

  final String title;
  final String body;

  factory LegalSection.fromJson(Map<String, dynamic> json) => LegalSection(
        title: (json['title'] ?? '').toString(),
        body: (json['body'] ?? '').toString(),
      );

  @override
  List<Object?> get props => [title, body];
}

class LegalLocaleContent extends Equatable {
  const LegalLocaleContent({
    required this.title,
    required this.noticeLabel,
    required this.notice,
    required this.sections,
    required this.footerTitle,
    required this.footerTagline,
  });

  final String title;
  final String noticeLabel;
  final String notice;
  final List<LegalSection> sections;
  final String footerTitle;
  final String footerTagline;

  factory LegalLocaleContent.fromJson(Map<String, dynamic> json) {
    final sections = Json.asList(json['sections'])
        .map((e) => LegalSection.fromJson(Json.asMap(e)))
        .where((s) => s.title.isNotEmpty || s.body.isNotEmpty)
        .toList();
    return LegalLocaleContent(
      title: (json['title'] ?? '').toString(),
      noticeLabel: (json['notice_label'] ?? '').toString(),
      notice: (json['notice'] ?? '').toString(),
      sections: sections,
      footerTitle: (json['footer_title'] ?? '').toString(),
      footerTagline: (json['footer_tagline'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props =>
      [title, noticeLabel, notice, sections, footerTitle, footerTagline];
}

class LegalDocument extends Equatable {
  const LegalDocument({
    required this.audience,
    required this.doc,
    required this.locales,
  });

  final String audience;
  final String doc;
  final Map<String, LegalLocaleContent> locales;

  LegalLocaleContent forLanguage(String languageCode) {
    return locales[languageCode] ??
        locales['en'] ??
        const LegalLocaleContent(
          title: '',
          noticeLabel: '',
          notice: '',
          sections: [],
          footerTitle: '',
          footerTagline: '',
        );
  }

  factory LegalDocument.fromJson(Map<String, dynamic> json) {
    final localesRaw = Json.asMap(json['locales']);
    final locales = <String, LegalLocaleContent>{};
    for (final entry in localesRaw.entries) {
      locales[entry.key] =
          LegalLocaleContent.fromJson(Json.asMap(entry.value));
    }
    return LegalDocument(
      audience: (json['audience'] ?? '').toString(),
      doc: (json['doc'] ?? '').toString(),
      locales: locales,
    );
  }

  @override
  List<Object?> get props => [audience, doc, locales];
}

class LegalDocQuery extends Equatable {
  const LegalDocQuery({required this.audience, required this.doc});

  final String audience;
  final String doc;

  @override
  List<Object?> get props => [audience, doc];
}

String _cacheKey(LegalDocQuery q) => 'legal_doc:${q.audience}:${q.doc}';

final legalDocumentProvider =
    FutureProvider.family<LegalDocument, LegalDocQuery>((ref, query) async {
  keepSmartAlive(ref, ttl: const Duration(minutes: 10));
  final prefs = ref.watch(sharedPreferencesProvider);
  final key = _cacheKey(query);
  final cached = _readCache(prefs, key);
  if (cached != null) return cached;

  final res = await ref.watch(dioProvider).get<Map<String, dynamic>>(
        ApiConstants.legal(query.audience, query.doc),
      );
  final body = res.data ?? const <String, dynamic>{};
  final payload = Json.asMap(body['legal'] ?? body);
  final legal = LegalDocument.fromJson(payload);
  await _writeCache(prefs, key, payload);
  return legal;
});

LegalDocument? _readCache(SharedPreferences prefs, String key) {
  final raw = prefs.getString(key);
  final exp = prefs.getInt('$key:exp');
  if (raw == null || exp == null) return null;
  if (DateTime.now().millisecondsSinceEpoch > exp) {
    prefs.remove(key);
    prefs.remove('$key:exp');
    return null;
  }
  try {
    return LegalDocument.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (_) {
    return null;
  }
}

Future<void> _writeCache(
  SharedPreferences prefs,
  String key,
  Object payload,
) async {
  await prefs.setString(key, jsonEncode(payload));
  await prefs.setInt(
    '$key:exp',
    DateTime.now().add(const Duration(hours: 6)).millisecondsSinceEpoch,
  );
}
