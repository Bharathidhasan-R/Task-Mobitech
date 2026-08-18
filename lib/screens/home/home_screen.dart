import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../cubits/service/service_cubit.dart';
import '../../cubits/service/service_state.dart';
import '../../data/models/product_list_model.dart';
import '../../routes/app_routes.dart';
import 'home_widgets.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late ServiceCubit _serviceCubit;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  double _scrollProgress = 0.0;
  String _searchQuery = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _serviceCubit = context.read<ServiceCubit>();
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _serviceCubit.getCategoryList("products");
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.offset;
      setState(() {
        _scrollProgress = maxScroll > 0 ? currentScroll / maxScroll : 0.0;
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim().toLowerCase();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  List<ProductListModel> _filterProducts(List<ProductListModel> products) {
    if (_searchQuery.isEmpty) return products;
    return products.where((product) {
      final title = (product.title ?? '').toLowerCase();
      final price = product.price?.toString() ?? '';
      return title.contains(_searchQuery) || price.contains(_searchQuery);
    }).toList();
  }

  void _onProductTap(ProductListModel product) {
    context.push(
      AppRoutes.categoryDetails,
      extra: product,
    );
  }

  Future<void> _handleRefresh() async {
    await _serviceCubit.getCategoryList("products");
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServiceCubit, ServiceState>(
      buildWhen: (previous, current) =>
      previous.productListLoading != current.productListLoading ||
          previous.productListData != current.productListData,
      builder: (context, state) {
        final filteredProducts = _filterProducts(state.productListData);

        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: SafeArea(
            child: Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: const Color(0xFFF7F4EE),
                elevation: 0,
                titleSpacing: 0,
                toolbarHeight: 72.h,
                title: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: 12.h,
                    horizontal: 16.w,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: const Color(0xFFEDF2F7)),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      style: TextStyle(
                        color: const Color(0xFF183954),
                        fontSize: 14.sp,
                        fontFamily: 'Figtree-Medium',
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search by name or price',
                        hintStyle: TextStyle(
                          color: const Color(0xFF183954).withOpacity(0.4),
                          fontSize: 14.sp,
                          fontFamily: 'Figtree-Medium',
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: const Color(0xFF183954).withOpacity(0.5),
                          size: 20.sp,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                          icon: Icon(
                            Icons.close,
                            size: 18.sp,
                            color: const Color(0xFF183954)
                                .withOpacity(0.5),
                          ),
                          onPressed: _clearSearch,
                        )
                            : null,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 12.h,
                          horizontal: 12.w,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              body: Builder(
                builder: (context) {
                  if (!state.productListLoading &&
                      state.productListData.isEmpty) {
                    return const Center(
                      child: Text('No products available'),
                    );
                  }

                  if (!state.productListLoading &&
                      filteredProducts.isEmpty) {
                    return Center(
                      child: Text(
                        'No results for "$_searchQuery"',
                        style: TextStyle(
                          color: const Color(0xFF183954).withOpacity(0.6),
                          fontSize: 14.sp,
                          fontFamily: 'Figtree-Medium',
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: _handleRefresh,
                    color: AppConfig.primaryColor,
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        if (state.productListLoading)
                          SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            sliver: const SliverToBoxAdapter(
                              child: ProductListSkeleton(),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                  final product = filteredProducts[index];
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 16.h),
                                    child: ProductCard(
                                      title: product.title ?? '',
                                      imagePath: product.image ?? '',
                                      price: product.price,
                                      rating: product.rating?.rate,
                                      description: product.description ?? '',
                                      onTap: () => _onProductTap(product),
                                    ),
                                  );
                                },
                                childCount: filteredProducts.length,
                              ),
                            ),
                          ),
                        SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}