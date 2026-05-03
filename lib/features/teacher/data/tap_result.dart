import 'package:ecoquest/features/shared/models/student_model.dart';

sealed class TapResult {}

class TapSuccess extends TapResult {
  TapSuccess({
    required this.student,
    required this.xpEarned,
    required this.newStreak,
    required this.milestoneBonus,
  });

  final StudentModel student;
  final int xpEarned;
  final int newStreak;
  final int milestoneBonus;
}

class TapDuplicate extends TapResult {
  TapDuplicate({required this.student});
  final StudentModel student;
}

class TapCardNotFound extends TapResult {}

class TapCardDisabled extends TapResult {}
