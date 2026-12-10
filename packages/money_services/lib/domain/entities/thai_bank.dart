/// Major Thai banks for transfer slip picker (presentation maps [brandColorArgb]).
class ThaiBank {
  const ThaiBank({
    required this.code,
    required this.nameTh,
    required this.brandColorArgb,
    required this.logoFile,
  });

  final String code;
  final String nameTh;
  final int brandColorArgb;

  /// Asset filename under `assets/banks/` (Omise banks-logo, without extension).
  final String logoFile;

  String get logoAsset => 'assets/banks/$logoFile.svg';

  static const List<ThaiBank> all = [
    ThaiBank(
      code: 'KBANK',
      nameTh: 'ธนาคารกสิกรไทย',
      brandColorArgb: 0xFF138F2D,
      logoFile: 'kbank',
    ),
    ThaiBank(
      code: 'SCB',
      nameTh: 'ธนาคารไทยพาณิชย์',
      brandColorArgb: 0xFF4E2E7F,
      logoFile: 'scb',
    ),
    ThaiBank(
      code: 'BBL',
      nameTh: 'ธนาคารกรุงเทพ',
      brandColorArgb: 0xFF1E4598,
      logoFile: 'bbl',
    ),
    ThaiBank(
      code: 'KTB',
      nameTh: 'ธนาคารกรุงไทย',
      brandColorArgb: 0xFF1BA5E1,
      logoFile: 'ktb',
    ),
    ThaiBank(
      code: 'BAY',
      nameTh: 'ธนาคารกรุงศรีอยุธยา',
      brandColorArgb: 0xFFFEC43B,
      logoFile: 'bay',
    ),
    ThaiBank(
      code: 'TTB',
      nameTh: 'ธนาคารทหารไทยธนชาต',
      brandColorArgb: 0xFF0050F0,
      logoFile: 'ttb',
    ),
    ThaiBank(
      code: 'GSB',
      nameTh: 'ธนาคารออมสิน',
      brandColorArgb: 0xFFE5050F,
      logoFile: 'gsb',
    ),
    ThaiBank(
      code: 'BAAC',
      nameTh: 'ธนาคาร ธ.ก.ส.',
      brandColorArgb: 0xFF4B9B1D,
      logoFile: 'baac',
    ),
    ThaiBank(
      code: 'CIMB',
      nameTh: 'ธนาคารซีไอเอ็มบี ไทย',
      brandColorArgb: 0xFF7E2F36,
      logoFile: 'cimb',
    ),
    ThaiBank(
      code: 'UOB',
      nameTh: 'ธนาคารยูโอบี',
      brandColorArgb: 0xFF0B3891,
      logoFile: 'uob',
    ),
    ThaiBank(
      code: 'LHBANK',
      nameTh: 'ธนาคารแลนด์ แอนด์ เฮ้าส์',
      brandColorArgb: 0xFF6D6E71,
      logoFile: 'lhb',
    ),
    ThaiBank(
      code: 'KKP',
      nameTh: 'ธนาคารเกียรตินาคินภัทร',
      brandColorArgb: 0xFF199CC5,
      logoFile: 'kk',
    ),
    ThaiBank(
      code: 'TISCO',
      nameTh: 'ธนาคารทิสโก้',
      brandColorArgb: 0xFF1279BB,
      logoFile: 'tisco',
    ),
    ThaiBank(
      code: 'GHB',
      nameTh: 'ธนาคารอาคารสงเคราะห์',
      brandColorArgb: 0xFFF57F25,
      logoFile: 'ghb',
    ),
    ThaiBank(
      code: 'ISBT',
      nameTh: 'ธนาคารอิสลามแห่งประเทศไทย',
      brandColorArgb: 0xFF0D6B4C,
      logoFile: 'ibank',
    ),
  ];

  static ThaiBank? findByName(String? name) {
    final q = name?.trim() ?? '';
    if (q.isEmpty) return null;
    for (final bank in all) {
      if (bank.nameTh == q || bank.code == q) return bank;
    }
    return null;
  }
}
