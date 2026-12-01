import 'package:runmares/features/ai_coach/domain/coach_analysis.dart';
import 'package:runmares/features/ai_coach/domain/coach_facts.dart';
import 'package:runmares/features/ai_coach/domain/coach_generator.dart';
import 'package:runmares/features/ai_coach/external/datasources/gemini_ai_coach_datasource.dart';

class FirebaseAiCoachGenerator implements CoachGenerator {
  FirebaseAiCoachGenerator([GeminiAiCoachDatasource? datasource])
      : _datasource = datasource ?? GeminiAiCoachDatasource();

  final GeminiAiCoachDatasource _datasource;

  @override
  Future<CoachAnalysis> generate(CoachFacts facts) =>
      _datasource.generate(facts);
}
