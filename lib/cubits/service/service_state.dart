import 'package:equatable/equatable.dart';
import '../../data/models/product_list_model.dart';

class ServiceState extends Equatable {
  final bool categoryListLoading;
  final List<ListModel> categoryListData;

  ServiceState({
    this.categoryListLoading = false,
    List<ListModel>? categoryListData,
  }) : categoryListData = categoryListData ?? const [];

  ServiceState copyWith({
    bool? categoryListLoading,
    List<ListModel>? categoryListData,
  }) {
    return ServiceState(
      categoryListLoading: categoryListLoading ?? this.categoryListLoading,
      categoryListData: categoryListData ?? this.categoryListData,
    );
  }

  @override
  List<Object?> get props => [categoryListLoading, categoryListData];
}