import 'package:common/common.dart';
import 'package:equatable/equatable.dart';

sealed class ReceiptSettingsState extends Equatable {
  const ReceiptSettingsState();

  @override
  List<Object?> get props => [];
}

final class ReceiptSettingsInitial extends ReceiptSettingsState {
  const ReceiptSettingsInitial();
}

final class ReceiptSettingsReady extends ReceiptSettingsState {
  const ReceiptSettingsReady({
    required this.profile,
    required this.layout,
    required this.store,
    required this.paperWidthMm,
  });

  final PrintProfile profile;
  final ReceiptLayout layout;
  final StoreSettings store;
  final int paperWidthMm;

  ReceiptSettingsReady copyWith({
    PrintProfile? profile,
    ReceiptLayout? layout,
    StoreSettings? store,
    int? paperWidthMm,
  }) {
    return ReceiptSettingsReady(
      profile: profile ?? this.profile,
      layout: layout ?? this.layout,
      store: store ?? this.store,
      paperWidthMm: paperWidthMm ?? this.paperWidthMm,
    );
  }

  @override
  List<Object?> get props => [profile, layout, store, paperWidthMm];
}

final class ReceiptSettingsFailure extends ReceiptSettingsState {
  const ReceiptSettingsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
