import 'dart:async';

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
import '../../domain/usecases/print_product_labels_usecase.dart';
import '../bloc/product_import_export/save/product_import_export_bloc.dart';
import '../bloc/product_import_export/save/product_import_export_event.dart';
import '../bloc/product_import_export/save/product_import_export_state.dart';
import '../bloc/product_list/product_list_bloc.dart';
import '../bloc/product_list/product_list_event.dart';
import '../bloc/product_list/product_list_state.dart';
import '../widgets/product_export_columns_dialog.dart';
import '../widgets/product_import_preview_dialog.dart';
import '../widgets/product_list_item.dart';
import '../widgets/product_table_columns.dart';
import '../widgets/shelf_label_print_dialog.dart';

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
    unawaited(_loadSession());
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

  static const _navy = Color(0xFF092C4C);
  static const _orange = Color(0xFFFF9025);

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
                _buildHeader(context),
                SizedBox(height: AppSpacing.lg.h),
                Expanded(child: _buildTableCard(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return BlocBuilder<ProductListBloc, ProductListState>(
      buildWhen: (previous, current) =>
          previous is ProductListReady || current is ProductListReady,
      builder: (context, state) {
        final ready = state is ProductListReady ? state : null;
        final visibleCount = ready?.visibleProducts.length ?? 0;
        final totalCount = ready?.products.length ?? 0;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('สินค้า', style: AppTypography.displayTitle),
                  SizedBox(height: 4.h),
                  Text(
                    '$visibleCount รายการจากทั้งหมด $totalCount',
                    style: AppTypography.bodyS.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (_isManager) ...[
              _ToolbarIconButton(
                tooltip: 'ส่งออก Excel',
                icon: Icons.download,
                iconColor: const Color(0xFF21A366),
                onPressed: visibleCount == 0 ? null : () => _onExport(context),
              ),
              SizedBox(width: AppSpacing.sm.w),
              _ToolbarIconButton(
                tooltip: 'ดาวน์โหลด Template',
                icon: Icons.file_download_outlined,
                onPressed: () => context
                    .read<ProductImportExportBloc>()
                    .add(const ProductTemplateExportRequested()),
              ),
              SizedBox(width: AppSpacing.sm.w),
              _ToolbarIconButton(
                tooltip: 'จัดการหมวดหมู่',
                icon: Icons.category_outlined,
                onPressed: () => context.pushCategories(),
              ),
              SizedBox(width: AppSpacing.sm.w),
              _ToolbarIconButton(
                tooltip: 'พิมพ์ป้ายราคา (รายการที่แสดง)',
                icon: Icons.local_offer_outlined,
                onPressed: visibleCount == 0
                    ? null
                    : () => _onPrintLabels(
                          context,
                          products: ready?.visibleProducts ?? const [],
                          kind: ProductLabelKind.priceTag,
                        ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              _ToolbarIconButton(
                tooltip: 'พิมพ์ป้ายชั้นวาง',
                icon: Icons.view_agenda_outlined,
                onPressed: ready == null || ready.products.isEmpty
                    ? null
                    : () => unawaited(
                          showShelfLabelPrintDialog(
                            context,
                            products: ready
                                .copyWith(searchQuery: '')
                                .visibleProducts,
                            query: ready.searchQuery,
                          ),
                        ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              _HeaderButton(
                label: 'เพิ่มสินค้า',
                icon: Icons.add,
                backgroundColor: _orange,
                onPressed: () => context.pushCreateProduct(),
              ),
              SizedBox(width: AppSpacing.sm.w),
              _HeaderButton(
                label: 'นำเข้า Excel',
                icon: Icons.upload_file_outlined,
                backgroundColor: _navy,
                onPressed: () => _onPickImportFile(context),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildTableCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(5.r),
        border: Border.all(color: AppColors.outline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33C6C6C6),
            blurRadius: 0.5,
            offset: Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildFilterBar(context),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tableWidth = constraints.maxWidth < ProductTableColumns.minWidth
                    ? ProductTableColumns.minWidth
                    : constraints.maxWidth;

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: tableWidth,
                    child: Column(
                      children: [
                        const ProductListHeader(),
                        Expanded(
                          child: BlocBuilder<ProductListBloc, ProductListState>(
                            builder: (context, state) => switch (state) {
                              ProductListInitial() => _buildLoadingList(),
                              ProductListReady(
                                :final visibleProducts,
                                :final searchQuery,
                                :final selectedCategoryId,
                                :final statusFilter,
                              ) =>
                                visibleProducts.isEmpty
                                    ? _buildEmptyState(
                                        hasFilters: searchQuery.isNotEmpty ||
                                            selectedCategoryId != null ||
                                            statusFilter !=
                                                ProductStatusFilter.all,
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    return BlocBuilder<ProductListBloc, ProductListState>(
      buildWhen: (previous, current) =>
          previous is ProductListReady || current is ProductListReady,
      builder: (context, state) {
        if (state is! ProductListReady) {
          return SizedBox(height: 64.h);
        }

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg.w,
            vertical: AppSpacing.md.h,
          ),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.outline),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 240.w,
                child: CommonSearchBar(
                  controller: searchController,
                  hintText: 'ค้นหา',
                  onChanged: (value) => context.read<ProductListBloc>().add(
                        ProductListSearchChanged(value),
                      ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 160.w,
                child: CommonDropdown<ProductStatusFilter>(
                  hintText: 'สถานะทั้งหมด',
                  value: state.statusFilter,
                  items: const [
                    CommonDropdownOption(
                      value: ProductStatusFilter.all,
                      label: 'สถานะทั้งหมด',
                    ),
                    CommonDropdownOption(
                      value: ProductStatusFilter.active,
                      label: 'เปิดขาย',
                    ),
                    CommonDropdownOption(
                      value: ProductStatusFilter.inactive,
                      label: 'ปิดขาย',
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    context.read<ProductListBloc>().add(
                          ProductListStatusFilterChanged(value),
                        );
                  },
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              SizedBox(
                width: 180.w,
                child: CommonDropdown<String?>(
                  hintText: state.categories.isEmpty
                      ? 'ยังไม่มีหมวดหมู่'
                      : 'ทุกหมวดหมู่',
                  value: state.selectedCategoryId,
                  enabled: true,
                  items: [
                    const CommonDropdownOption<String?>(
                      value: null,
                      label: 'ทุกหมวดหมู่',
                    ),
                    const CommonDropdownOption<String?>(
                      value: ProductListReady.noCategoryId,
                      label: 'ไม่มีหมวดหมู่',
                    ),
                    ...state.categories.map(
                      (category) => CommonDropdownOption<String?>(
                        value: category.id,
                        label: category.name,
                      ),
                    ),
                  ],
                  onChanged: (value) => context
                      .read<ProductListBloc>()
                      .add(ProductListCategoryChanged(value)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _onPrintLabels(
    BuildContext context, {
    required List<ProductEntity> products,
    required ProductLabelKind kind,
  }) async {
    try {
      await GetIt.I<PrintProductLabelsUseCase>()(
        products: products,
        kind: kind,
      );
    } on Object catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('พิมพ์ป้ายไม่สำเร็จ: $error')),
      );
    }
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
        categoryId: listState.selectedCategoryId ==
                ProductListReady.noCategoryId
            ? null
            : listState.selectedCategoryId,
        includeInactive:
            listState.statusFilter != ProductStatusFilter.active,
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
    return ListView.builder(
      itemCount: 8,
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
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductListItem(
          product: product,
          onTap: () => context.pushEditProduct(product.id),
          onEdit: () => context.pushEditProduct(product.id),
        );
      },
    );
  }
}

class _ToolbarIconButton extends StatelessWidget {
  const _ToolbarIconButton({
    required this.tooltip,
    required this.icon,
    this.iconColor,
    this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color? iconColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(5.r),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(5.r),
          child: Container(
            width: 34.w,
            height: 34.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(color: AppColors.outline),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 18.sp,
              color: enabled
                  ? (iconColor ?? AppColors.onSurfaceVariant)
                  : AppColors.neutralLightDarkest,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36.h,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16.sp),
        label: Text(
          label,
          style: AppTypography.bodyS.copyWith(
            color: AppColors.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.r),
          ),
        ),
      ),
    );
  }
}
