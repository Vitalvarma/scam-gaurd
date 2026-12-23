enum RiskLevel { low, medium, high }

class ScanResult {
  const ScanResult({required this.id, required this.fileName, required this.date, required this.transcript, required this.score, required this.flags, required this.language});
  final String id, fileName, transcript, language;
  final DateTime date;
  final int score;
  final List<String> flags;
  RiskLevel get risk => score >= 70 ? RiskLevel.high : score >= 35 ? RiskLevel.medium : RiskLevel.low;
}

class FamilyContact {
  const FamilyContact({required this.name, required this.phone});
  final String name, phone;
  Map<String, String> toJson() => {'name': name, 'phone': phone};
  factory FamilyContact.fromJson(Map<String, dynamic> json) => FamilyContact(name: json['name'] as String, phone: json['phone'] as String);
}
