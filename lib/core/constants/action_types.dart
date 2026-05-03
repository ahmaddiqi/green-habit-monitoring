enum ActionType {
  bawaTumbler(
    id: 'bawa_tumbler',
    label: 'Bawa Tumbler',
    xp: 10,
    hasStreak: true,
    icon: 'water_bottle',
  ),
  sampahOrganik(
    id: 'sampah_organik',
    label: 'Sampah Organik',
    xp: 5,
    hasStreak: false,
    icon: 'compost',
  ),
  matikanListrik(
    id: 'matikan_listrik',
    label: 'Matikan Listrik',
    xp: 8,
    hasStreak: false,
    icon: 'electric_bolt',
  );

  const ActionType({
    required this.id,
    required this.label,
    required this.xp,
    required this.hasStreak,
    required this.icon,
  });

  final String id;
  final String label;
  final int xp;
  final bool hasStreak;
  final String icon;

  static ActionType fromId(String id) {
    return ActionType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => throw ArgumentError('Unknown ActionType id: $id'),
    );
  }
}

const Map<int, int> streakMilestoneBonuses = {
  7: 50,
  30: 200,
};
