import '../../models/assessment_model.dart';
import '../../models/question_model.dart';

/// Original Indian Scale for Assessment of Autism (ISAA) — 40 items across 6 domains.
/// All original item wordings and 5 response options (Scores 1–5) are preserved verbatim.
class IsaaData {
  IsaaData._();

  static const String instrumentId = 'isaa_original_40';
  static const String instrumentVersion = 'ISAA Score Card (40 Items)';

  static const List<ResponseOption> standardOptions = [
    ResponseOption(
      id: 'rarely',
      label: 'Rarely',
      description: 'Up to 20%',
      score: 1,
    ),
    ResponseOption(
      id: 'sometimes',
      label: 'Sometimes',
      description: '21–40%',
      score: 2,
    ),
    ResponseOption(
      id: 'frequently',
      label: 'Frequently',
      description: '41–60%',
      score: 3,
    ),
    ResponseOption(
      id: 'mostly',
      label: 'Mostly',
      description: '61–80%',
      score: 4,
    ),
    ResponseOption(
      id: 'always',
      label: 'Always',
      description: '81–100%',
      score: 5,
    ),
  ];

  static AssessmentQuestion _item(
    int order,
    String domainId,
    String wording, [
    String? explanation,
  ]) {
    return AssessmentQuestion(
      id: 'isaa_$order',
      instrumentId: instrumentId,
      instrumentVersion: instrumentVersion,
      domainId: domainId,
      displayOrder: order,
      originalWording: wording,
      shortExplanation: explanation,
      type: QuestionType.singleSelection,
      options: standardOptions,
      isRequired: true,
      contributesToOfficialScore: true,
    );
  }

