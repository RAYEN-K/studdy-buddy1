import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/study_tools/data/parsers/study_ai_parser.dart';
import 'package:studybuddy_ai/features/study_tools/data/repositories/study_ai_repository_impl.dart';

void main() {
  group('StudyAiRepositoryImpl.mapGenerationError', () {
    test('maps QuotaExceeded and ServerException to busy AiFailure', () {
      final quotaFailure = StudyAiRepositoryImpl.mapGenerationError(
        QuotaExceeded('Quota exceeded'),
      );
      final serverFailure = StudyAiRepositoryImpl.mapGenerationError(
        ServerException('Service unavailable'),
      );

      expect(quotaFailure, isA<AiFailure>());
      expect(quotaFailure.message, 'AI is busy right now. Try again later.');
      expect(serverFailure.message, 'AI is busy right now. Try again later.');
    });

    test('maps 429, 503, and resource_exhausted errors to busy AiFailure', () {
      for (final err in [
        Exception('HTTP 429 Too Many Requests'),
        Exception('503 Service Unavailable'),
        Exception('RESOURCE_EXHAUSTED'),
        Exception('Model is overloaded'),
      ]) {
        final failure = StudyAiRepositoryImpl.mapGenerationError(err);
        expect(failure.message, 'AI is busy right now. Try again later.');
      }
    });

    test('maps non-busy errors to generic invalidResponseMessage', () {
      final failure = StudyAiRepositoryImpl.mapGenerationError(
        Exception('Unexpected socket error'),
      );

      expect(failure, isA<AiFailure>());
      expect(failure.message, StudyAiParser.invalidResponseMessage);
    });
  });
}
