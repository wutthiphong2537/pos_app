import 'package:app_design_system/app_design_system.dart';
import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/router/products_navigator.dart';
import '../../domain/entities/product_entity.dart';
import '../bloc/product_import_export/save/product_import_export_bloc.dart';
import '../bloc/product_import_export/save/product_import_export_event.dart';
import '../bloc/product_import_export/save/product_import_export_state.dart';
import '../bloc/product_list/product_list_bloc.dart';
import '../bloc/product_list/product_list_event.dart';
import '../bloc/product_list/product_list_state.dart';
import '../widgets/product_export_columns_dialog.dart';
import '../widgets/product_import_preview_dialog.dart';
import '../widgets/product_list_item.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final _searchController = TextEditingController();
  StaffSession? _session;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final session = await GetIt.I<GetStaffSessionUseCase>().call();
    if (!mounted) {
      return;
    }
    setState(() => _session = session);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              GetIt.I<ProductListBloc>()..add(const ProductListStarted()),
        ),
        BlocProvider(create: (_) => GetIt.I<ProductImportExportBloc>()),
      ],
      child: _ProductsView(
        searchController: _searchController,
        session: _session,
      ),
    );
  }
}

class _ProductsView extends StatelessWidget {
  const _ProductsView({required this.searchController, required this.session});

  final TextEditingController searchController;
  final StaffSession? session;

