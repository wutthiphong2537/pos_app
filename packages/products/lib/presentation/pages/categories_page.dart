import 'package:app_design_system/app_design_system.dart';
import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../domain/entities/category_entity.dart';
import '../bloc/category_list/category_list_bloc.dart';
import '../bloc/category_list/category_list_event.dart';
import '../bloc/category_list/category_list_state.dart';
import '../bloc/category_save/category_save_bloc.dart';
import '../bloc/category_save/category_save_event.dart';
import '../bloc/category_save/category_save_state.dart';
import '../widgets/category_form_dialog.dart';
import '../widgets/category_list_item.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final _searchController = TextEditingController();
  bool _isManager = false;

  @override
  void initState() {
    super.initState();
    _loadAccess();
  }

  Future<void> _loadAccess() async {
    final session = await GetIt.I<GetStaffSessionUseCase>().call();
    if (!mounted) {
      return;
    }
    setState(() {
      _isManager =
          session != null && StaffPermissions.isManager(session.role);
    });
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
              GetIt.I<CategoryListBloc>()..add(const CategoryListStarted()),
        ),
        BlocProvider(create: (_) => GetIt.I<CategorySaveBloc>()),
      ],
      child: BlocListener<CategorySaveBloc, CategorySaveState>(
        listenWhen: _categorySaveFeedbackListenWhen,
        listener: _onCategorySaveFeedback,
        child: _CategoriesView(
          searchController: _searchController,
          isManager: _isManager,
        ),
      ),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView({
    required this.searchController,
    required this.isManager,
  });

  final TextEditingController searchController;
  final bool isManager;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('จัดการหมวดหมู่', style: AppTypography.headingH4),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CommonSearchBar(
                      controller: searchController,
                      hintText: 'ค้นหาหมวดหมู่',
                      onChanged: (value) => context
                          .read<CategoryListBloc>()
                          .add(CategoryListSearchChanged(value)),
                    ),
                  ),
                  if (isManager) ...[
                    SizedBox(width: AppSpacing.md.w),
                    CommonButton(
                      label: 'เพิ่มหมวด',
                      expand: false,
                      onPressed: () => showCategoryFormDialog(
                        context: context,
                        saveBloc: context.read<CategorySaveBloc>(),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: AppSpacing.lg.h),
              Expanded(
                child: BlocBuilder<CategoryListBloc, CategoryListState>(
                  builder: (context, state) => switch (state) {
                    CategoryListInitial() => _buildLoadingList(),
                    CategoryListReady(:final visibleCategories) =>
                      visibleCategories.isEmpty
                          ? _buildEmptyState()
                          : _buildList(context, visibleCategories),
                    CategoryListFailure(:final message) => Center(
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
    );
  }

  Widget _buildLoadingList() {
    return ListView.separated(
      itemCount: 6,
      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md.h),
      itemBuilder: (_, _) => CategoryListItem(
        category: CategoryListItem.skeletonPlaceholder,
        isLoading: true,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'ยังไม่มีหมวดหมู่ — กด "เพิ่มหมวด" เพื่อเริ่มต้น',
        style: AppTypography.bodyM.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<CategoryEntity> categories,
  ) {
    final saveBloc = context.read<CategorySaveBloc>();
    final listBloc = context.read<CategoryListBloc>();

    return ListView.separated(
      itemCount: categories.length,
      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md.h),
      itemBuilder: (context, index) {
        final category = categories[index];
        return CategoryListItem(
          category: category,
          onTap: isManager
              ? () => showCategoryFormDialog(
                    context: context,
                    saveBloc: saveBloc,
                    category: category,
                  )
              : null,
          onDelete: isManager ? () => _confirmDelete(context, category) : null,
          onMoveUp: isManager
              ? () => listBloc.add(
                    CategoryMoveSubmitted(categoryId: category.id, up: true),
                  )
              : null,
          onMoveDown: isManager
              ? () => listBloc.add(
                    CategoryMoveSubmitted(categoryId: category.id, up: false),
                  )
              : null,
          canMoveUp: isManager && index > 0,
          canMoveDown: isManager && index < categories.length - 1,
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CategoryEntity category,
  ) async {
    final message = category.productCount > 0
        ? 'หมวด "${category.name}" มีสินค้า ${category.productCount} รายการ — ลบไม่ได้'
        : 'ต้องการลบหมวด "${category.name}" หรือไม่?';

    final confirmed = await CommonDialog.showConfirm(
      context: context,
      title: 'ลบหมวดหมู่',
      message: message,
      cancelLabel: 'ยกเลิก',
      confirmLabel: 'ลบ',
      icon: Icons.delete_outline_rounded,
      iconColor: AppColors.errorMedium,
      iconBackgroundColor: AppColors.errorLight,
    );

    if (confirmed != true || !context.mounted || category.productCount > 0) {
      return;
    }

    context.read<CategorySaveBloc>().add(CategoryDeleteSubmitted(category));
  }
}

bool _categorySaveFeedbackListenWhen(
  CategorySaveState previous,
  CategorySaveState current,
) =>
    previous is CategorySaveLoading &&
    (current is CategoryDeleteSuccess || current is CategorySaveFailure);

void _onCategorySaveFeedback(BuildContext context, CategorySaveState state) {
  switch (state) {
    case CategoryDeleteSuccess():
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ลบหมวดหมู่แล้ว')),
      );
    case CategorySaveFailure(:final message):
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    default:
      break;
  }
}
