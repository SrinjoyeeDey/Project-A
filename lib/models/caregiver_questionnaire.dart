enum CaregiverPromptType { choice, yesNo, text }

class CaregiverPrompt {
  final String id;
  final String section;
  final String prompt;
  final CaregiverPromptType type;
  final List<String> choices;
  final String hint;

  const CaregiverPrompt({
    required this.id,
    required this.section,
    required this.prompt,
    required this.type,
    this.choices = const [],
    this.hint = '',
  });
}

const caregiverPromptSections = [
  'Everyday development',
  'Social connection & play',
  'Behaviour & senses',
];

const caregiverPrompts = [
  CaregiverPrompt(
    id: 'development_goals',
    section: 'Everyday development',
    prompt:
        'What would you most like a professional to understand about your child’s development?',
    type: CaregiverPromptType.text,
    hint: 'Share anything that feels important to you',
  ),
  CaregiverPrompt(
    id: 'communication_style',
    section: 'Everyday development',
    prompt: 'How does your child usually communicate their needs?',
    type: CaregiverPromptType.choice,
    choices: [
      'Words or short phrases',
      'Sounds or vocalisations',
      'Gestures or pointing',
      'A mix of these',
      'I’m not sure',
    ],
  ),
  CaregiverPrompt(
    id: 'milestone_notes',
    section: 'Everyday development',
    prompt: 'Is there a milestone or recent change you would like to note?',
    type: CaregiverPromptType.text,
    hint: 'Optional notes',
  ),
  CaregiverPrompt(
    id: 'social_connection',
    section: 'Social connection & play',
    prompt:
        'Would you like to share anything about how your child connects with familiar people?',
    type: CaregiverPromptType.yesNo,
  ),
  CaregiverPrompt(
    id: 'play_style',
    section: 'Social connection & play',
    prompt: 'What kind of play would you like to talk about?',
    type: CaregiverPromptType.choice,
    choices: [
      'Playing together',
      'Pretend or make-believe play',
      'Exploring objects or activities',
      'Different kinds of play',
      'I’m not sure',
    ],
  ),
  CaregiverPrompt(
    id: 'shared_activities',
    section: 'Social connection & play',
    prompt: 'What do you notice during shared activities?',
    type: CaregiverPromptType.text,
    hint: 'Optional notes',
  ),
  CaregiverPrompt(
    id: 'sensory_notes',
    section: 'Behaviour & senses',
    prompt: 'Would you like to note any sensory experiences?',
    type: CaregiverPromptType.yesNo,
  ),
  CaregiverPrompt(
    id: 'everyday_behaviour',
    section: 'Behaviour & senses',
    prompt: 'Are there everyday situations you would like to describe?',
    type: CaregiverPromptType.text,
    hint: 'Optional notes',
  ),
  CaregiverPrompt(
    id: 'family_context',
    section: 'Behaviour & senses',
    prompt: 'Is there any other context you would like to share?',
    type: CaregiverPromptType.text,
    hint: 'Optional notes',
  ),
];
