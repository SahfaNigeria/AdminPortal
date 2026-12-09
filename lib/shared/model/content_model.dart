import 'package:cloud_firestore/cloud_firestore.dart';

class ContentModel {
  final String id;
  final int displayOrder;
  final String imageUrl;
  final bool isActive;
  final String module;
  final String subType;
  final String type;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, String> title;
  final Map<String, String> firstParagraph;
  final Map<String, String> secParagraph;
  final Map<String, String> thirdParagraph;
  final Map<String, String> timeText;

  ContentModel({
    required this.id,
    required this.displayOrder,
    required this.imageUrl,
    required this.isActive,
    required this.module,
    required this.subType,
    required this.type,
    this.createdAt,
    this.updatedAt,
    required this.title,
    required this.firstParagraph,
    required this.secParagraph,
    required this.thirdParagraph,
    required this.timeText,
  });

  /// Helper to safely convert Firestore or JSON dynamic maps to Map<String, String>
  static Map<String, String> _parseStringMap(dynamic mapData) {
    if (mapData is Map) {
      final result = <String, String>{};
      mapData.forEach((key, value) {
        if (key != null) {
          result[key.toString()] = value?.toString() ?? '';
        }
      });
      return result;
    }
    return {};
  }

  /// Helper to parse timestamps or date representations
  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  factory ContentModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return ContentModel.fromJson(doc.data() ?? {}, doc.id);
  }

  factory ContentModel.fromJson(Map<String, dynamic> json, String id) {
    String parseString(dynamic value) => value?.toString().trim() ?? '';
    bool parseBool(dynamic value) {
      if (value == null) return true;
      if (value is bool) return value;
      if (value is num) return value != 0;
      if (value is String) {
        final normalized = value.trim().toLowerCase();
        return normalized == 'true' ||
            normalized == '1' ||
            normalized == 'active' ||
            normalized == 'yes';
      }
      return false;
    }

    int parseOrder(dynamic value) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return ContentModel(
      id: id,
      displayOrder: parseOrder(json['displayOrder']),
      imageUrl: parseString(json['imageUrl']),
      isActive: parseBool(json['isActive']),
      module: parseString(json['module']),
      subType: parseString(json['subType']),
      type: parseString(json['type']),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      title: _parseStringMap(json['title']),
      firstParagraph: _parseStringMap(json['firstParagraph']),
      secParagraph: _parseStringMap(json['secParagraph']),
      thirdParagraph: _parseStringMap(json['thirdParagraph']),
      timeText: _parseStringMap(json['timeText']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'displayOrder': displayOrder,
      'imageUrl': imageUrl,
      'isActive': isActive,
      'module': module,
      'subType': subType,
      'type': type,
      'title': title,
      'firstParagraph': firstParagraph,
      'secParagraph': secParagraph,
      'thirdParagraph': thirdParagraph,
      'timeText': timeText,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  ContentModel copyWith({
    String? id,
    int? displayOrder,
    String? imageUrl,
    bool? isActive,
    String? module,
    String? subType,
    String? type,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, String>? title,
    Map<String, String>? firstParagraph,
    Map<String, String>? secParagraph,
    Map<String, String>? thirdParagraph,
    Map<String, String>? timeText,
  }) {
    return ContentModel(
      id: id ?? this.id,
      displayOrder: displayOrder ?? this.displayOrder,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      module: module ?? this.module,
      subType: subType ?? this.subType,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      title: title ?? this.title,
      firstParagraph: firstParagraph ?? this.firstParagraph,
      secParagraph: secParagraph ?? this.secParagraph,
      thirdParagraph: thirdParagraph ?? this.thirdParagraph,
      timeText: timeText ?? this.timeText,
    );
  }

  /// Get title for a language, falling back to English or first available language
  String getTitle([String lang = 'en']) {
    if (title.containsKey(lang) && title[lang]!.isNotEmpty) {
      return title[lang]!;
    }
    if (title.containsKey('en') && title['en']!.isNotEmpty) {
      return title['en']!;
    }
    for (var val in title.values) {
      if (val.isNotEmpty) return val;
    }
    return '';
  }

  /// Get first paragraph for a language
  String getFirstParagraph([String lang = 'en']) {
    if (firstParagraph.containsKey(lang) && firstParagraph[lang]!.isNotEmpty) {
      return firstParagraph[lang]!;
    }
    if (firstParagraph.containsKey('en') && firstParagraph['en']!.isNotEmpty) {
      return firstParagraph['en']!;
    }
    for (var val in firstParagraph.values) {
      if (val.isNotEmpty) return val;
    }
    return '';
  }

  /// Get second paragraph for a language
  String getSecParagraph([String lang = 'en']) {
    if (secParagraph.containsKey(lang) && secParagraph[lang]!.isNotEmpty) {
      return secParagraph[lang]!;
    }
    if (secParagraph.containsKey('en') && secParagraph['en']!.isNotEmpty) {
      return secParagraph['en']!;
    }
    for (var val in secParagraph.values) {
      if (val.isNotEmpty) return val;
    }
    return '';
  }

  /// Get third paragraph for a language
  String getThirdParagraph([String lang = 'en']) {
    if (thirdParagraph.containsKey(lang) && thirdParagraph[lang]!.isNotEmpty) {
      return thirdParagraph[lang]!;
    }
    if (thirdParagraph.containsKey('en') && thirdParagraph['en']!.isNotEmpty) {
      return thirdParagraph['en']!;
    }
    for (var val in thirdParagraph.values) {
      if (val.isNotEmpty) return val;
    }
    return '';
  }

  /// Get time text for a language
  String getTimeText([String lang = 'en']) {
    if (timeText.containsKey(lang) && timeText[lang]!.isNotEmpty) {
      return timeText[lang]!;
    }
    if (timeText.containsKey('en') && timeText['en']!.isNotEmpty) {
      return timeText['en']!;
    }
    for (var val in timeText.values) {
      if (val.isNotEmpty) return val;
    }
    return '';
  }

  /// Returns list of language codes that have at least one non-empty title or paragraph
  List<String> get configuredLanguages {
    final languages = <String>{};
    void checkMap(Map<String, String> map) {
      map.forEach((lang, text) {
        if (text.trim().isNotEmpty) languages.add(lang);
      });
    }

    checkMap(title);
    checkMap(firstParagraph);
    checkMap(secParagraph);
    checkMap(thirdParagraph);
    checkMap(timeText);
    return languages.toList();
  }
}
