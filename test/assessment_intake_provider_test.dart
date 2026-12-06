import 'package:flutter_test/flutter_test.dart';
import 'package:autism_detection/providers/assessment_intake_provider.dart';

void main() {
  group('AssessmentIntakeProvider', () {
    test('keeps answers and progress separate for each child', () {
      final provider = AssessmentIntakeProvider();

      provider.setQuestionnaireAnswer('child-a', 'prompt-1', 'Yes');
      provider.setQuestionnaireStep('child-a', 2, 4);

      expect(
        provider.questionnaireAnswer('child-a', 'prompt-1'),
        'Yes',
      );
      expect(provider.questionnaireStep('child-a'), 2);
      expect(
        provider.questionnaireStatus('child-a', 4),
        IntakeStatus.inProgress,
      );
      expect(
        provider.questionnaireStatus('child-b', 4),
        IntakeStatus.notStarted,
      );
      expect(provider.questionnaireStep('child-b'), 0);
    });

    test('marks questionnaire complete only after all prompts are answered', () {
      final provider = AssessmentIntakeProvider();

      provider.setQuestionnaireAnswer('child-a', 'prompt-1', 'Yes');
      provider.markQuestionnaireReviewed('child-a');
      expect(
        provider.questionnaireStatus('child-a', 2),
        IntakeStatus.inProgress,
      );

      provider.setQuestionnaireAnswer('child-a', 'prompt-2', 'Not sure');
      provider.markQuestionnaireReviewed('child-a');
      expect(
        provider.questionnaireStatus('child-a', 2),
        IntakeStatus.completed,
      );
    });

    test('stores, replaces and removes local media by child and type', () {
      final provider = AssessmentIntakeProvider();
      const firstImage = IntakeMediaItem(
        path: 'image-1.jpg',
        name: 'image-1.jpg',
        sizeInBytes: 1200,
      );
      const replacement = IntakeMediaItem(
        path: 'image-2.jpg',
        name: 'image-2.jpg',
        sizeInBytes: 2400,
      );

      provider.addMedia('child-a', IntakeMediaKind.image, [firstImage]);
      expect(
        provider.mediaStatus('child-a', IntakeMediaKind.image),
        IntakeStatus.inProgress,
      );
      provider.markMediaReviewed('child-a', IntakeMediaKind.image);
      expect(
        provider.mediaStatus('child-a', IntakeMediaKind.image),
        IntakeStatus.completed,
      );
      provider.addMedia('child-a', IntakeMediaKind.image, const []);
      expect(
        provider.mediaStatus('child-a', IntakeMediaKind.image),
        IntakeStatus.completed,
      );

      provider.replaceMedia(
        'child-a',
        IntakeMediaKind.image,
        0,
        replacement,
      );
      expect(
        provider.mediaFor('child-a', IntakeMediaKind.image).single.name,
        'image-2.jpg',
      );
      expect(
        provider.mediaStatus('child-a', IntakeMediaKind.image),
        IntakeStatus.inProgress,
      );
      expect(
        provider.mediaFor('child-b', IntakeMediaKind.image),
        isEmpty,
      );

      provider.removeMedia('child-a', IntakeMediaKind.image, 0);
      expect(provider.mediaFor('child-a', IntakeMediaKind.image), isEmpty);
      expect(
        provider.mediaStatus('child-a', IntakeMediaKind.image),
        IntakeStatus.notStarted,
      );
    });

    test('developmental history remains incomplete until saved', () {
      final provider = AssessmentIntakeProvider();

      provider.setHistoryAnswer('child-a', 'communication', 'Uses gestures');
      expect(
        provider.historyStatus('child-a'),
        IntakeStatus.inProgress,
      );
      provider.markHistoryReviewed('child-a');
      expect(
        provider.historyStatus('child-a'),
        IntakeStatus.completed,
      );
      expect(
        provider.historyAnswer('child-a', 'communication'),
        'Uses gestures',
      );
    });
  });
}
