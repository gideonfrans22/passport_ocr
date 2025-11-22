class PassportService {
  PassportService();

  /// Extracts passport number from MRZ (Machine Readable Zone)
  /// MRZ Line 2 Format: PASSPORTNO<CHECKDIGIT NATIONALITY YYMMDD CHECKDIGIT SEX YYMMDD CHECKDIGIT...
  static String extractPassportNumber(String text) {
    // Primary: Extract from MRZ second line (standardized across all passports)
    final mrzLine2Pattern = RegExp(
      r'([A-Z0-9<]{9})<?\d\s*([A-Z]{3})\s*\d{6}',
      caseSensitive: false,
    );
    final mrzMatch = mrzLine2Pattern.firstMatch(text);
    if (mrzMatch != null) {
      final passportNum = mrzMatch.group(1)?.replaceAll('<', '').trim() ?? '';
      if (passportNum.isNotEmpty && passportNum.length >= 6) {
        return passportNum;
      }
    }

    // Fallback: Label-based extraction for various passport formats
    final patterns = [
      // Standard formats
      RegExp(r'PASSPORT\s*N[O°U][.\s:]*([A-Z0-9]{6,9})', caseSensitive: false),
      RegExp(r'NO\.\s*PASPOR[^\n]*[:\s]*([A-Z0-9]{6,9})', caseSensitive: false),
      // Generic alphanumeric passport number
      RegExp(r'\b([A-Z]{1,2}\d{6,8})\b'),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final captured = match.group(1)?.trim() ?? '';
        if (captured.isNotEmpty && captured.length >= 6) {
          return captured;
        }
      }
    }
    return '';
  }

  /// Extracts full name from passport using MRZ
  /// MRZ Line 1 Format: P<COUNTRY_CODE SURNAME<<GIVEN_NAMES<<<<<<<<<<<<<<
  static String extractName(String text) {
    // Primary: Extract from MRZ first line (standardized across all passports)
    final mrzNamePattern = RegExp(
      r'P<[A-Z]{3}([A-Z]+)<<([A-Z<]+?)(?=<{2,})',
      caseSensitive: false,
    );
    final mrzMatch = mrzNamePattern.firstMatch(text);
    if (mrzMatch != null) {
      final surname = mrzMatch.group(1)?.trim() ?? '';
      final givenNames = mrzMatch.group(2)?.replaceAll('<', ' ').trim() ?? '';
      if (surname.isNotEmpty && givenNames.isNotEmpty) {
        return '$givenNames $surname';
      }
    }

    // Fallback: Label-based extraction
    final namePatterns = [
      RegExp(
        r'(?:SURNAME|NAME|NOMBRE|NOM)[:\s/]*\n?\s*([A-Z\s]+?)(?=\n|GIVEN|FIRST)',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(
        r'FULL NAME[:\s]*\n?\s*([A-Z\s]+?)(?=\n)',
        caseSensitive: false,
        multiLine: true,
      ),
    ];

    for (var pattern in namePatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final name = match.group(1)?.trim() ?? '';
        if (name.isNotEmpty && name.length > 3) {
          return name;
        }
      }
    }
    return '';
  }

  /// Extracts date of birth from passport using MRZ
  /// MRZ Line 2 Format: PASSPORTNO<CD COUNTRY YYMMDD<CD SEX YYMMDD<CD...
  static String extractDateOfBirth(String text) {
    // Primary: Extract from MRZ second line (YYMMDD format)
    final mrzDobPattern = RegExp(
      r'[A-Z0-9<]{9}<\d\s*[A-Z]{3}\s*(\d{6})<\d',
      caseSensitive: false,
    );
    final mrzMatch = mrzDobPattern.firstMatch(text);
    if (mrzMatch != null) {
      final dobYYMMDD = mrzMatch.group(1) ?? '';
      if (dobYYMMDD.length == 6) {
        return _formatMRZDate(dobYYMMDD);
      }
    }

    // Fallback: Label-based extraction for human-readable dates
    final dobPatterns = [
      RegExp(
        r'(?:DATE\s*OF\s*)?BIRTH[:\s]*\n?\s*(\d{1,2}[./\s-]+(?:[A-Z]{3}|\d{1,2})[./\s-]+\d{2,4})',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(
        r'\b(\d{1,2}\s+(?:JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)\s+\d{4})\b',
        caseSensitive: false,
      ),
    ];

    for (var pattern in dobPatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final dob = match.group(1)?.trim() ?? '';
        if (dob.isNotEmpty) {
          return dob;
        }
      }
    }
    return '';
  }

  /// Extracts date of expiry from passport using MRZ
  /// MRZ Line 2 Format: ...SEX YYMMDD<CD OPTIONAL_DATA<<<<<<<<<
  static String extractDateOfExpiry(String text) {
    // Primary: Extract from MRZ second line (YYMMDD format after sex field)
    final mrzExpiryPattern = RegExp(
      r'[A-Z0-9<]{9}<\d\s*[A-Z]{3}\s*\d{6}<\d\s*[MF<]\s*(\d{6})<',
      caseSensitive: false,
    );
    final mrzMatch = mrzExpiryPattern.firstMatch(text);
    if (mrzMatch != null) {
      final expiryYYMMDD = mrzMatch.group(1) ?? '';
      if (expiryYYMMDD.length == 6) {
        return _formatMRZDate(expiryYYMMDD);
      }
    }

    // Fallback: Label-based extraction for human-readable dates
    final expiryPatterns = [
      RegExp(
        r'(?:DATE\s*OF\s*)?EXPIR(?:Y|ATION)[:\s]*\n?\s*(\d{1,2}[./\s-]+(?:[A-Z]{3}|\d{1,2})[./\s-]+\d{2,4})',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(
        r'\b(\d{1,2}\s+(?:JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)\s+20\d{2})\b',
        caseSensitive: false,
      ),
    ];

    for (var pattern in expiryPatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final expiry = match.group(1)?.trim() ?? '';
        if (expiry.isNotEmpty) {
          return expiry;
        }
      }
    }
    return '';
  }

  /// Extracts date of issue from passport
  static String extractDateOfIssue(String text) {
    final issuePatterns = [
      RegExp(
        r'TGL\s*PENGELUARAN[/\\]?\s*DATE\s*OF\s*ISSUE[:\s]*\n?\s*(\d{1,2}\s+[A-Z]{3}\s+\d{4})',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(
        r'DATE\s*OF\s*ISSUE[:\s]*\n?\s*(\d{1,2}\s+[A-Z]{3}\s+\d{4})',
        caseSensitive: false,
        multiLine: true,
      ),
    ];

    for (var pattern in issuePatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final issue = match.group(1)?.trim() ?? '';
        if (issue.isNotEmpty) {
          return issue;
        }
      }
    }
    return '';
  }

  /// Extracts nationality from passport using MRZ
  /// MRZ Line 2 Format: PASSPORTNO<CD COUNTRY_CODE YYMMDD...
  static String extractNationality(String text) {
    // Primary: Extract from MRZ second line (3-letter country code)
    final mrzNationalityPattern = RegExp(
      r'[A-Z0-9<]{9}<\d\s*([A-Z]{3})\s*\d{6}',
      caseSensitive: false,
    );
    final mrzMatch = mrzNationalityPattern.firstMatch(text);
    if (mrzMatch != null) {
      final countryCode = mrzMatch.group(1)?.trim() ?? '';
      if (countryCode.isNotEmpty && countryCode.length == 3) {
        return _countryCodeToName(countryCode);
      }
    }

    // Fallback: Label-based extraction
    final nationalityPatterns = [
      RegExp(
        r'NATIONALITY[:\s]*\n?\s*([A-Z]+)',
        caseSensitive: false,
        multiLine: true,
      ),
    ];

    for (var pattern in nationalityPatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final nationality = match.group(1)?.trim() ?? '';
        if (nationality.isNotEmpty) {
          return nationality;
        }
      }
    }
    return '';
  }

  /// Extracts place of birth from passport
  static String extractPlaceOfBirth(String text) {
    final pobPatterns = [
      RegExp(
        r'TEMPAT\s*LAHIR\s*[/\\]\s*PLACE\s*OF\s*BIRTH[:\s]*\n?\s*([A-Z\s]+?)(?=\n|T[OD]L)',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(
        r'PLACE\s*OF\s*BIRTH[:\s]*\n?\s*([A-Z\s]+?)(?=\n)',
        caseSensitive: false,
        multiLine: true,
      ),
    ];

    for (var pattern in pobPatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final pob = match.group(1)?.trim() ?? '';
        if (pob.isNotEmpty && pob.length > 2) {
          return pob;
        }
      }
    }
    return '';
  }

  /// Extracts sex/gender from passport using MRZ
  /// MRZ Line 2 Format: ...YYMMDD<CD SEX YYMMDD...
  static String extractSex(String text) {
    // Primary: Extract from MRZ second line (M/F/< format)
    final mrzSexPattern = RegExp(
      r'[A-Z0-9<]{9}<\d\s*[A-Z]{3}\s*\d{6}<\d\s*([MF<])',
      caseSensitive: false,
    );
    final mrzMatch = mrzSexPattern.firstMatch(text);
    if (mrzMatch != null) {
      final sex = mrzMatch.group(1)?.toUpperCase() ?? '';
      if (sex == 'M' || sex == 'F') {
        return sex;
      }
    }

    // Fallback: Label-based extraction
    final sexPatterns = [
      RegExp(
        r'SEX[:\s]*\n?\s*([MF]|MALE|FEMALE|UM|LAKI|PEREMPUAN)',
        caseSensitive: false,
        multiLine: true,
      ),
    ];

    for (var pattern in sexPatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final sex = match.group(1)?.toUpperCase().trim() ?? '';
        if (sex == 'M' || sex == 'MALE' || sex == 'UM' || sex == 'LAKI')
          return 'M';
        if (sex == 'F' || sex == 'FEMALE' || sex == 'PEREMPUAN') return 'F';
      }
    }
    return '';
  }

  /// Extracts country code from passport
  static String extractCountryCode(String text) {
    final codePatterns = [
      // MRZ format: p<IDN...
      RegExp(r'p<([A-Z]{3})', caseSensitive: false),
      // Traditional label format
      RegExp(
        r'KODE\s*NEGARA\s*[/\\]\s*COUNTRY\s*CODE[:\s]*\n?\s*([A-Z]{3})',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(
        r'COUNTRY\s*CODE[:\s]*\n?\s*([A-Z]{3})',
        caseSensitive: false,
        multiLine: true,
      ),
    ];

    for (var pattern in codePatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final code = match.group(1)?.trim() ?? '';
        if (code.isNotEmpty) {
          return code;
        }
      }
    }
    return '';
  }

  /// Extracts issuing office from passport
  static String extractIssuingOffice(String text) {
    final officePatterns = [
      RegExp(
        r'KANTOR\s*YANG\s*MENGELUARKAN\s*[/\\]?\s*[I1]5SUING\s*OFFICE[:\s]*\n?\s*([A-Z\s]+?)(?=\n|p<)',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(
        r'ISSUING\s*OFFICE[:\s]*\n?\s*([A-Z\s]+?)(?=\n)',
        caseSensitive: false,
        multiLine: true,
      ),
    ];

    for (var pattern in officePatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final office = match.group(1)?.trim() ?? '';
        if (office.isNotEmpty && office.length > 2) {
          return office;
        }
      }
    }
    return '';
  }

  /// Extracts MRZ (Machine Readable Zone) lines from passport
  /// Standard format: 2 lines of 44 characters each for TD-3 (passport)
  static List<String> extractMRZ(String text) {
    final lines = <String>[];

    // Line 1: P<COUNTRY_CODE SURNAME<<GIVEN_NAMES
    final line1Pattern = RegExp(r'P<[A-Z]{3}[A-Z<]{39}', caseSensitive: false);
    final line1Match = line1Pattern.firstMatch(text);
    if (line1Match != null) {
      lines.add(line1Match.group(0) ?? '');
    }

    // Line 2: PASSPORTNO<CD COUNTRY YYMMDD CD SEX YYMMDD CD OPTIONAL<<<CD
    final line2Pattern = RegExp(r'[A-Z0-9<]{44}', caseSensitive: false);
    final line2Matches = line2Pattern.allMatches(text);
    for (var match in line2Matches) {
      final line = match.group(0) ?? '';
      // Validate it looks like MRZ line 2 (contains digits and follows line 1)
      if (line.contains(RegExp(r'\d')) && !line.startsWith('P<')) {
        lines.add(line);
        break;
      }
    }

    return lines;
  }

  /// Helper function to format MRZ date (YYMMDD) to human-readable format
  static String _formatMRZDate(String yymmdd) {
    if (yymmdd.length != 6) return yymmdd;

    final yy = int.tryParse(yymmdd.substring(0, 2)) ?? 0;
    final mm = int.tryParse(yymmdd.substring(2, 4)) ?? 0;
    final dd = int.tryParse(yymmdd.substring(4, 6)) ?? 0;

    // Assume years 00-30 are 2000s, 31-99 are 1900s
    final yyyy = yy <= 30 ? 2000 + yy : 1900 + yy;

    final months = [
      '',
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];

    if (mm >= 1 && mm <= 12) {
      return '$dd ${months[mm]} $yyyy';
    }

    return yymmdd;
  }

  /// Helper function to convert country code to name
  static String _countryCodeToName(String code) {
    final Map<String, String> countryCodes = {
      'IDN': 'INDONESIA',
      'USA': 'UNITED STATES',
      'GBR': 'UNITED KINGDOM',
      'CAN': 'CANADA',
      'AUS': 'AUSTRALIA',
      'IND': 'INDIA',
      'CHN': 'CHINA',
      'JPN': 'JAPAN',
      'KOR': 'SOUTH KOREA',
      'SGP': 'SINGAPORE',
      'MYS': 'MALAYSIA',
      'THA': 'THAILAND',
      'PHL': 'PHILIPPINES',
      'VNM': 'VIETNAM',
      'FRA': 'FRANCE',
      'DEU': 'GERMANY',
      'ITA': 'ITALY',
      'ESP': 'SPAIN',
      'NLD': 'NETHERLANDS',
      'BRA': 'BRAZIL',
      'MEX': 'MEXICO',
      'ARG': 'ARGENTINA',
    };

    return countryCodes[code.toUpperCase()] ?? code;
  }

  /// Comprehensive extraction of all passport information
  static Map<String, String> extractAllInfo(String text) {
    return {
      'passportNumber': extractPassportNumber(text),
      'name': extractName(text),
      'dateOfBirth': extractDateOfBirth(text),
      'dateOfExpiry': extractDateOfExpiry(text),
      'dateOfIssue': extractDateOfIssue(text),
      'nationality': extractNationality(text),
      'placeOfBirth': extractPlaceOfBirth(text),
      'sex': extractSex(text),
      'countryCode': extractCountryCode(text),
      'issuingOffice': extractIssuingOffice(text),
      'mrz': extractMRZ(text).join('\n'),
    };
  }
}
