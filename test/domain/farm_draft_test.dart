import 'package:agroledger/core/errors/app_exception.dart';
import 'package:agroledger/domain/entities/farm.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FarmDraft.validated', () {
    test('trims the name and turns blank optional fields into null', () {
      final draft = const FarmDraft(
        name: '  Green Valley  ',
        location: '   ',
        description: '',
      ).validated();

      expect(draft.name, 'Green Valley');
      expect(draft.location, isNull);
      expect(draft.description, isNull);
    });

    test('keeps trimmed optional values', () {
      final draft = const FarmDraft(
        name: 'Farm',
        location: ' Chitwan ',
        description: ' Rice and vegetables ',
      ).validated();

      expect(draft.location, 'Chitwan');
      expect(draft.description, 'Rice and vegetables');
    });

    test('rejects an empty name', () {
      expect(
        () => const FarmDraft(name: '   ').validated(),
        throwsA(
          isA<ValidationException>()
              .having((e) => e.fieldErrors.keys, 'fields', contains('name')),
        ),
      );
    });

    test('rejects values that are too long', () {
      final draft = FarmDraft(
        name: 'a' * (FarmDraft.maxNameLength + 1),
        location: 'b' * (FarmDraft.maxLocationLength + 1),
        description: 'c' * (FarmDraft.maxDescriptionLength + 1),
      );

      expect(
        draft.validated,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.fieldErrors.keys.toSet(),
            'fields',
            {'name', 'location', 'description'},
          ),
        ),
      );
    });

    test('accepts values exactly at the limits', () {
      final draft = FarmDraft(
        name: 'a' * FarmDraft.maxNameLength,
        location: 'b' * FarmDraft.maxLocationLength,
        description: 'c' * FarmDraft.maxDescriptionLength,
      );

      expect(draft.validated, returnsNormally);
    });
  });
}
