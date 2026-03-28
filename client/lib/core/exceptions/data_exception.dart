import 'package:dio/dio.dart';

class DataException implements Exception {
  final String message;
  DataException(this.message);

  @override
  String toString() => message;

  factory DataException.fromDioError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.cancel:
        return DataException("요청이 취소되었습니다.");
      case DioExceptionType.connectionTimeout:
        return DataException("연결 시간이 초과되었습니다.");
      case DioExceptionType.receiveTimeout:
        return DataException("응답을 받는 시간이 초과되었습니다.");
      case DioExceptionType.sendTimeout:
        return DataException("요청을 보내는 시간이 초과되었습니다.");
      case DioExceptionType.connectionError:
        return DataException("서버에 연결할 수 없습니다. 네트워크 상태를 확인해주세요.");
      case DioExceptionType.badResponse:
        return _handleError(
          dioError.response?.statusCode,
          dioError.response?.data,
        );
      default:
        return DataException("알 수 없는 오류가 발생했습니다.");
    }
  }

  static DataException _handleError(int? statusCode, dynamic error) {
    if (error is Map && error.containsKey('message')) {
      return DataException(error['message']);
    }

    switch (statusCode) {
      case 400:
        return DataException("잘못된 요청입니다.");
      case 401:
        return DataException("인증에 실패했습니다. 다시 로그인해주세요.");
      case 403:
        return DataException("권한이 없습니다.");
      case 404:
        return DataException("요청한 리소스를 찾을 수 없습니다.");
      case 500:
        return DataException("서버 내부 오류가 발생했습니다.");
      default:
        return DataException("오류가 발생했습니다 (코드: $statusCode)");
    }
  }
}
