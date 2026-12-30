const laundryGoalDefault = 10;

int normalizeLaundryGoal(int? goal) {
  if (goal == null || goal < 2 || goal > 50) return laundryGoalDefault;
  return goal;
}

int normalizeLaundryRewardQuantity(int? quantity) {
  if (quantity == null || quantity < 1 || quantity > 20) return 1;
  return quantity;
}

class LaundryCardView {
  const LaundryCardView({
    required this.productId,
    required this.name,
    required this.balance,
    required this.goal,
    required this.rewardProductId,
    required this.rewardProductName,
    required this.rewardQuantity,
    required this.stamps,
    required this.rewards,
    required this.debt,
    this.pendingStamps = 0,
    this.color = 'purple',
  });

  final String productId;
  final String name;
  final int balance;
  final int goal;
  final String rewardProductId;
  final String rewardProductName;
  final int rewardQuantity;
  final int stamps;
  final int rewards;
  final int debt;
  final int pendingStamps;
  final String color;

  String get rewardLabel {
    final qty = rewardQuantity > 1 ? ' $rewardQuantity' : '';
    return '$rewardProductName$qty';
  }
}

LaundryCardView laundryCardView({
  required String productId,
  required String name,
  required int balance,
  int? goal,
  String? rewardProductId,
  String? rewardProductName,
  int? rewardQuantity,
  int pendingStamps = 0,
  String? color,
}) {
  final safeGoal = normalizeLaundryGoal(goal);
  final safeRewardId =
      (rewardProductId == null || rewardProductId.isEmpty)
      ? productId
      : rewardProductId;
  final safeRewardName =
      (rewardProductName == null || rewardProductName.isEmpty)
      ? name
      : rewardProductName;
  final safeRewardQuantity = normalizeLaundryRewardQuantity(rewardQuantity);
  if (balance < 0) {
    return LaundryCardView(
      productId: productId,
      name: name,
      balance: balance,
      goal: safeGoal,
      rewardProductId: safeRewardId,
      rewardProductName: safeRewardName,
      rewardQuantity: safeRewardQuantity,
      stamps: 0,
      rewards: 0,
      debt: -balance,
      pendingStamps: pendingStamps,
      color: color ?? 'purple',
    );
  }
  return LaundryCardView(
    productId: productId,
    name: name,
    balance: balance,
    goal: safeGoal,
    rewardProductId: safeRewardId,
    rewardProductName: safeRewardName,
    rewardQuantity: safeRewardQuantity,
    stamps: balance % safeGoal,
    rewards: balance ~/ safeGoal,
    debt: 0,
    pendingStamps: pendingStamps,
    color: color ?? 'purple',
  );
}
