import '../models/candidate.dart';

/// Holds logged-in user data in memory for the current session only.
/// Cleared on logout — login credentials are never persisted.
class UserSession {
  String? candidateId;
  String? rollNumber;
  String? fullName;
  String? district;
  String? status;

  bool get isLoggedIn => candidateId != null && candidateId!.isNotEmpty;

  void save(Candidate candidate) {
    candidateId = candidate.id;
    rollNumber = candidate.rollNumber;
    fullName = candidate.fullName;
    district = candidate.district;
    status = candidate.status;
  }

  void clear() {
    candidateId = null;
    rollNumber = null;
    fullName = null;
    district = null;
    status = null;
  }
}
