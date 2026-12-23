import 'package:flutter_test/flutter_test.dart';
import 'package:scam_guard/core/models.dart';
import 'package:scam_guard/features/scanner/scam_detector.dart';

void main() {
  group('ScamDetector', () {
    test('flags configured indicators and calculates a medium risk', () {
      final result = ScamDetector().analyze(
        id: 'test',
        fileName: 'manual transcript',
        transcript: 'Please share OTP and transfer money now.',
        language: 'English',
      );

      expect(result.flags, ['OTP/PIN requests', 'Payment demands']);
      expect(result.score, 50);
      expect(result.risk, RiskLevel.medium);
    });

    test('does not treat an unrelated mention as a configured phrase', () {
      final result = ScamDetector().analyze(
        id: 'test',
        fileName: 'manual transcript',
        transcript: 'Please call the police station tomorrow.',
        language: 'English',
      );

      expect(result.flags, isEmpty);
      expect(result.score, 0);
      expect(result.risk, RiskLevel.low);
    });

    test('matches a configured Telugu warning phrase', () {
      final result = ScamDetector().analyze(
        id: 'test',
        fileName: 'manual transcript',
        transcript: 'పోలీసులు వస్తారు',
        language: 'Telugu',
      );

      expect(result.flags, ['Threats']);
      expect(result.score, 25);
    });
  });
}
