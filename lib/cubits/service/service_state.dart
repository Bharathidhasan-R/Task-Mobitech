import 'package:equatable/equatable.dart';
import '../../data/models/product_list_model.dart';

class ServiceState extends Equatable {
  final bool productListLoading;
  final List<ProductListModel> productListData;

  ServiceState({
    this.productListLoading = false,
    List<ProductListModel>? productListData,
  }) : productListData = productListData ?? const [];

  ServiceState copyWith({
    bool? productListLoading,
    List<ProductListModel>? categoryListData,
  }) {
    return ServiceState(
      productListLoading: productListLoading ?? this.productListLoading,
      productListData: categoryListData ?? this.productListData,
    );
  }

  @override
  List<Object?> get props => [productListLoading, productListData];
}