/// Static constants and option lists used across the frontend.
class AppConstants {
  AppConstants._();

  static const String appName = 'Kindred Path';
  static const String appTagline = 'Developmental Screening & Support';
  static const String demoOtpCode = '123456';

  static const List<String> countryCodes = [
    '+1',
    '+44',
    '+91',
    '+61',
    '+65',
    '+971',
  ];

  static const List<String> languages = [
    'English',
    'Hindi',
    'Bengali',
    'Tamil',
    'Marathi',
    'Spanish',
    'Arabic',
  ];

  static const List<String> genders = [
    'Prefer not to say',
    'Female',
    'Male',
    'Non-binary',
  ];

  static const List<String> caregiverRelationships = [
    'Mother',
    'Father',
    'Legal Guardian',
    'Grandparent',
    'Sibling',
    'Therapist / Educator',
    'Other Caregiver',
  ];

  static const List<String> schoolOccupationStatuses = [
    'Not yet in preschool',
    'Preschool / Daycare',
    'Primary School',
    'Secondary School',
    'Home-educated',
    'University / Vocational',
    'Employed',
    'Other',
  ];

  static const List<String> communicationMethods = [
    'In-app updates',
    'Email',
    'Phone call',
    'SMS / Messaging',
  ];

  static const List<String> communicationPatterns = [
    'Prefer not to specify',
    'Conversational / full sentences',
    'Short phrases or single words',
    'Gestures, signs, or AAC device',
    'Non-speaking / pre-verbal',
  ];

  static const List<String> priorEvaluationStatuses = [
    'No prior evaluation',
    'Yes, previously evaluated',
    'Currently scheduled / on waitlist',
  ];
}
