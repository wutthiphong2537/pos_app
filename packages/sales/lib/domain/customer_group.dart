const customerGroups = ['farmer', 'villager', 'student', 'general'];

String parseCustomerGroup(String? value) {
  final normalized = value?.trim() ?? '';
  return customerGroups.contains(normalized) ? normalized : 'general';
}

String customerGroupLabel(String group) {
  return switch (parseCustomerGroup(group)) {
    'farmer' => 'เกษตรกร',
    'villager' => 'ชาวบ้าน',
    'student' => 'นักเรียน',
    _ => 'ทั่วไป',
  };
}
