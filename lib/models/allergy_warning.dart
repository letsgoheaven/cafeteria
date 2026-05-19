class AllergyWarning {
  const AllergyWarning({required this.label, required this.evidence});

  final String label;
  final String evidence;
}

class AllergyWarningDetector {
  AllergyWarningDetector._();

  static const Map<String, List<String>> _keywordMap = <String, List<String>>{
    '난류': <String>['계란', '달걀', '에그', '마요네즈', '돈까스'],
    '우유': <String>['우유', '치즈', '버터', '크림', '요거트', '요구르트'],
    '메밀': <String>['메밀'],
    '땅콩': <String>['땅콩'],
    '대두': <String>['콩', '두부', '유부', '된장', '간장', '두유', '콩나물'],
    '밀': <String>['밀', '빵', '면', '우동', '라면', '만두', '튀김', '돈까스', '카레'],
    '고등어': <String>['고등어'],
    '게': <String>['게', '꽃게'],
    '새우': <String>['새우'],
    '돼지고기': <String>['돼지', '돈육', '제육', '돈까스', '햄', '소시지'],
    '복숭아': <String>['복숭아'],
    '토마토': <String>['토마토'],
    '아황산류': <String>['아황산', '와인'],
    '호두': <String>['호두'],
    '닭고기': <String>['닭', '치킨'],
    '쇠고기': <String>['소고기', '쇠고기', '우육', '불고기'],
    '오징어': <String>['오징어'],
    '조개류': <String>['조개', '굴', '전복', '홍합', '바지락'],
    '잣': <String>['잣'],
  };

  static List<AllergyWarning> detect(String menuText) {
    final normalized = menuText.replaceAll(RegExp(r'\s+'), '');
    final warnings = <AllergyWarning>[];

    for (final entry in _keywordMap.entries) {
      String? matchedKeyword;
      for (final keyword in entry.value) {
        if (normalized.contains(keyword)) {
          matchedKeyword = keyword;
          break;
        }
      }

      if (matchedKeyword != null) {
        warnings.add(
          AllergyWarning(label: entry.key, evidence: matchedKeyword),
        );
      }
    }

    return warnings;
  }
}
