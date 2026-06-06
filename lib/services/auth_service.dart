import '../config/api_config.dart';
import '../models/candidate.dart';
import 'api_client.dart';

class AuthService {
  AuthService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<String>> fetchDistricts() async {
    final response = await _apiClient.get(ApiConfig.districtsEndpoint);
    final data = response['data'];

    if (data is! List) {
      throw ApiException('Invalid districts response');
    }

    return data.map((item) => item.toString()).toList();
  }

  /// Login without caching — credentials are only held in memory via provider.
  Future<Candidate> login({
    required String district,
    required String rollNumber,
    required String fullName,
  }) async {
    final response = await _apiClient.post(
      ApiConfig.loginEndpoint,
      body: {
        'district': district,
        'roll_number': rollNumber,
        'full_name': fullName,
      },
    );

    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Invalid login response');
    }

    final candidate = Candidate.fromJson(data);
    if (candidate.id.isEmpty) {
      throw ApiException('Candidate ID not found in login response');
    }

    return candidate;
  }
}
