class MemberStampCardEntity {
  const MemberStampCardEntity({
    required this.productId,
    required this.name,
    required this.balance,
    required this.goal,
    required this.stamps,
    required this.rewards,
    required this.rewardLabel,
    this.color = 'purple',
  });

  final String productId;
  final String name;
  final int balance;
  final int goal;
  final int stamps;
  final int rewards;
  final String rewardLabel;

  /// Palette key chosen on the web, e.g. `purple`.
  final String color;

  /// Stamps of the current round; unused rewards are shown separately.
  int get filledStamps => balance < 0 ? 0 : stamps;

  bool get hasRewards => balance >= 0 && rewards > 0;
}
