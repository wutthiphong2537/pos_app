class BuiltInPrinterStatus {
  const BuiltInPrinterStatus({
    required this.ready,
    required this.present,
    required this.message,
  });

  const BuiltInPrinterStatus.absent()
    : ready = false,
      present = false,
      message = 'ไม่พบเครื่องพิมพ์ในตัว';

  factory BuiltInPrinterStatus.fromCode(int code) {
    return BuiltInPrinterStatus(
      ready: code == 0,
      present: code != -1 && code != 1 && code != 2,
      message: switch (code) {
        0 => 'เครื่องพิมพ์ในตัวพร้อมใช้งาน',
        1 => 'ไม่พบเครื่องพิมพ์ในตัว',
        2 => 'ไลบรารีเครื่องพิมพ์ไม่ตรงกับเครื่อง',
        3 => 'ฝาเครื่องพิมพ์เปิดอยู่',
        4 => 'มีดตัดกระดาษผิดปกติ',
        5 => 'หัวพิมพ์ร้อนเกินไป',
        6 => 'ตรวจกระดาษ black mark ไม่ได้',
        7 => 'กระดาษหมด',
        -1 => 'ไม่พบเครื่องพิมพ์ในตัว',
        _ => 'เครื่องพิมพ์ในตัวไม่พร้อม (รหัส $code)',
      },
    );
  }

  final bool ready;
  final bool present;
  final String message;
}
