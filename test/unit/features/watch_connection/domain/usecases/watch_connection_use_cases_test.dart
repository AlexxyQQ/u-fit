import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/error/failure.dart';
import 'package:ultima_companion/core/services/watch_link/domain/entities/discovered_watch.dart';
import 'package:ultima_companion/features/watch_connection/domain/repositories/watch_connection_repository.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/connect_watch_use_case.dart';
import 'package:ultima_companion/features/watch_connection/domain/usecases/scan_for_watches_use_case.dart';

class _MockRepository extends Mock implements IWatchConnectionRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  test('scan lists named devices before unnamed ones', () async {
    const unnamed = DiscoveredWatch(id: '1', name: '', rssi: -40);
    const named = DiscoveredWatch(id: '2', name: 'Watch', rssi: -80);
    when(
      () => repository.startScan(timeout: ScanForWatchesUseCase.timeout),
    ).thenAnswer((_) async => Right(Stream.value([unnamed, named])));

    final result = await ScanForWatchesUseCase(repository: repository)();

    final stream = result.getOrElse((_) => const Stream.empty());
    expect(await stream.first, [named, unnamed]);
  });

  test('scan forwards the failure', () async {
    when(
      () => repository.startScan(timeout: ScanForWatchesUseCase.timeout),
    ).thenAnswer((_) async => const Left(Failure.unknown()));

    final result = await ScanForWatchesUseCase(repository: repository)();

    expect(result.getLeft().toNullable(), const Failure.unknown());
  });

  test('connect forwards the id and name', () async {
    when(
      () => repository.connect(id: 'id', name: 'Watch'),
    ).thenAnswer((_) async => const Right(null));

    await ConnectWatchUseCase(repository: repository)(id: 'id', name: 'Watch');

    verify(() => repository.connect(id: 'id', name: 'Watch')).called(1);
  });
}
