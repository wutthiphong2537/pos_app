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
    this.isSaving = false,
    this.isPrinting = false,
    this.isSyncing = false,
    this.message,
    this.dirty = false,
  });

  final PrintProfile profile;
  final ReceiptLayout layout;
  final StoreSettings store;
  final int paperWidthMm;
  final bool isSaving;
  final bool isPrinting;
  final bool isSyncing;
  final String? message;
  final bool dirty;

  ReceiptSettingsReady copyWith({
    PrintProfile? profile,
    ReceiptLayout? layout,
    StoreSettings? store,
    int? paperWidthMm,
    bool? isSaving,
    bool? isPrinting,
    bool? isSyncing,
    String? message,
    bool clearMessage = false,
    bool? dirty,
  }) {
    return ReceiptSettingsReady(
      profile: profile ?? this.profile,
      layout: layout ?? this.layout,
      store: store ?? this.store,
      paperWidthMm: paperWidthMm ?? this.paperWidthMm,
      isSaving: isSaving ?? this.isSaving,
      isPrinting: isPrinting ?? this.isPrinting,
      isSyncing: isSyncing ?? this.isSyncing,
      message: clearMessage ? null : (message ?? this.message),
      dirty: dirty ?? this.dirty,
    );
  }

  @override
  List<Object?> get props => [
        profile,
        layout,
        store,
        paperWidthMm,
        isSaving,
        isPrinting,
        isSyncing,
        message,
        dirty,
      ];
}

final class ReceiptSettingsFailure extends ReceiptSettingsState {
  const ReceiptSettingsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
