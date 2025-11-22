class PassportService {
  PassportService();

  /// Extracts passport number from passports
  /// Format: X followed by 7 digits (e.g., X3860093)
  static String extractPassportNumber(String text) {
    // Try multiple patterns for passport number
    final patterns = [
      RegExp(r'NO\.\s*PASPOR[^\n]*[:\s]*([A-Z]\d{7})', caseSensitive: false),
      RegExp(r'PASSPORT\s*NO[^\n]*[:\s]*([A-Z]\d{7})', caseSensitive: false),
      RegExp(r'\b([A-Z]\d{7})\b'),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final captured = match.group(1) ?? match.group(0) ?? '';
        if (captured.isNotEmpty && RegExp(r'^[A-Z]\d{7}$').hasMatch(captured)) {
          return captured;
        }
      }
    }
    return '';
  }

  /// Extracts full name from Indonesian passport
  static String extractName(String text) {
    // Look for "NAMA LENGKAP" or "FULL NAME" label
    final namePatterns = [
      // MRZ format: p<IDNLASTNAME<<FIRSTNAME<MIDDLENAME
      RegExp(
        r'p<[A-Z]{3}([A-Z]+)<<([A-Z<]+?)(?=<{5,}|\s|$)',
        caseSensitive: false,
      ),
      // Traditional label format
      RegExp(
        r'NAMA LENGKAP\s*[/\\]\s*FULL NAME[:\s]*\n?\s*([A-Z\s]+?)(?=\n|KEWARGANEGARAAN|NATIONALITY)',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(
        r'FULL NAME[:\s]*\n?\s*([A-Z\s]+?)(?=\n|NATIONALITY)',
        caseSensitive: false,
        multiLine: true,
      ),
    ];

    for (var pattern in namePatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        // Check if it's MRZ format (has 2 groups)
        if (match.groupCount >= 2 && match.group(2) != null) {
          final lastName = match.group(1)?.trim() ?? '';
          final givenNames = match.group(2)?.replaceAll('<', ' ').trim() ?? '';
          if (lastName.isNotEmpty && givenNames.isNotEmpty) {
            return '$givenNames $lastName';
          }
        } else {
          // Traditional format
          final name = match.group(1)?.trim() ?? '';
          if (name.isNotEmpty && name.length > 3) {
            return name;
          }
        }
      }
    }
    return '';
  }

  /// Extracts date of birth from Indonesian passport
  static String extractDateOfBirth(String text) {
    // Indonesian format: DD MMM YYYY (e.g., 22 OCT 2004)
    final dobPatterns = [
      RegExp(
        r'TGL\s*LAH[nI]*[/\\]?\s*DATE\s*[DO]F\s*BIRTH[:\s]*\n?\s*(\d{1,2}\s+[A-Z]{3}\s+\d{4})',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(
        r'DATE\s*OF\s*BIRTH[:\s]*\n?\s*(\d{1,2}\s+[A-Z]{3}\s+\d{4})',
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

  /// Extracts date of expiry from Indonesian passport
  static String extractDateOfExpiry(String text) {
    // Look for expiry date
    final expiryPatterns = [
      RegExp(
        r'T[OD]L\s*HABIS\s*BERLAKU[/\\]?\s*DATE\s*OF\s*EXPIRY[:\s]*\n?\s*(\d{1,2}\s+[A-Z]{3}\s+\d{4})',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(
        r'DATE\s*OF\s*EXPIRY[:\s]*\n?\s*(\d{1,2}\s+[A-Z]{3}\s+\d{4})',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(
        r'EXPIRY[:\s]*\n?\s*(\d{1,2}\s+[A-Z]{3}\s+\d{4})',
        caseSensitive: false,
        multiLine: true,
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

  /// Extracts date of issue from Indonesian passport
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

  /// Extracts nationality from Indonesian passport
  static String extractNationality(String text) {
    final nationalityPatterns = [
      RegExp(
        r'KEWARGANEGARAAN\s*[/\\]\s*NATIONALUTY[:\s]*\n?\s*([A-Z]+)',
        caseSensitive: false,
        multiLine: true,
      ),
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
        if (nationality.isNotEmpty && nationality != 'NATIONALUTY') {
          return nationality;
        }
      }
    }
    return '';
  }

  /// Extracts place of birth from Indonesian passport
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

  /// Extracts sex/gender from Indonesian passport
  static String extractSex(String text) {
    final sexPatterns = [
      RegExp(
        r'KELAMIN[/\\]?\s*SEX[:\s]*\n?\s*([MF]|UM|LAKI|PEREMPUAN)',
        caseSensitive: false,
        multiLine: true,
      ),
      RegExp(r'SEX[:\s]*\n?\s*([MF])', caseSensitive: false, multiLine: true),
    ];

    for (var pattern in sexPatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final sex = match.group(1)?.trim() ?? '';
        // Convert Indonesian format to M/F
        if (sex == 'UM' || sex.toUpperCase() == 'LAKI') return 'M';
        if (sex.toUpperCase() == 'PEREMPUAN') return 'F';
        if (sex == 'M' || sex == 'F') return sex;
      }
    }
    return '';
  }

  /// Extracts country code from Indonesian passport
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

  /// Extracts issuing office from Indonesian passport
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
  static List<String> extractMRZ(String text) {
    final mrzPattern = RegExp(r'p<[A-Z]{3}[A-Z<]+<+\d+', caseSensitive: false);
    final matches = mrzPattern.allMatches(text);
    return matches.map((m) => m.group(0) ?? '').toList();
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
