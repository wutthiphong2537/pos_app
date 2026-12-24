import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../domain/repositories/coupon_repository.dart';
import '../../domain/usecases/print_coupon_usecase.dart';
import '../widgets/coupon_campaign_overview.dart';
import '../widgets/coupon_campaign_tile.dart';
import '../widgets/coupon_code_card.dart';

class CouponsPrintPage extends StatefulWidget {
  const CouponsPrintPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CouponsPrintPage()));
  }

  @override
  State<CouponsPrintPage> createState() => _CouponsPrintPageState();
}

class _CouponsPrintPageState extends State<CouponsPrintPage> {
  List<CouponCampaignSummary> _campaigns = const [];
  CouponCampaignSummary? _selected;
  List<PrintableCoupon> _codes = const [];
  bool _loading = true;
  bool _printing = false;
  String? _error;
  int _sharedCopies = 1;
  int _uniqueIssueCount = 1;
  StreamSubscription<void>? _couponsSub;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    _couponsSub = GetIt.I<SyncService>().couponsChangedStream.listen((_) {
      unawaited(_reloadSelected());
    });
  }

  @override
  void dispose() {
    unawaited(_couponsSub?.cancel());
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final campaigns = await GetIt.I<CouponRepository>().listCampaigns();
      if (!mounted) return;
      setState(() {
        _campaigns = campaigns;
        _loading = false;
        _selected = campaigns.isEmpty ? null : campaigns.first;
      });
      if (campaigns.isNotEmpty) {
        await _loadCodes(campaigns.first.rule.id);
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _reloadSelected() async {
    final selectedId = _selected?.rule.id;
    final campaigns = await GetIt.I<CouponRepository>().listCampaigns();
    if (!mounted) return;
    CouponCampaignSummary? selected;
    if (selectedId != null) {
      for (final campaign in campaigns) {
        if (campaign.rule.id == selectedId) {
          selected = campaign;
          break;
        }
      }
    }
    selected ??= campaigns.isEmpty ? null : campaigns.first;
    setState(() {
      _campaigns = campaigns;
      _selected = selected;
    });
    if (selected != null) {
      await _loadCodes(selected.rule.id);
    }
  }

  Future<void> _loadCodes(String campaignId) async {
    final codes = await GetIt.I<CouponRepository>().listPrintable(campaignId);
    if (!mounted) return;
    setState(() => _codes = codes);
  }

  Future<void> _printOne(PrintableCoupon coupon) async {
    setState(() => _printing = true);
    try {
      await GetIt.I<PrintCouponUseCase>()(
        code: coupon.code,
        campaign: coupon.campaign,
        copies: coupon.campaign.codeMode == 'shared' ? _sharedCopies : 1,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('พิมพ์คูปอง ${coupon.code} แล้ว')));
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  Future<void> _printUnused() async {
    setState(() => _printing = true);
    try {
      for (final coupon in _codes) {
        await GetIt.I<PrintCouponUseCase>()(
          code: coupon.code,
          campaign: coupon.campaign,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('พิมพ์คูปอง ${_codes.length} ใบแล้ว')),
      );
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  Future<void> _issueAndPrint() async {
    final selected = _selected;
    if (selected == null) return;
    setState(() => _printing = true);
    try {
      final issued = await GetIt.I<CouponRepository>().issueUniqueCoupons(
        campaignId: selected.rule.id,
        count: _uniqueIssueCount,
      );
      for (final coupon in issued) {
        await GetIt.I<PrintCouponUseCase>()(
          code: coupon.code,
          campaign: coupon.campaign,
        );
      }
      await _reloadSelected();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ออกและพิมพ์คูปองย่อย ${issued.length} ใบแล้ว')),
      );
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  void _selectCampaign(CouponCampaignSummary campaign) {
    if (_printing || campaign.rule.id == _selected?.rule.id) return;
    setState(() {
      _selected = campaign;
      _codes = const [];
    });
    unawaited(_loadCodes(campaign.rule.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('พิมพ์คูปอง'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(3.h),
          child: _printing
              ? LinearProgressIndicator(
                  minHeight: 3.h,
                  color: AppColors.brand,
                  backgroundColor: AppColors.highlightLightest,
                )
              : SizedBox(height: 3.h),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return _EmptyState(
        message: _error!,
        action: CommonButton(
          label: 'ลองใหม่',
          expand: false,
          onPressed: () => unawaited(_load()),
        ),
      );
    }
    if (_campaigns.isEmpty) {
      return const _EmptyState(
        message: 'ยังไม่มีแคมเปญคูปอง\nสร้างได้ที่เว็บหลังร้าน เมนูคูปอง',
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 300.w,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(right: BorderSide(color: AppColors.outline)),
          ),
          child: ListView.separated(
            padding: EdgeInsets.all(AppSpacing.md.w),
            itemCount: _campaigns.length + 1,
            separatorBuilder: (_, _) => SizedBox(height: AppSpacing.sm.h),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Text(
                  'แคมเปญ (${_campaigns.length})',
                  style: AppTypography.captionM.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                );
              }
              final campaign = _campaigns[index - 1];
              return CouponCampaignTile(
                summary: campaign,
                selected: campaign.rule.id == _selected?.rule.id,
                onTap: () => _selectCampaign(campaign),
              );
            },
          ),
        ),
        Expanded(child: _buildDetail()),
      ],
    );
  }

  Widget _buildDetail() {
    final selected = _selected;
    if (selected == null) return const SizedBox.shrink();
    final isShared = selected.rule.codeMode == 'shared';

    return ListView(
      padding: EdgeInsets.all(AppSpacing.lg.w),
      children: [
        CouponCampaignOverview(summary: selected),
        SizedBox(height: AppSpacing.md.h),
        CommonCard(
          showShadow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.print_outlined, color: AppColors.brand),
                  SizedBox(width: AppSpacing.sm.w),
                  Expanded(
                    child: Text(
                      'พิมพ์ออกเครื่องพิมพ์ใบเสร็จ',
                      style: AppTypography.headingH4.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                isShared
                    ? 'พิมพ์รหัสร่วมได้หลายสำเนา ตัดกระดาษหลังแต่ละใบ'
                    : 'ออกรหัสใหม่ตามจำนวน หรือพิมพ์ซ้ำใบที่ยังไม่ใช้ได้เนื้อหาเดิม ตัดกระดาษหลังแต่ละใบ',
                style: AppTypography.bodyS.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppSpacing.md.h),
              Wrap(
                spacing: AppSpacing.sm.w,
                runSpacing: AppSpacing.sm.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _CountStepper(
                    label: isShared ? 'จำนวนสำเนา' : 'จำนวนใบ',
                    value: isShared ? _sharedCopies : _uniqueIssueCount,
                    min: 1,
                    max: isShared ? 20 : 200,
                    enabled: !_printing,
                    onChanged: (value) => setState(() {
                      if (isShared) {
                        _sharedCopies = value;
                      } else {
                        _uniqueIssueCount = value;
                      }
                    }),
                  ),
                  if (isShared)
                    CommonButton(
                      label: 'พิมพ์รหัสร่วม',
                      expand: false,
                      leading: const Icon(Icons.print_outlined, size: 18),
                      onPressed: _printing || _codes.isEmpty
                          ? null
                          : () => unawaited(_printOne(_codes.first)),
                    )
                  else ...[
                    CommonButton(
                      label: 'ออกคูปองย่อยแล้วพิมพ์',
                      expand: false,
                      leading: const Icon(Icons.add, size: 18),
                      onPressed: _printing
                          ? null
                          : () => unawaited(_issueAndPrint()),
                    ),
                    CommonButton(
                      label: 'พิมพ์ซ้ำใบที่ยังไม่ใช้ (${_codes.length})',
                      expand: false,
                      variant: CommonButtonVariant.secondary,
                      leading: const Icon(Icons.replay, size: 18),
                      onPressed: _printing || _codes.isEmpty
                          ? null
                          : () => unawaited(_printUnused()),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg.h),
        Text(
          isShared ? 'รหัสคูปอง' : 'คูปองที่ยังไม่ใช้ (${_codes.length})',
          style: AppTypography.headingH4.copyWith(color: AppColors.onSurface),
        ),
        SizedBox(height: AppSpacing.sm.h),
        if (_codes.isEmpty)
          Container(
            padding: EdgeInsets.all(AppSpacing.lg.w),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              border: Border.all(color: AppColors.outline),
            ),
            child: Text(
              isShared
                  ? 'ยังไม่มีรหัสร่วม — ซิงก์ข้อมูลอีกครั้ง'
                  : 'ยังไม่มีคูปองที่ยังไม่ใช้ — กด "ออกคูปองย่อยแล้วพิมพ์"',
              textAlign: TextAlign.center,
              style: AppTypography.bodyS.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240.w,
              mainAxisExtent: 76.h,
              crossAxisSpacing: AppSpacing.sm.w,
              mainAxisSpacing: AppSpacing.sm.h,
            ),
            itemCount: _codes.length,
            itemBuilder: (context, index) {
              final coupon = _codes[index];
              return CouponCodeCard(
                coupon: coupon,
                onPrint: _printing || !coupon.canPrint
                    ? null
                    : () => unawaited(_printOne(coupon)),
              );
            },
          ),
      ],
    );
  }
}

class _CountStepper extends StatelessWidget {
  const _CountStepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      padding: EdgeInsets.only(left: AppSpacing.md.w),
      decoration: BoxDecoration(
        color: AppColors.neutralLightLight,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.bodyS.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          SizedBox(width: AppSpacing.sm.w),
          IconButton(
            onPressed: enabled && value > min
                ? () => onChanged(value - 1)
                : null,
            icon: const Icon(Icons.remove),
            color: AppColors.brand,
          ),
          SizedBox(
            width: 36.w,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTypography.headingH4.copyWith(
                color: AppColors.onSurface,
              ),
            ),
          ),
          IconButton(
            onPressed: enabled && value < max
                ? () => onChanged(value + 1)
                : null,
            icon: const Icon(Icons.add),
            color: AppColors.brand,
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CouponIconAvatar(size: 64.w),
            SizedBox(height: AppSpacing.md.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            if (action != null) ...[SizedBox(height: AppSpacing.md.h), action!],
          ],
        ),
      ),
    );
  }
}
