import '../../models/question_model.dart';

/// Project-created supplementary developmental questions ("Additional Developmental Information").
/// Kept strictly separate from the 40 original ISAA items and excluded from ISAA scoring.
class SupplementaryData {
  SupplementaryData._();

  static const String sectionHeader = 'Additional Developmental Information';
  static const String sectionPurpose =
      'Contextual information from parents/caregivers to help a qualified professional understand developmental history and everyday functioning. Not part of the ISAA score.';

  static List<ResponseOption> _opts(String qId, List<String> labels) {
    return List.generate(
      labels.length,
      (i) => ResponseOption(id: '${qId}_opt_${i + 1}', label: labels[i]),
    );
  }

  static final List<SupplementaryQuestion> questions = [
    // A. DEVELOPMENTAL HISTORY
    SupplementaryQuestion(
      id: 'supp_1',
      displayOrder: 1,
      sectionTitle: 'A. Developmental History',
      prompt: 'At what age did your child start using their first meaningful words?',
      type: QuestionType.singleSelection,
      options: _opts('supp_1', [
        'Before 12 months',
        '12–18 months',
        '18–24 months',
        'After 24 months',
        'Has not started using meaningful words',
        'Not sure',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_2',
      displayOrder: 2,
      sectionTitle: 'A. Developmental History',
      prompt:
          'At what age did your child start combining words into short sentences?',
      type: QuestionType.singleSelection,
      options: _opts('supp_2', [
        'Before 2 years',
        '2–3 years',
        '3–4 years',
        'After 4 years',
        'Has not started combining words',
        'Not sure',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_3',
      displayOrder: 3,
      sectionTitle: 'A. Developmental History',
      prompt:
          'Have you noticed that your child lost any previously acquired skills?',
      type: QuestionType.singleSelection,
      options: _opts('supp_3', [
        'Yes, loss of speech or language skills',
        'Yes, loss of social or communication skills',
        'Yes, loss of motor or daily-living skills',
        'Yes, loss of multiple previously acquired skills',
        'No',
        'Not sure',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_4',
      displayOrder: 4,
      sectionTitle: 'A. Developmental History',
      prompt:
          'Are there any developmental milestones that your child achieved later than expected?',
      type: QuestionType.singleSelection,
      options: _opts('supp_4', [
        'Speech and language',
        'Walking or motor development',
        'Social interaction',
        'Self-care and daily activities',
        'Multiple areas',
        'No noticeable delays',
        'Not sure',
      ]),
    ),

    // B. COMMUNICATION
    SupplementaryQuestion(
      id: 'supp_5',
      displayOrder: 5,
      sectionTitle: 'B. Communication',
      prompt: 'How does your child usually communicate their needs?',
      type: QuestionType.singleSelection,
      options: _opts('supp_5', [
        'Speaks using complete sentences',
        'Uses short phrases or individual words',
        'Uses gestures or pointing',
        'Uses pictures or communication devices',
        'Uses sounds or body movements',
        'Does not consistently communicate their needs',
        'Other',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_6',
      displayOrder: 6,
      sectionTitle: 'B. Communication',
      prompt: 'Does your child point at something to show you something interesting?',
      type: QuestionType.singleSelection,
      options: _opts('supp_6', [
        'Usually',
        'Sometimes',
        'Rarely',
        'Never',
        'Not sure',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_7',
      displayOrder: 7,
      sectionTitle: 'B. Communication',
      prompt: 'Does your child understand simple everyday instructions?',
      type: QuestionType.singleSelection,
      options: _opts('supp_7', [
        'Understands without assistance',
        'Understands after repetition',
        'Needs gestures or visual demonstrations',
        'Needs physical guidance',
        'Does not consistently understand',
        'Not sure',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_8',
      displayOrder: 8,
      sectionTitle: 'B. Communication',
      prompt: 'How does your child respond during conversations or interactions?',
      type: QuestionType.singleSelection,
      options: _opts('supp_8', [
        'Responds and participates comfortably',
        'Responds but rarely initiates',
        'Usually gives short responses',
        'Communicates mainly through gestures or actions',
        'Rarely responds',
        'Communication method varies by situation',
      ]),
    ),

    // C. SOCIAL INTERACTION AND PLAY
    SupplementaryQuestion(
      id: 'supp_9',
      displayOrder: 9,
      sectionTitle: 'C. Social Interaction and Play',
      prompt: 'Does your child show interest in interacting with other children?',
      type: QuestionType.singleSelection,
      options: _opts('supp_9', [
        'Frequently initiates interaction',
        'Joins when invited',
        'Observes other children but rarely joins',
        'Prefers playing alone',
        'Avoids interaction',
        'Not sure',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_10',
      displayOrder: 10,
      sectionTitle: 'C. Social Interaction and Play',
      prompt: 'Does your child share enjoyment or excitement with you?',
      type: QuestionType.singleSelection,
      options: _opts('supp_10', [
        'Frequently',
        'Sometimes',
        'Rarely',
        'Never',
        'Not sure',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_11',
      displayOrder: 11,
      sectionTitle: 'C. Social Interaction and Play',
      prompt: 'What type of play does your child usually prefer?',
      type: QuestionType.singleSelection,
      options: _opts('supp_11', [
        'Pretend or imaginative play',
        'Playing with other children',
        'Playing independently with toys',
        'Repeating the same activity or movement',
        'Games involving movement or physical activity',
        'Digital games or videos',
        'A combination of these',
        'Other',
      ]),
    ),

    // D. ROUTINES AND BEHAVIOUR
    SupplementaryQuestion(
      id: 'supp_12',
      displayOrder: 12,
      sectionTitle: 'D. Routines and Behaviour',
      prompt: 'How does your child respond when an expected routine changes?',
      type: QuestionType.singleSelection,
      options: _opts('supp_12', [
        'Adapts easily',
        'Needs some time to adjust',
        'Becomes upset temporarily',
        'Becomes significantly distressed',
        'Usually refuses the change',
        'Depends on the situation',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_13',
      displayOrder: 13,
      sectionTitle: 'D. Routines and Behaviour',
      prompt: 'Does your child repeatedly perform certain movements or actions?',
      type: QuestionType.singleSelection,
      options: _opts('supp_13', [
        'Hand flapping',
        'Rocking or body movements',
        'Spinning or arranging objects',
        'Repeating particular actions or sequences',
        'Repeating words, sounds or phrases',
        'No noticeable repetitive behaviour',
        'Other',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_14',
      displayOrder: 14,
      sectionTitle: 'D. Routines and Behaviour',
      prompt:
          'What usually happens when your child becomes upset or overwhelmed?',
      type: QuestionType.singleSelection,
      options: _opts('supp_14', [
        'Communicates feelings verbally',
        'Cries',
        'Shouts or screams',
        'Withdraws or becomes quiet',
        'Shows physical agitation',
        'Displays aggressive or self-injurious behaviour',
        'Response varies',
        'Not sure',
      ]),
    ),

    // E. SENSORY EXPERIENCES
    SupplementaryQuestion(
      id: 'supp_15',
      displayOrder: 15,
      sectionTitle: 'E. Sensory Experiences',
      prompt: 'Does your child show unusual reactions to everyday sounds?',
      type: QuestionType.singleSelection,
      options: _opts('supp_15', [
        'Frequently covers ears or avoids sounds',
        'Becomes distressed by loud sounds',
        'Seeks or enjoys certain sounds',
        'Shows little reaction to sounds',
        'No noticeable difference',
        'Not sure',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_16',
      displayOrder: 16,
      sectionTitle: 'E. Sensory Experiences',
      prompt:
          'Does your child show unusual reactions to lights, visual patterns or movement?',
      type: QuestionType.singleSelection,
      options: _opts('supp_16', [
        'Avoids bright lights',
        'Closely watches moving objects or patterns',
        'Becomes fascinated by particular visual effects',
        'Shows little reaction to visual stimuli',
        'No noticeable difference',
        'Not sure',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_17',
      displayOrder: 17,
      sectionTitle: 'E. Sensory Experiences',
      prompt:
          'Does your child have strong preferences or aversions related to food textures, smells or tastes?',
      type: QuestionType.singleSelection,
      options: _opts('supp_17', [
        'Avoids many food textures',
        'Avoids particular smells or tastes',
        'Eats only a limited range of foods',
        'Seeks particular tastes or textures',
        'No noticeable difficulty',
        'Not sure',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_18',
      displayOrder: 18,
      sectionTitle: 'E. Sensory Experiences',
      prompt:
          'Does your child react unusually to clothing, touch or physical contact?',
      type: QuestionType.singleSelection,
      options: _opts('supp_18', [
        'Dislikes certain clothing textures',
        'Avoids being touched',
        'Seeks frequent physical contact',
        'Is unusually sensitive to grooming or bathing',
        'Shows little reaction to touch',
        'No noticeable difference',
        'Not sure',
      ]),
    ),

    // F. DAILY LIVING AND STRENGTHS
    SupplementaryQuestion(
      id: 'supp_19',
      displayOrder: 19,
      sectionTitle: 'F. Daily Living and Strengths',
      prompt: 'How independently does your child manage everyday activities?',
      type: QuestionType.singleSelection,
      options: _opts('supp_19', [
        'Mostly independent',
        'Needs occasional reminders',
        'Needs regular assistance',
        'Needs substantial assistance',
        'Depends on the activity',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_20',
      displayOrder: 20,
      sectionTitle: 'F. Daily Living and Strengths',
      prompt: "What are your child's strongest interests or abilities?",
      shortExplanation: 'Select all that apply, and add optional notes below.',
      type: QuestionType.multipleSelectionWithText,
      options: _opts('supp_20', [
        'Music or singing',
        'Drawing or art',
        'Numbers or mathematics',
        'Memory for information',
        'Puzzles or problem-solving',
        'Building or arranging objects',
        'Physical activities or sports',
        'Technology or digital activities',
        'Strong interest in a particular topic',
        'Other',
      ]),
      placeholderHint: 'Optional: describe any special interest or strength...',
    ),
    SupplementaryQuestion(
      id: 'supp_21',
      displayOrder: 21,
      sectionTitle: 'F. Daily Living and Strengths',
      prompt:
          "What is your biggest concern regarding your child's development?",
      shortExplanation: 'Select all that apply.',
      type: QuestionType.multipleSelection,
      options: _opts('supp_21', [
        'Speech and communication',
        'Social interaction',
        'Emotional regulation',
        'Repetitive behaviour',
        'Sensory difficulties',
        'Learning and attention',
        'Daily living skills',
        'Behavioural challenges',
        'Other',
      ]),
    ),
    SupplementaryQuestion(
      id: 'supp_22',
      displayOrder: 22,
      sectionTitle: 'F. Daily Living and Strengths',
      prompt:
          "Is there anything else about your child's behaviour, development, strengths or needs that you would like the professional to know?",
      shortExplanation: 'Optional open-ended note for the reviewing clinician.',
      type: QuestionType.freeText,
      isRequired: false,
      placeholderHint:
          'Share any helpful context, daily routines, or questions for the specialist...',
    ),
  ];
}
