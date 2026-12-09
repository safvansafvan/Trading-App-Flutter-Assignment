class NumberFormate {
  NumberFormate._();

  /// Groups digits the Indian way: `1234567` → `12,34,567`.
  static String indianGrouping(int n) {
    final negative = n < 0;
    final digits = n.abs().toString();
    if (digits.length <= 3) return negative ? '-$digits' : digits;

    final head = digits.substring(0, digits.length - 3);
    final tail = digits.substring(digits.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < head.length; i++) {
      if (i > 0 && (head.length - i) % 2 == 0) buffer.write(',');
      buffer.write(head[i]);
    }
    return '${negative ? '-' : ''}$buffer,$tail';
  }

  /// Formats basis points (1 bp = 0.01 %) as a percentage with two decimals:
  /// `123` → `1.23%`, `-5` → `-0.05%`. With [signed], positives get a `+`.
  static String percentFromBps(int bps, {bool signed = false}) {
    final abs = bps.abs();
    final body = '${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}%';
    if (bps < 0) return '-$body';
    if (bps > 0 && signed) return '+$body';
    return body;
  }
}
