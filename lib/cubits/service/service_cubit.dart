import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/network/api_service.dart';
import '../../data/models/product_list_model.dart';
import '../../routes/app_router.dart';
import '../../utils/common.dart';
import 'service_state.dart';

class ServiceCubit extends Cubit<ServiceState> {
  final CommonFunctions commonFunctions = CommonFunctions();

  ServiceCubit() : super(ServiceState()) {
    getCategoryList("products");
  }

  String _extractDioError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please try again.';
      case DioExceptionType.badResponse:
        if (dioError.response?.statusCode == 404) {
          return 'API endpoint not found. Please contact support.';
        } else if (dioError.response?.statusCode == 500) {
          return 'Server error. Please try again later.';
        } else if (dioError.response?.data != null) {
          if (dioError.response?.data is Map &&
              dioError.response?.data["msg"] != null) {
            return dioError.response?.data["msg"];
          } else if (dioError.response?.data is String) {
            return dioError.response?.data;
          }
          return 'Error: ${dioError.response?.statusCode}';
        }
        return 'Something went wrong';
      case DioExceptionType.cancel:
        return 'Request cancelled';
      case DioExceptionType.connectionError:
        return 'No internet connection';
      default:
        return 'Network error. Please check your connection.';
    }
  }

  /// --------------------------Category List------------------------------------------
  Future<void> getCategoryList(String endPoint) async {
    emit(state.copyWith(productListLoading: true));
    try {
      final homeResponse = await ApiService().get(endpoint: endPoint);
      if (homeResponse.statusCode == 200 || homeResponse.statusCode == 201) {
        final List<dynamic> data = homeResponse.data as List<dynamic>;
        emit(
          state.copyWith(
            categoryListData: ProductListModel.fromJsonList(data),
          ),
        );
      } else {
        commonFunctions.errorSnackBar(
          AppRouter.overlayContext!,
          "Server error occurred",
        );
      }
    } on DioException catch (e) {
      commonFunctions.errorSnackBar(
        AppRouter.overlayContext!,
        _extractDioError(e),
      );
    } catch (e) {
      debugPrint("Exception: ${e.toString()}");
      commonFunctions.errorSnackBar(
        AppRouter.overlayContext!,
        'Something went wrong',
      );
    } finally {
      emit(state.copyWith(productListLoading: false));
    }
  }
}