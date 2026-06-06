import '../config/api_config.dart';
import '../models/exam.dart';
import '../models/submit_payload.dart';
import 'api_client.dart';

class ExamService {
  ExamService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<ExamData> fetchCurrentExam({String? token}) async {
    final response = await _apiClient.get(
      ApiConfig.currentExamEndpoint,
      token: token,
    );

    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Invalid exam response');
    }

    return ExamData.fromJson(data);
  }

  Future<Map<String, dynamic>> submitResult({
    required SubmitPayload payload,
    String? token,
  }) async {
    return _apiClient.post(
      ApiConfig.submitResultEndpoint,
      body: payload.toJson(),
      token: token,
    );
  }
}
