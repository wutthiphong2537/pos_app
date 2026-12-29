import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../bloc/product_form/form/product_form_bloc.dart';
import '../bloc/product_form/form/product_form_event.dart';
import '../bloc/product_form/form/product_form_state.dart';
import '../bloc/product_form/save/save_product_bloc.dart';
import '../bloc/product_form/save/save_product_event.dart';
import '../bloc/product_form/save/save_product_state.dart';
import '../widgets/product_image_picker.dart';

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.productId});

  final String? productId;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _nameController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _skuController = TextEditingController();
  final _unitController = TextEditingController();
  final _priceController = TextEditingController();
  final _costController = TextEditingController();
  final _stockController = TextEditingController();
  final _expiryAlertDaysController = TextEditingController();
  final _defaultShelfLifeDaysController = TextEditingController();
  var _hydrated = false;

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _skuController.dispose();
    _unitController.dispose();
    _priceController.dispose();
    _costController.dispose();
    _stockController.dispose();
    _expiryAlertDaysController.dispose();
    _defaultShelfLifeDaysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => GetIt.I<ProductFormBloc>()
            ..add(ProductFormInitialized(productId: widget.productId)),
        ),
        BlocProvider(create: (_) => GetIt.I<SaveProductBloc>()),
      ],
      child: MultiBlocListener(
        listeners: const [
          BlocListener<ProductFormBloc, ProductFormState>(
            listenWhen: _productFormHydrateListenWhen,
            listener: _onProductFormHydrate,
          ),
          BlocListener<SaveProductBloc, SaveProductState>(
            listenWhen: _saveProductListenWhen,
            listener: _onSaveProductState,
          ),
        ],
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            title: BlocBuilder<ProductFormBloc, ProductFormState>(
              builder: (context, state) => Text(
                state is ProductFormReady && state.isEditing
                    ? 'แก้ไขสินค้า'
                    : 'เพิ่มสินค้า',
                style: AppTypography.headingH4,
              ),
            ),
          ),
          body: SafeArea(
            child: BlocBuilder<ProductFormBloc, ProductFormState>(
              builder: (context, state) => switch (state) {
                ProductFormLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                ProductFormReady() => _buildForm(context, state),
                ProductFormFailure(:final message) => Center(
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
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, ProductFormReady state) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(AppSpacing.xl.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ProductImagePicker(),
          SizedBox(height: AppSpacing.lg.h),
          CommonTextField(
            controller: _nameController,
            label: 'ชื่อสินค้า *',
            hintText: 'เช่น น้ำดื่ม 600ml',
            onChanged: (value) => context
                .read<ProductFormBloc>()
                .add(ProductFormNameChanged(value)),
          ),
          SizedBox(height: AppSpacing.lg.h),
          Row(
            children: [
              Expanded(
                child: CommonTextField(
                  controller: _barcodeController,
                  label: 'บาร์โค้ด',
                  hintText: '8850...',
                  onChanged: (value) => context
                      .read<ProductFormBloc>()
                      .add(ProductFormBarcodeChanged(value)),
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: CommonTextField(
                  controller: _skuController,
                  label: 'SKU',
                  hintText: 'SKU-001',
                  onChanged: (value) => context
                      .read<ProductFormBloc>()
                      .add(ProductFormSkuChanged(value)),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg.h),
          CommonDropdown<String?>(
            label: 'หมวดหมู่',
            hintText: state.categories.isEmpty ? 'ยังไม่มีหมวดหมู่' : 'เลือกหมวดหมู่',
            value: state.selectedCategoryId,
            enabled: state.categories.isNotEmpty,
            items: [
              const CommonDropdownOption<String?>(
                value: null,
                label: 'ไม่ระบุ',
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
                : (value) => context.read<ProductFormBloc>().add(
                      ProductFormCategoryChanged(value),
                    ),
          ),
          if (state.storageLocations.isNotEmpty) ...[
            SizedBox(height: AppSpacing.lg.h),
            Text('ตำแหน่งที่อนุญาต', style: AppTypography.captionM),
            SizedBox(height: AppSpacing.sm.h),
            Wrap(
              spacing: AppSpacing.sm.w,
              runSpacing: AppSpacing.sm.h,
              children: [
                for (final location in state.storageLocations)
                  FilterChip(
                    label: Text(location.displayLabel),
                    selected: state.selectedAllowedLocationIds
                        .contains(location.id),
                    onSelected: (_) => context.read<ProductFormBloc>().add(
                          ProductFormAllowedLocationToggled(location.id),
                        ),
                  ),
              ],
            ),
            SizedBox(height: AppSpacing.md.h),
            CommonDropdown<String?>(
              label: 'ตำแหน่งหลัก',
              hintText: 'เลือกตำแหน่งหลัก',
              value: state.selectedPrimaryLocationId,
              enabled: state.selectedAllowedLocationIds.isNotEmpty ||
                  state.storageLocations.isNotEmpty,
              items: [
                const CommonDropdownOption<String?>(
                  value: null,
                  label: 'ไม่ระบุ',
                ),
                ...state.storageLocations
                    .where(
                      (location) =>
                          state.selectedAllowedLocationIds.isEmpty ||
                          state.selectedAllowedLocationIds
                              .contains(location.id),
                    )
                    .map(
                      (location) => CommonDropdownOption<String?>(
                        value: location.id,
                        label: location.displayLabel,
                      ),
                    ),
              ],
              onChanged: (String? value) => context.read<ProductFormBloc>().add(
                    ProductFormPrimaryLocationChanged(value),
                  ),
            ),
          ],
          SizedBox(height: AppSpacing.lg.h),
          Row(
            children: [
              Expanded(
                child: CommonTextField(
                  controller: _unitController,
                  label: 'หน่วย',
                  hintText: 'ชิ้น',
                  onChanged: (value) => context
                      .read<ProductFormBloc>()
                      .add(ProductFormUnitChanged(value)),
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: CommonTextField(
                  controller: _priceController,
                  label: 'ราคาขาย *',
                  hintText: '0.00',
                  onChanged: (value) => context
                      .read<ProductFormBloc>()
                      .add(ProductFormPriceChanged(value)),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg.h),
          Row(
            children: [
              Expanded(
                child: CommonTextField(
                  controller: _costController,
                  label: 'ต้นทุน',
                  hintText: '0.00',
                  onChanged: (value) => context
                      .read<ProductFormBloc>()
                      .add(ProductFormCostChanged(value)),
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: CommonTextField(
                  controller: _stockController,
                  label: 'สต็อก',
                  hintText: '0',
                  enabled: !state.tracksExpiry,
                  onChanged: state.tracksExpiry
                      ? null
                      : (value) => context
                          .read<ProductFormBloc>()
                          .add(ProductFormStockChanged(value)),
                ),
              ),
            ],
          ),
          if (state.tracksExpiry)
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm.h),
              child: Text(
                'สต็อกสินค้าที่ติดตามอายุจัดการผ่านหน้าคลังสินค้า (รับเข้า/ปรับยอด)',
                style: AppTypography.captionM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          SizedBox(height: AppSpacing.lg.h),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: state.tracksExpiry,
            onChanged: (value) => context
                .read<ProductFormBloc>()
                .add(ProductFormTracksExpiryChanged(value)),
            title: Text('ติดตามวันหมดอายุ', style: AppTypography.bodyM),
            subtitle: Text(
              'แยกล็อตตามวันหมดอายุ — ขายแบบ FEFO',
              style: AppTypography.captionM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          if (state.tracksExpiry) ...[
            SizedBox(height: AppSpacing.md.h),
            Row(
              children: [
                Expanded(
                  child: CommonTextField(
                    controller: _expiryAlertDaysController,
                    label: 'แจ้งเตือนล่วงหน้า (วัน)',
                    hintText: '7',
                    onChanged: (value) => context.read<ProductFormBloc>().add(
                          ProductFormExpiryAlertDaysChanged(value),
                        ),
                  ),
                ),
                SizedBox(width: AppSpacing.md.w),
                Expanded(
                  child: CommonTextField(
                    controller: _defaultShelfLifeDaysController,
                    label: 'อายุเก็บมาตรฐาน (วัน)',
                    hintText: 'ไม่บังคับ',
                    onChanged: (value) => context.read<ProductFormBloc>().add(
                          ProductFormDefaultShelfLifeDaysChanged(value),
                        ),
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: AppSpacing.lg.h),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: state.isQuickKey,
            onChanged: (value) => context
                .read<ProductFormBloc>()
                .add(ProductFormQuickKeyChanged(value)),
            title: Text('แสดงในปุ่มขายดี', style: AppTypography.bodyM),
            subtitle: Text(
              'แสดงเป็นปุ่มลัดบนหน้าขาย',
              style: AppTypography.captionM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: state.earnsPoints,
            onChanged: (value) => context
                .read<ProductFormBloc>()
                .add(ProductFormEarnsPointsChanged(value)),
            title: Text('ร่วมสะสมแต้ม', style: AppTypography.bodyM),
            subtitle: Text(
              'ปิดสำหรับสินค้าที่ไม่ให้แต้ม เช่น แอลกอฮอล์',
              style: AppTypography.captionM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          if (state.fieldError != null) ...[
            SizedBox(height: AppSpacing.md.h),
            Text(
              _localizedFieldError(state.fieldError!),
              style: AppTypography.captionM.copyWith(color: AppColors.error),
            ),
          ],
          SizedBox(height: AppSpacing.xl.h),
          BlocBuilder<SaveProductBloc, SaveProductState>(
            builder: (context, saveState) {
              final isLoading = saveState is SaveProductLoading;
              return CommonButton(
                label: state.isEditing ? 'บันทึกการแก้ไข' : 'บันทึกสินค้า',
                isLoading: isLoading,
                onPressed: state.canSubmit && !isLoading
                    ? () => _submit(context, state)
                    : null,
              );
            },
          ),
          if (state.isEditing) ...[
            SizedBox(height: AppSpacing.md.h),
            BlocBuilder<SaveProductBloc, SaveProductState>(
              builder: (context, saveState) {
                final isLoading = saveState is SaveProductLoading;
                return CommonButton(
                  label: 'ปิดการขายสินค้านี้',
                  variant: CommonButtonVariant.secondary,
                  isLoading: isLoading,
                  onPressed: isLoading
                      ? null
                      : () => _confirmDeactivate(context, state.productId),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  void _submit(BuildContext context, ProductFormReady state) {
    final error = resolveProductFormFieldError(state);
    if (error != null) {
      context.read<ProductFormBloc>().add(ProductFormValidationFailed(error));
      return;
    }

    final product = state.toEntity();
    if (product == null) {
      return;
    }

    context.read<SaveProductBloc>().add(
      SaveProductSubmitted(
        product,
        pendingImagePath: state.pendingImagePath,
        removeImage: state.removeImage,
      ),
    );
  }

  Future<void> _confirmDeactivate(BuildContext context, String productId) async {
    final confirmed = await CommonDialog.showConfirm(
      context: context,
      title: 'ปิดการขายสินค้า',
      message: 'สินค้าจะไม่แสดงในหน้าขาย แต่ข้อมูลยังคงอยู่ในระบบ',
      cancelLabel: 'ยกเลิก',
      confirmLabel: 'ปิดการขาย',
      icon: Icons.visibility_off_outlined,
    );

    if (confirmed == true && context.mounted) {
      context.read<SaveProductBloc>().add(DeactivateProductSubmitted(productId));
    }
  }

  void _hydrateControllers(ProductFormReady state) {
    if (_hydrated) {
      return;
    }

    _nameController.text = state.name;
    _barcodeController.text = state.barcode;
    _skuController.text = state.sku;
    _unitController.text = state.unit;
    _priceController.text = state.price;
    _costController.text = state.cost;
    _stockController.text = state.stock;
    _expiryAlertDaysController.text = state.expiryAlertDays;
    _defaultShelfLifeDaysController.text = state.defaultShelfLifeDays;
    _hydrated = true;
  }
}

bool _productFormHydrateListenWhen(
  ProductFormState previous,
  ProductFormState current,
) =>
    current is ProductFormReady && previous is! ProductFormReady;

void _onProductFormHydrate(BuildContext context, ProductFormState state) {
  if (state is! ProductFormReady) {
    return;
  }

  final pageState = context.findAncestorStateOfType<_ProductFormPageState>();
  pageState?._hydrateControllers(state);
}

bool _saveProductListenWhen(
  SaveProductState previous,
  SaveProductState current,
) =>
    current is SaveProductSuccess ||
    current is DeactivateProductSuccess ||
    current is SaveProductFailure;

void _onSaveProductState(BuildContext context, SaveProductState state) {
  switch (state) {
    case SaveProductSuccess():
      Navigator.of(context).pop();
    case DeactivateProductSuccess():
      Navigator.of(context).pop();
    case SaveProductFailure(:final message):
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    default:
      break;
  }
}

String _localizedFieldError(ProductFormFieldError error) => switch (error) {
      ProductFormFieldError.nameRequired => 'กรุณาระบุชื่อสินค้า',
      ProductFormFieldError.identifierRequired =>
        'ต้องระบุบาร์โค้ดหรือ SKU อย่างน้อย 1 รายการ',
      ProductFormFieldError.priceInvalid => 'ราคาไม่ถูกต้อง',
      ProductFormFieldError.costInvalid => 'ต้นทุนไม่ถูกต้อง',
      ProductFormFieldError.stockInvalid => 'สต็อกไม่ถูกต้อง',
      ProductFormFieldError.expiryAlertDaysInvalid =>
        'จำนวนวันแจ้งเตือนไม่ถูกต้อง',
      ProductFormFieldError.defaultShelfLifeDaysInvalid =>
        'อายุเก็บมาตรฐานไม่ถูกต้อง',
      ProductFormFieldError.primaryLocationRequired =>
        'กรุณาเลือกตำแหน่งหลักจากตำแหน่งที่อนุญาต',
      ProductFormFieldError.primaryLocationNotAllowed =>
        'ตำแหน่งหลักต้องอยู่ในรายการตำแหน่งที่อนุญาต',
      ProductFormFieldError.cannotRemovePrimaryLocation =>
        'เลือกตำแหน่งหลักใหม่ก่อนถอดตำแหน่งนี้ออก',
    };
