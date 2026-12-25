import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/features/health/domain/usecases/delete_health_day_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/delete_health_section_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/edit_health_section_use_case.dart';

class MockEditHealthSection extends Mock implements EditHealthSectionUseCase {}

class MockDeleteHealthSection extends Mock
    implements DeleteHealthSectionUseCase {}

class MockDeleteHealthDay extends Mock implements DeleteHealthDayUseCase {}