  static final List<AssessmentDomain> domains = [
    AssessmentDomain(
      id: 'domain_1',
      title: 'DOMAIN 1: SOCIAL RELATIONSHIP AND RECIPROCITY',
      shortTitle: 'Social Relationship & Reciprocity',
      description:
          'Observations about eye contact, social smiling, peer interaction, and responding to social cues.',
      displayOrder: 1,
      questions: [
        _item(1, 'domain_1', 'Has poor eye contact',
            'Select how often you observe reduced or fleeting eye contact during everyday interactions.'),
        _item(2, 'domain_1', 'Lacks social smile',
            'Consider how often they do not smile back in response to your smile or greeting.'),
        _item(3, 'domain_1', 'Remains aloof'),
        _item(4, 'domain_1', 'Does not reach out to others'),
        _item(5, 'domain_1', 'Unable to relate to people'),
        _item(6, 'domain_1', 'Unable to respond to social/environmental cues'),
        _item(7, 'domain_1', 'Engages in solitary and repetitive play activities'),
        _item(8, 'domain_1', 'Unable to take turns in social interaction'),
        _item(9, 'domain_1', 'Does not maintain peer relationships'),
      ],
    ),
    AssessmentDomain(
      id: 'domain_2',
      title: 'DOMAIN 2: EMOTIONAL RESPONSIVENESS',
      shortTitle: 'Emotional Responsiveness',
      description:
          'Observations about emotional reactions, expression intensity, and awareness of danger.',
      displayOrder: 2,
      questions: [
        _item(10, 'domain_2', 'Shows inappropriate emotional response'),
        _item(11, 'domain_2', 'Shows exaggerated emotions'),
        _item(12, 'domain_2', 'Engages in self-stimulating emotions'),
        _item(13, 'domain_2', 'Lacks fear of danger'),
        _item(14, 'domain_2', 'Excited or agitated for no apparent reason'),
      ],
    ),
    AssessmentDomain(
      id: 'domain_3',
      title: 'DOMAIN 3: SPEECH-LANGUAGE AND COMMUNICATION',
      shortTitle: 'Speech-Language & Communication',
      description:
          'Observations about spoken language, gestures, echolalia, and everyday conversation.',
      displayOrder: 3,
      questions: [
        _item(15, 'domain_3', 'Acquired speech and lost it'),
        _item(16, 'domain_3',
            'Has difficulty in using non-verbal language or gestures to communicate'),
        _item(17, 'domain_3',
            'Engages in stereotyped and repetitive use of language'),
        _item(18, 'domain_3', 'Engages in echolalic speech',
            'Repeating words or phrases heard from others or media.'),
        _item(19, 'domain_3', 'Produces infantile squeals/ unusual noises'),
        _item(20, 'domain_3',
            'Unable to initiate or sustain conversation with others'),
        _item(21, 'domain_3', 'Uses jargon or meaningless words'),
        _item(22, 'domain_3', 'Uses pronoun reversals',
            'For example, saying "you" instead of "I" or "me".'),
        _item(23, 'domain_3',
            'Unable to grasp pragmatics of communication (real meaning)'),
      ],
    ),
    AssessmentDomain(
      id: 'domain_4',
      title: 'DOMAIN 4: BEHAVIOUR PATTERNS',
      shortTitle: 'Behaviour Patterns',
      description:
          'Observations about motor mannerisms, routines, restlessness, and emotional regulation.',
      displayOrder: 4,
      questions: [
        _item(24, 'domain_4',
            'Engages in stereotyped and repetitive motor mannerisms'),
        _item(25, 'domain_4', 'Shows attachment to inanimate objects'),
        _item(26, 'domain_4', 'Shows hyperactivity/ restlessness'),
        _item(27, 'domain_4', 'Exhibits aggressive behavior'),
        _item(28, 'domain_4', 'Throws temper tantrums'),
        _item(29, 'domain_4', 'Engages in self-injurious behavior'),
        _item(30, 'domain_4', 'Insists on sameness'),
      ],
    ),
    AssessmentDomain(
      id: 'domain_5',
      title: 'DOMAIN 5: SENSORY ASPECTS',
      shortTitle: 'Sensory Aspects',
      description:
          'Observations about sensory sensitivity, visual tracking, pain response, and sensory exploration.',
      displayOrder: 5,
      questions: [
        _item(31, 'domain_5', 'Unusually sensitive to sensory stimuli'),
        _item(32, 'domain_5', 'Stares into space for long periods of time'),
        _item(33, 'domain_5', 'Has difficulty in tracking objects'),
        _item(34, 'domain_5', 'Has unusual vision'),
        _item(35, 'domain_5', 'Insensitive to pain'),
        _item(36, 'domain_5',
            'Responds to objects/people unusually by smelling, touching or tasting'),
      ],
    ),
    AssessmentDomain(
      id: 'domain_6',
      title: 'DOMAIN 6: COGNITIVE COMPONENT',
      shortTitle: 'Cognitive Component',
      description:
          'Observations about attention, response timing, memory, and special abilities.',
      displayOrder: 6,
      questions: [
        _item(37, 'domain_6', 'Inconsistent attention and concentration'),
        _item(38, 'domain_6', 'Shows delay in responding'),
        _item(39, 'domain_6', 'Has unusual memory of some kind'),
        _item(40, 'domain_6', "Has 'savant' ability"),
      ],
    ),
  ];

  static AssessmentInstrument buildInstrument({
    bool isApplicabilityVerified = false,
  }) {
    return AssessmentInstrument(
      id: instrumentId,
      version: instrumentVersion,
      title: 'ISAA Developmental Assessment',
      applicableAgeInfo:
          'Age & clinical applicability subject to professional verification',
      estimatedTime: '15–20 minutes (40 ISAA items + Additional Information)',
      instructions: const [
        'Part 1 contains the 40 original ISAA items across six developmental domains.',
        'For each item, choose the response (Rarely to Always) that best reflects everyday behaviour.',
        'Part 2 gathers Additional Developmental Information for clinical context; it is not part of the ISAA score.',
        'Your responses are saved automatically so you can pause and resume at any time.',
      ],
      privacyNote:
          'This screening summary is not a standalone medical diagnosis. Final interpretation requires a qualified healthcare professional.',
      isApplicabilityVerifiedByProfessional: isApplicabilityVerified,
      applicabilityNotice:
          'Review Required: Age and clinical applicability of the ISAA for this profile have not yet been verified by an authorized professional. You may record observations for professional review, but the printed score-card classification is informational only.',
      domains: domains,
    );
  }

  /// Printed classification bands from the supplied ISAA score card.
  static String printedClassificationBand(int totalScore) {
    if (totalScore < 70) return 'No autism';
    if (totalScore <= 106) return 'Mild autism';
    if (totalScore <= 153) return 'Moderate autism';
    return 'Severe autism';
  }
}
