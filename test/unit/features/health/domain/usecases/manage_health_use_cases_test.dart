import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/features/health/domain/entities/health_day.dart';
import 'package:ultima_companion/features/health/domain/enums/health_section.dart';
import 'package:ultima_companion/features/health/domain/repositories/health_repository.dart';
import 'package:ultima_companion/features/health/domain/usecases/delete_health_day_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/delete_health_section_use_case.dart';
import 'package:ultima_companion/features/health/domain/usecases/edit_health_section_use_case.dart';

class _MockRepository extends Mock implements IHealthRepository {}

void main() {
  final date = DateTime(2026, 12, 20);
  final day = HealthDay(date: date, steps: 5);
  final days = [day];
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  test('edit forwards the day and section', () async {
    when(
      () => repository.editSection(day: day, section: HealthSection.steps),
    ).thenAnswer((_) async => Right(days));

    final result = await EditHealthSectionUseCase(repository: repository)(
      day: day,
      section: HealthSection.steps,
    );

    expect(result, Right<Failure, List<HealthDay>>(days));
  });

  test('delete section forwards the date and section', () async {
    when(
      () => repository.deleteSection(date: date, section: HealthSection.sleep),
    ).thenAnswer((_) async => const Left(Failure.unknown()));

    final result = await DeleteHealthSectionUseCase(repository: repository)(
      date: date,
      section: HealthSection.sleep,
    );

    expect(result, const Left<Failure, List<HealthDay>>(Failure.unknown()));
  });

  test('delete day forwards the date', () async {
    when(
      () => repository.deleteDay(date: date),
    ).thenAnswer((_) async => const Right([]));

    final result = await DeleteHealthDayUseCase(repository: repository)(
      date: date,
    );

    expect(result.getOrElse((_) => days), isEmpty);
  });
}