  bool get _isManager =>
      session != null && StaffPermissions.isManager(session!.role);

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductImportExportBloc, ProductImportExportState>(
      listener: _onImportExportState,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xl.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('สินค้า', style: AppTypography.displayTitle),
                    ),
                    if (_isManager) ...[
                      CommonButton(
                        label: 'Template',
                        expand: false,
                        variant: CommonButtonVariant.secondary,
                        onPressed: () => context
                            .read<ProductImportExportBloc>()
                            .add(const ProductTemplateExportRequested()),
                      ),
                      SizedBox(width: AppSpacing.sm.w),
                      CommonButton(
                        label: 'ส่งออก Excel',
                        expand: false,
                        variant: CommonButtonVariant.secondary,
                        onPressed: () => _onExport(context),
                      ),
                      SizedBox(width: AppSpacing.sm.w),
                      CommonButton(
                        label: 'นำเข้า Excel',
                        expand: false,
                        variant: CommonButtonVariant.secondary,
                        onPressed: () => _onPickImportFile(context),
                      ),
                      SizedBox(width: AppSpacing.sm.w),
                      CommonButton(
                        label: 'หมวดหมู่',
                        expand: false,
                        variant: CommonButtonVariant.secondary,
                        onPressed: () => context.pushCategories(),
                      ),
                      SizedBox(width: AppSpacing.sm.w),
                      CommonButton(
                        label: 'เพิ่มสินค้า',
                        expand: false,
                        onPressed: () => context.pushCreateProduct(),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: AppSpacing.lg.h),
                CommonSearchBar(
                  controller: searchController,
                  hintText: 'ค้นหาชื่อ, บาร์โค้ด, SKU',
                  onChanged: (value) => context.read<ProductListBloc>().add(
                    ProductListSearchChanged(value),
                  ),
                ),
                SizedBox(height: AppSpacing.md.h),
                BlocBuilder<ProductListBloc, ProductListState>(
                  buildWhen: (previous, current) =>
                      previous is ProductListReady ||
                      current is ProductListReady,
                  builder: (context, state) {
                    if (state is! ProductListReady) {
                      return const SizedBox.shrink();
                    }

                    return Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: CommonDropdown<String?>(
                            hintText: state.categories.isEmpty
                                ? 'ยังไม่มีหมวดหมู่'
                                : 'ทุกหมวดหมู่',
                            value: state.selectedCategoryId,
                            enabled: state.categories.isNotEmpty,
                            items: [
                              const CommonDropdownOption<String?>(
                                value: null,
                                label: 'ทุกหมวดหมู่',
                              ),
                              ...state.categories.map(
                                (category) => CommonDropdownOption<String?>(
                                  value: category.id,
                                  label: category.name,
                                ),
                              ),
                            ],
                            onChanged: state.categories.isEmpty
                                ? null
                                : (value) => context
                                      .read<ProductListBloc>()
                                      .add(ProductListCategoryChanged(value)),
                          ),
                        ),
                        SizedBox(width: AppSpacing.lg.w),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'แสดงปิดใช้งาน',
                              style: AppTypography.bodyM.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            SizedBox(width: AppSpacing.sm.w),
                            Switch(
                              value: state.showInactive,
                              onChanged: (value) => context
                                  .read<ProductListBloc>()
                                  .add(ProductListShowInactiveToggled(value)),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                SizedBox(height: AppSpacing.lg.h),
                Expanded(
                  child: BlocBuilder<ProductListBloc, ProductListState>(
                    builder: (context, state) => switch (state) {
                      ProductListInitial() => _buildLoadingList(),
                      ProductListReady(
                        :final visibleProducts,
                        :final searchQuery,
                        :final selectedCategoryId,
                      ) =>
                        visibleProducts.isEmpty
                            ? _buildEmptyState(
                                hasFilters:
                                    searchQuery.isNotEmpty ||
                                    selectedCategoryId != null,
                              )
                            : _buildList(context, visibleProducts),
                      ProductListFailure(:final message) => Center(
                        child: Text(
                          message,
                          style: AppTypography.bodyM.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onExport(BuildContext context) async {
    final listState = context.read<ProductListBloc>().state;
    if (listState is! ProductListReady) {
      return;
    }

    final columns = await showProductExportColumnsDialog(context);
    if (!context.mounted || columns == null || columns.isEmpty) {
      return;
    }

    context.read<ProductImportExportBloc>().add(
      ProductExportRequested(
        categoryId: listState.selectedCategoryId,
        includeInactive: listState.showInactive,
        columns: columns,
      ),
    );
  }

  Future<void> _onPickImportFile(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx', 'xls', 'csv'],
      withData: false,
    );
    if (!context.mounted || result == null || result.files.isEmpty) {
      return;
    }

    final path = result.files.single.path;
    if (path == null) {
      return;
    }

    context.read<ProductImportExportBloc>().add(
      ProductImportPreviewRequested(filePath: path),
    );
  }

  Future<void> _onImportExportState(
    BuildContext context,
    ProductImportExportState state,
  ) async {
    if (state is ProductExportReady) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(state.file.filePath, name: state.file.fileName)],
          subject: state.file.fileName,
        ),
      );
      if (!context.mounted) {
        return;
      }
      context.read<ProductImportExportBloc>().add(
        const ProductImportExportReset(),
      );
      return;
    }

    if (state is ProductImportPreviewReady) {
      final confirmed = await ProductImportPreviewDialog.show(
        context: context,
        preview: state.preview,
      );
      if (!context.mounted) {
        return;
      }

      if (confirmed == true) {
        context.read<ProductImportExportBloc>().add(
          ProductImportConfirmed(
            filePath: state.filePath,
            mode: state.preview.mode,
          ),
        );
      } else {
        context.read<ProductImportExportBloc>().add(
          const ProductImportExportReset(),
        );
      }
      return;
    }

    if (state is ProductImportSuccess) {
      final result = state.result;
      await CommonDialog.showWarning(
        context: context,
        title: 'นำเข้าสำเร็จ',
        message:
            'เพิ่ม ${result.created} · อัปเดต ${result.updated} · ข้าม ${result.skipped}'
            '${result.failed > 0 ? ' · ล้มเหลว ${result.failed}' : ''}',
        okLabel: 'ตกลง',
      );
      if (!context.mounted) {
        return;
      }
      if (state.errorLogFile != null) {
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile(
                state.errorLogFile!.filePath,
                name: state.errorLogFile!.fileName,
              ),
            ],
            subject: state.errorLogFile!.fileName,
            text: 'รายการแถวที่นำเข้าไม่สำเร็จ',
          ),
        );
      }
      if (!context.mounted) {
        return;
      }
      context.read<ProductImportExportBloc>().add(
        const ProductImportExportReset(),
      );
      return;
    }

    if (state is ProductImportExportFailure) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.message)));
      context.read<ProductImportExportBloc>().add(
        const ProductImportExportReset(),
      );
    }
  }

  Widget _buildLoadingList() {
    return ListView.separated(
      itemCount: 6,
      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md.h),
      itemBuilder: (_, _) => ProductListItem(
        product: ProductListItem.skeletonPlaceholder,
        isLoading: true,
      ),
    );
  }

  Widget _buildEmptyState({bool hasFilters = false}) {
    return Center(
      child: Text(
        hasFilters
            ? 'ไม่พบสินค้าตามเงื่อนไขที่เลือก'
            : 'ยังไม่มีสินค้า — กด "เพิ่มสินค้า" เพื่อเริ่มต้น',
        style: AppTypography.bodyM.copyWith(color: AppColors.onSurfaceVariant),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<ProductEntity> products) {
    return ListView.separated(
      itemCount: products.length,
      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md.h),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductListItem(
          product: product,
          onTap: () => context.pushEditProduct(product.id),
        );
      },
    );
  }
}
