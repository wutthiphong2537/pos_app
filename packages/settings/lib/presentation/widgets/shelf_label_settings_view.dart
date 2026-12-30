import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:products/products.dart';

import '../bloc/shelf_label_settings/shelf_label_settings_bloc.dart';

class ShelfLabelSettingsView extends StatelessWidget {
  const ShelfLabelSettingsView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        GetIt.I<ShelfLabelSettingsBloc>()
          ..add(const ShelfLabelSettingsLoaded()),
    child: BlocBuilder<ShelfLabelSettingsBloc, ShelfLabelSettingsState>(
      builder: (context, state) {
        final settings = state.settings;
        if (settings == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final selected = settings.profileById(state.selectedId);
        final layout = selected.layout;
        final blue = Pastel.of('blue');
        final orange = Pastel.of('orange');
        final green = Pastel.of('green');
        return ColoredBox(
          color: PastelColors.page,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 320.w,
                child: ListView(
                  padding: EdgeInsets.all(16.r),
                  children: [
                    PastelCard(
                      palette: blue,
                      child: Text(
                        'ออกแบบป้ายได้ที่เว็บ › ตั้งค่า › ป้ายชั้นวาง แท็บเล็ตจะอัปเดตอัตโนมัติ พิมพ์ได้จากหน้าสินค้า',
                        style: AppTypography.bodyS.copyWith(color: blue.ink),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    for (final p in settings.profiles)
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: Material(
                          color: p.id == selected.id
                              ? orange.slotBg
                              : PastelColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                            side: BorderSide(
                              color: p.id == selected.id
                                  ? orange.accent
                                  : PastelColors.border,
                              width: p.id == selected.id ? 2 : 1,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => context
                                .read<ShelfLabelSettingsBloc>()
                                .add(ShelfLabelSettingsSelected(p.id)),
                            child: Padding(
                              padding: EdgeInsets.all(12.r),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.name,
                                          style: AppTypography.bodyM.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: PastelColors.ink,
                                          ),
                                        ),
                                        Text(
                                          '${p.layout.sizeLabel} · ${p.layout.sheet.perPage} ดวง/แผ่น',
                                          style: AppTypography.bodyS.copyWith(
                                            color: PastelColors.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (p.id == settings.activeProfileId)
                                    PastelChip(
                                      label: 'แบบหลัก',
                                      background: green.bgFrom,
                                      foreground: green.accentDark,
                                      fontSize: 11,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(32.r),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 520.w),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          boxShadow: Pastel.shadow(blue),
                        ),
                        child: ShelfLabelPreview(
                          layout: layout,
                          data: ShelfLabelData.sample(
                            storeName: state.storeName,
                            promoGroup: layout.promoGroup,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
