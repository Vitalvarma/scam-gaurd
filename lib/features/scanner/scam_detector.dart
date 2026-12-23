import '../../core/models.dart';

/// Transparent baseline rules engine. This is NOT the trained multilingual ML model.
/// Replace/augment this class with the team's validated ONNX classifier when ready.
class ScamDetector {
  static const Map<String, List<String>> _patterns = {
    'Threats': ['digital arrest', 'police case', 'arrest warrant', 'మీరు అరెస్ట్', 'పోలీసులు వస్తారు', 'गिरफ्तार', 'पुलिस केस'],
    'Urgency': ['immediately', 'right now', 'within 10 minutes', 'urgent', 'వెంటనే', 'ఇప్పుడే', 'तुरंत', 'अभी'],
    'OTP/PIN requests': ['share otp', 'tell me the otp', 'otp చెప్పండి', 'పిన్ చెప్పండి', 'ओटीपी बताएं', 'पिन बताएं'],
    'Secrecy': ["don't tell anyone", 'keep this secret', 'do not inform your family', 'ఎవరికీ చెప్పకండి', 'किसी को मत बताना'],
    'Payment demands': ['transfer money', 'send money', 'upi payment', 'bank transfer', 'డబ్బులు పంపండి', 'డబ్బు ట్రాన్స్ఫర్', 'पैसे भेजें'],
    'KYC/link requests': ['kyc update', 'click this link', 'account will be blocked', 'కేవైసీ అప్డేట్', 'లింక్ క్లిక్', 'केवाईसी अपडेट', 'लिंक पर क्लिक'],
  };

  ScanResult analyze({required String id, required String fileName, required String transcript, required String language}) {
    final text = transcript.toLowerCase();
    final found = <String>[];
    var score = 0;
    _patterns.forEach((category, phrases) {
      if (phrases.any(text.contains)) { found.add(category); score += category == 'OTP/PIN requests' || category == 'Payment demands' || category == 'Threats' ? 25 : 15; }
    });
    if (found.length >= 3) score += 10;
    if (score > 100) score = 100;
    return ScanResult(id: id, fileName: fileName, date: DateTime.now(), transcript: transcript, score: score, flags: found, language: language);
  }
}
