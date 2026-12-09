import 'package:trading_app_flutter_assignment/core/constants/enums.dart';

/// Result wrapper returned by repositories so presentation code never has to
/// deal with exceptions from the data layer.
class ResponseModel<T> {
  ApiStatus status;
  String? message;
  T? data;

  ResponseModel.loading() : status = ApiStatus.loading;

  ResponseModel.success({this.message, this.data}) : status = ApiStatus.success;

  ResponseModel.error({String? message})
    : status = ApiStatus.error,
      message = message ?? genericErrorMessage;

  static const String genericErrorMessage =
      'Something went wrong. Please try again.';

  bool get isSuccess => status == ApiStatus.success;
  bool get isLoading => status == ApiStatus.loading;
  bool get hasError => status == ApiStatus.error;
}
