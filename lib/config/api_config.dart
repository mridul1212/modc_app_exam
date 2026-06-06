class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://192.168.7.173:7009';

  static const String loginEndpoint = '/candidates/login';
  static const String districtsEndpoint = '/candidates/districts';
  static const String currentExamEndpoint = '/exams/current-exam';
  static const String submitResultEndpoint = '/result';
}
