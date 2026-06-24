import 'package:agrivision_farmer_mobile/models/analysis_result.dart';
import 'package:agrivision_farmer_mobile/models/farmer_profile.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

class SoilApiService {
  SoilApiService(this.baseUrl)
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 45),
        ),
      );

  final String baseUrl;
  final Dio _dio;

  Future<bool> checkHealth() async {
    if (baseUrl.trim().isEmpty) {
      return false;
    }
    try {
      final response = await _dio.get<Object?>('/health');
      return response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
    } catch (_) {
      return false;
    }
  }

  Future<AnalysisResult> analyzeSoil({
    required FarmerProfile farmer,
    required XFile photo,
  }) async {
    if (baseUrl.trim().isEmpty) {
      throw const SoilApiException(
        'Please set the analysis service address in Profile before analyzing soil.',
      );
    }

    try {
      final formData = FormData.fromMap({
        'farmer_name': farmer.name.trim(),
        'phone_number': farmer.phoneNumber.trim(),
        'email_address': farmer.emailAddress.trim(),
        'field_location': farmer.fieldLocation.trim(),
        'notification_preference': 'None',
        'file': await MultipartFile.fromFile(photo.path, filename: photo.name),
      });

      final response = await _dio.post<Map<String, Object?>>(
        '/analyze-soil',
        data: formData,
      );

      final data = response.data;
      if (data == null || data['success'] != true) {
        throw const SoilApiException(
          'The analysis service did not return a completed result.',
        );
      }

      return AnalysisResult.fromApi(json: data, imagePath: photo.path);
    } on DioException catch (error) {
      final detail = error.response?.data;
      if (detail is Map && detail['detail'] is String) {
        throw SoilApiException(detail['detail'] as String);
      }
      throw const SoilApiException(
        'Unable to analyze the image. Check the analysis service address and try again.',
      );
    }
  }

  Future<List<AnalysisResult>> fetchScanRecords(FarmerProfile farmer) async {
    if (baseUrl.trim().isEmpty) {
      return [];
    }

    try {
      final response = await _dio.get<Object?>(
        '/records',
        queryParameters: {
          'email_address': farmer.emailAddress.trim(),
          'phone_number': farmer.phoneNumber.trim(),
        },
      );
      final data = response.data;
      if (data is! List) {
        return [];
      }

      return data
          .whereType<Map>()
          .map((item) => item.cast<String, Object?>())
          .map(AnalysisResult.fromBackendRecord)
          .toList();
    } catch (_) {
      return [];
    }
  }
}

class SoilApiException implements Exception {
  const SoilApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
