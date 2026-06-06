class Candidate {
  const Candidate({
    required this.id,
    required this.district,
    required this.rollNumber,
    required this.fullName,
    this.status,
    this.token,
  });

  final String id;
  final String district;
  final String rollNumber;
  final String fullName;
  final String? status;
  final String? token;

  factory Candidate.fromJson(Map<String, dynamic> json) {
    return Candidate(
      id: (json['id'] ??
              json['candidate_id'] ??
              json['_id'] ??
              '')
          .toString(),
      district: (json['district'] ?? '').toString(),
      rollNumber: (json['roll_number'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      status: json['status']?.toString(),
      token: json['token']?.toString(),
    );
  }
}