class BanglaHelper {
  static const List<String> _bnDigits = [
    '০',
    '১',
    '২',
    '৩',
    '৪',
    '৫',
    '৬',
    '৭',
    '৮',
    '৯',
  ];
  static const List<String> _bnMonths = [
    'জানুয়ারি',
    'ফেব্রুয়ারি',
    'মার্চ',
    'এপ্রিল',
    'মে',
    'জুন',
    'জুলাই',
    'আগস্ট',
    'সেপ্টেম্বর',
    'অক্টোবর',
    'নভেম্বর',
    'ডিসেম্বর',
  ];

  // ইংরেজি সংখ্যাকে বাংলায় রূপান্তর
  static String toBanglaNumber(dynamic input) {
    String str = input.toString();
    for (int i = 0; i < 10; i++) {
      str = str.replaceAll(i.toString(), _bnDigits[i]);
    }
    return str;
  }

  // বাংলা তারিখ ফরম্যাট (যেমন: ৮ ডিসেম্বর, ২০২৬)
  static String formatBanglaDate(DateTime date) {
    String day = toBanglaNumber(date.day);
    String month = _bnMonths[date.month - 1];
    String year = toBanglaNumber(date.year);
    return '$day $month, $year';
  }

  // সম্ভাব্য প্রসবের তারিখ (EDD = LMP + ২৮০ দিন)
  static DateTime calculateEDD(DateTime lmp) {
    return lmp.add(const Duration(days: 280));
  }

  // বর্তমান সপ্তাহ ও দিন হিসাব
  static Map<String, dynamic> calculatePregnancyProgress(DateTime lmp) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(lmp.year, lmp.month, lmp.day);

    int totalDays = today.difference(start).inDays;
    if (totalDays < 0) totalDays = 0;
    if (totalDays > 294) totalDays = 294; // সর্বোচ্চ ৪২ সপ্তাহ

    int weeks = (totalDays ~/ 7) + 1;
    int days = totalDays % 7;
    int remainingDays = 280 - totalDays;
    if (remainingDays < 0) remainingDays = 0;

    String trimester;
    if (weeks <= 13) {
      trimester = '১ম ত্রৈমাসিক (1st Trimester)';
    } else if (weeks <= 27) {
      trimester = '২য় ত্রৈমাসিক (2nd Trimester)';
    } else {
      trimester = '৩য় ত্রৈমাসিক (3rd Trimester)';
    }

    double progressPercent = (totalDays / 280).clamp(0.0, 1.0);

    return {
      'weeks': weeks,
      'days': days,
      'totalDays': totalDays,
      'remainingDays': remainingDays,
      'trimester': trimester,
      'progress': progressPercent,
    };
  }

  // বাংলা প্রমিত সংক্ষিপ্ত পূরণবাচক সংখ্যা (১ম, ২য়, ৩য় ... ১১তম, ৪০তম)
  static String toBanglaOrdinal(int number) {
    if (number <= 0) return toBanglaNumber(number);

    switch (number) {
      case 1:
        return '১ম';
      case 2:
        return '২য়';
      case 3:
        return '৩য়';
      case 4:
        return '৪র্থ';
      case 5:
        return '৫ম';
      case 6:
        return '৬ষ্ঠ';
      case 7:
        return '৭ম';
      case 8:
        return '৮ম';
      case 9:
        return '৯ম';
      case 10:
        return '১০ম';
      default:
        return '${toBanglaNumber(number)}তম';
    }
  }
}
