import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/update_display_name.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late UpdateDisplayName useCase;

  const updatedUser = AppUser(
    id: 'uid-1',
    email: 'student@example.com',
    displayName: 'Bob',
  );

  setUp(() {
    repository = MockAuthRepository();
    useCase = UpdateDisplayName(repository);
  });

  test('trims displayName and returns updated AppUser on success', () async {
    when(() => repository.updateDisplayName(displayName: 'Bob'))
        .thenAnswer((_) async => updatedUser);

    final result = await useCase(displayName: '  Bob  ');

    expect(result, updatedUser);
    verify(() => repository.updateDisplayName(displayName: 'Bob')).called(1);
  });

  test('throws ValidationFailure when name is invalid', () async {
    await expectLater(
      () => useCase(displayName: 'B'),
      throwsA(isA<ValidationFailure>()),
    );

    verifyZeroInteractions(repository);
  });

  test('propagates Failure when repository throws', () async {
    when(() => repository.updateDisplayName(displayName: 'Bob'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(displayName: 'Bob'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
