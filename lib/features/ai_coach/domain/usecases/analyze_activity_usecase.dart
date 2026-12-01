import 'package:runmares/features/ai_coach/domain/ai_coach_service.dart';
import 'package:runmares/features/history/domain/activity_details.dart';

class AnalyzeActivityUseCase {
  const AnalyzeActivityUseCase(this._coachService);

  final AiCoachService _coachService;

  Future<CoachAnalysis> call(ActivityDetails details) {
    return _coachService.analyzeActivity(details);
  }
}
