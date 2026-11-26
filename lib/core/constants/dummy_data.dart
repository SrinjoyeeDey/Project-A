import '../../models/assessment_model.dart';
import '../../models/profile_model.dart';
import '../../models/question_model.dart';
import '../../models/report_model.dart';

/// Realistic local dummy data for demonstration purposes.
/// All screening questions are clearly labelled as demo placeholders
/// designed to support future authorized clinical instrument integration.
class DummyData {
  DummyData._();

  static List<IndividualProfile> initialProfiles() {
    final now = DateTime.now();
    return [
      IndividualProfile(
        id: 'prof_maya',
        profileType: ProfileType.parentCaregiver,
        fullName: 'Maya Lin',
        dateOfBirth: DateTime(now.year - 3, now.month - 4, 14),
        gender: 'Female',
        preferredLanguage: 'English',
        relationship: 'Mother',
        schoolOrOccupationStatus: 'Preschool / Daycare',
        additionalInfo:
            'Enjoys music, water play, and stacking wooden blocks. Referred by pediatrician for routine developmental check-in.',
        consent: const ConsentSettings(
          dataCollectionConsent: true,
          dataSharingConsent: false,
          guardianConsent: true,
          anonymizedResearchConsent: true,
        ),
        createdAt: now.subtract(const Duration(days: 28)),
      ),
      IndividualProfile(
        id: 'prof_aarav',
        profileType: ProfileType.parentCaregiver,
        fullName: 'Aarav Patel',
        dateOfBirth: DateTime(now.year - 6, now.month - 1, 5),
        gender: 'Male',
        preferredLanguage: 'English',
        relationship: 'Father',
        schoolOrOccupationStatus: 'Primary School',
        additionalInfo:
            'Curious about trains and astronomy. Teachers noticed occasional difficulty during unstructured group transitions.',
        consent: const ConsentSettings(
          dataCollectionConsent: true,
          dataSharingConsent: true,
          guardianConsent: true,
          anonymizedResearchConsent: false,
        ),
        createdAt: now.subtract(const Duration(days: 12)),
      ),
    ];
  }

  static const AssessmentInstrument demoInstrument = AssessmentInstrument(
    id: 'demo_screening_v1',
    title: 'Developmental Observation Screening (Demo)',
    versionPlaceholder:
        'Demo Screening Framework v1.0 • Placeholder for Authorized Instrument',
    applicableAgeInfo: 'Demo configuration adaptable across age groups (18 months – Adult)',
    estimatedTime: '6–8 minutes',
    instructions: [
      'Read each question carefully and reflect on everyday observations over the past 2–4 weeks.',
      'Choose the response that best reflects typical, everyday behaviour rather than a single isolated day.',
      'Select "Not sure / Not observed" whenever you have not had the chance to observe a situation.',
      'Your progress is saved automatically so you can pause and resume at any time.',
    ],
    privacyNote:
        'All responses in this demonstration are stored locally on your device. This tool provides structured screening observations only and is not a medical diagnosis.',
    questions: [
      QuestionModel(
        id: 'q1',
        number: 1,
        sectionTitle: 'Social Interaction • Demo Item',
        prompt:
            'When you call their name from across a quiet room, how often do they turn or acknowledge you?',
        description:
            'Consider everyday moments at home when they are not deeply absorbed in a screen or favourite toy.',
        type: QuestionType.singleSelection,
        options: [
          QuestionOption(
            id: 'always',
            label: 'Consistently responds',
            subtitle: 'Turns or looks almost every time',
          ),
          QuestionOption(
            id: 'sometimes',
            label: 'Responds sometimes',
            subtitle: 'Needs a second prompt or gentle touch',
          ),
          QuestionOption(
            id: 'rarely',
            label: 'Rarely responds',
            subtitle: 'Often seems unaware someone is calling',
          ),
        ],
        allowNotSure: true,
      ),
      QuestionModel(
        id: 'q2',
        number: 2,
        sectionTitle: 'Communication • Demo Item',
        prompt:
            'Do they point or gesture to show you something interesting (not just to ask for an item)?',
        description:
            'For example, pointing toward a bird outside, a passing truck, or a picture in a book to share excitement.',
        type: QuestionType.yesNo,
        options: [
          QuestionOption(id: 'yes', label: 'Yes, regularly'),
          QuestionOption(id: 'no', label: 'No, not observed'),
        ],
        allowNotSure: true,
      ),
      QuestionModel(
        id: 'q3',
        number: 3,
        sectionTitle: 'Sensory & Environment • Demo Item',
        prompt:
            'Which everyday sensory situations seem noticeably uncomfortable or overwhelming?',
        description:
            'Select all situations where you have observed covering ears, distress, or strong avoidance.',
        type: QuestionType.multipleSelection,
        options: [
          QuestionOption(
            id: 'loud_sounds',
            label: 'Sudden or loud sounds',
            subtitle: 'Blenders, hand dryers, vacuum cleaners',
          ),
          QuestionOption(
            id: 'textures',
            label: 'Specific clothing or food textures',
            subtitle: 'Tags, seams, or mixed textures',
          ),
          QuestionOption(
            id: 'bright_lights',
            label: 'Bright lights or busy spaces',
            subtitle: 'Grocery stores, crowded gatherings',
          ),
          QuestionOption(
            id: 'none',
            label: 'None of these observed',
            subtitle: 'Generally comfortable across environments',
          ),
        ],
        allowNotSure: true,
      ),
      QuestionModel(
        id: 'q4',
        number: 4,
        sectionTitle: 'Behavioural Patterns • Demo Item',
        prompt:
            'How do they typically respond when a familiar daily routine changes unexpectedly?',
        description:
            'For example, taking a different route home or switching the order of bedtime activities.',
        type: QuestionType.dropdown,
        options: [
          QuestionOption(
            id: 'adapts_easily',
            label: 'Adapts easily with minimal reassurance',
          ),
          QuestionOption(
            id: 'mild_hesitation',
            label: 'Shows mild hesitation, then settles',
          ),
          QuestionOption(
            id: 'needs_support',
            label: 'Needs extra time and calm preparation',
          ),
          QuestionOption(
            id: 'significant_distress',
            label: 'Becomes noticeably distressed by small changes',
          ),
        ],
        allowNotSure: true,
      ),
      QuestionModel(
        id: 'q5',
        number: 5,
        sectionTitle: 'Play & Interests • Demo Item',
        prompt:
            'During unstructured play or free time, how do they engage with toys, objects, or hobbies?',
        description:
            'Reflect on whether play involves varied imagination, shared play with others, or focused repetitive routines.',
        type: QuestionType.singleSelection,
        options: [
          QuestionOption(
            id: 'varied_shared',
            label: 'Varied and shared with others',
            subtitle: 'Invites others into pretend or interactive play',
          ),
          QuestionOption(
            id: 'independent_focused',
            label: 'Independent and deeply focused',
            subtitle: 'Prefers organizing, lining up, or exploring details',
          ),
          QuestionOption(
            id: 'mixed',
            label: 'A mix of both',
            subtitle: 'Alternates between shared play and solo routines',
          ),
        ],
        allowNotSure: true,
      ),
      QuestionModel(
        id: 'q6',
        number: 6,
        sectionTitle: 'Developmental Notes • Demo Item',
        prompt:
            'Are there any specific strengths, communication milestones, or questions you would like to share?',
        description:
            'Optional open note. These observations can help guide a conversation with a pediatrician or specialist.',
        type: QuestionType.freeText,
        allowNotSure: false,
        placeholderHint:
            'Example: Uses 2-word phrases comfortably at home, loves singing songs, sometimes finds noisy classrooms tiring...',
      ),
    ],
  );

  static List<ReportModel> initialReports() {
    final now = DateTime.now();
    return [
      ReportModel(
        id: 'rep_maya_01',
        profileId: 'prof_maya',
        profileName: 'Maya Lin',
        profileAgeLabel: '3 yrs 4 mo',
        instrumentPlaceholder:
            'Demo Screening Framework v1.0 (Placeholder Instrument)',
        assessmentDate: now.subtract(const Duration(days: 14)),
        completionStatus: 'Completed',
        screeningOutcomeTitle: 'Further evaluation may be beneficial',
        screeningOutcomeDescription:
            'Based on the demo observations recorded, several communication and sensory patterns warrant a supportive follow-up discussion with a developmental pediatrician or early-intervention specialist. This summary is informational and not a clinical diagnosis.',
        professionalReviewStatus: 'Pending Specialist Review',
        domainObservations: const [
          DomainObservation(
            domainName: 'Social Interaction',
            summary:
                'Responds consistently in quiet one-on-one settings; occasionally needs extra prompting in busy group environments.',
            status: DomainStatus.monitorClosely,
            keyNotes: [
              'Enjoys parallel play alongside familiar peers',
              'Warm eye contact during shared songs and books',
            ],
          ),
          DomainObservation(
            domainName: 'Communication',
            summary:
                'Uses gestures to request items; joint-attention pointing to share interest was noted as emerging.',
            status: DomainStatus.followUpSuggested,
            keyNotes: [
              'Follows familiar 1-step verbal requests',
              'Would benefit from speech-language observation',
            ],
          ),
          DomainObservation(
            domainName: 'Behavioural Patterns',
            summary:
                'Finds predictability comforting and shows strong focus when arranging objects by colour or size.',
            status: DomainStatus.monitorClosely,
            keyNotes: [
              'Visual transition cues help during activity changes',
              'Sensitive to sudden loud household appliances',
            ],
          ),
          DomainObservation(
            domainName: 'Developmental Observations',
            summary:
                'Demonstrates strong musical memory and fine motor coordination during block play.',
            status: DomainStatus.typicalObservation,
            keyNotes: [
              'Curious about cause-and-effect toys',
              'Comfortable with familiar caregivers',
            ],
          ),
        ],
        recommendedNextSteps: const [
          'Share this summary with your pediatrician at your next scheduled visit.',
          'Consider a developmental & speech-language consultation for tailored guidance.',
          'Continue noting everyday communication moments and sensory preferences.',
        ],
      ),
      ReportModel(
        id: 'rep_aarav_01',
        profileId: 'prof_aarav',
        profileName: 'Aarav Patel',
        profileAgeLabel: '6 years',
        instrumentPlaceholder:
            'Demo Screening Framework v1.0 (Placeholder Instrument)',
        assessmentDate: now.subtract(const Duration(days: 5)),
        completionStatus: 'Completed',
        screeningOutcomeTitle: 'Screening information available',
        screeningOutcomeDescription:
            'Responses indicate strong verbal curiosity alongside mild sensitivity to unexpected classroom transitions. Discussing simple classroom accommodations with educators and a clinician may be helpful.',
        professionalReviewStatus: 'Reviewed by Care Team (Demo)',
        domainObservations: const [
          DomainObservation(
            domainName: 'Social Interaction',
            summary:
                'Engages enthusiastically around shared topics of interest such as space and trains.',
            status: DomainStatus.typicalObservation,
            keyNotes: [
              'Initiates conversations with trusted adults',
              'Prefers structured small-group games',
            ],
          ),
          DomainObservation(
            domainName: 'Communication',
            summary:
                'Expressive vocabulary is rich; occasionally takes figurative phrases literally.',
            status: DomainStatus.typicalObservation,
            keyNotes: [
              'Asks detailed follow-up questions',
              'Benefits from clear, direct instructions',
            ],
          ),
          DomainObservation(
            domainName: 'Behavioural Patterns',
            summary:
                'Prefers advance notice before switching activities at school.',
            status: DomainStatus.monitorClosely,
            keyNotes: [
              'Responds well to a 5-minute countdown timer',
              'Comfortable with predictable morning routines',
            ],
          ),
          DomainObservation(
            domainName: 'Developmental Observations',
            summary:
                'Strong pattern recognition, early reading skills, and sustained attention on preferred projects.',
            status: DomainStatus.typicalObservation,
            keyNotes: [
              'Enjoys independent reading and puzzles',
            ],
          ),
        ],
        recommendedNextSteps: const [
          'Share transition-support strategies with classroom teachers.',
          'Follow up with your family physician if new sensory or social questions arise.',
        ],
      ),
    ];
  }

  static List<Map<String, String>> get recentActivities => const [
        {
          'title': 'Developmental Screening Report Generated',
          'subtitle': 'Maya Lin • Demo Screening Framework v1.0',
          'time': '2 weeks ago',
          'type': 'report',
        },
        {
          'title': 'Profile Added: Aarav Patel',
          'subtitle': 'Parent / Caregiver profile • Primary School',
          'time': '12 days ago',
          'type': 'profile',
        },
        {
          'title': 'Saved Assessment Draft Available',
          'subtitle': 'Continue where you left off anytime',
          'time': '3 days ago',
          'type': 'assessment',
        },
      ];

  static List<Map<String, String>> get helpfulResources => const [
        {
          'id': 'res_1',
          'category': 'Understanding Differences',
          'title': 'Recognizing Early Social Communication Cues',
          'readTime': '4 min read',
          'summary':
              'A calm, practical guide to joint attention, gestures, and how children connect in their own ways.',
          'content':
              'Every child develops communication skills at a unique pace. Early social communication includes shared smiles, pointing to show interest, responding to their name, and back-and-forth vocal play. Observing how your child communicates in calm, familiar moments provides valuable context for your pediatrician.',
        },
        {
          'id': 'res_2',
          'category': 'Parent Guidance',
          'title': 'Supporting Smooth Daily Transitions at Home',
          'readTime': '5 min read',
          'summary':
              'Gentle visual schedules, countdown cues, and sensory-friendly routines that reduce transition stress.',
          'content':
              'Unexpected shifts between activities can feel overwhelming. Using a simple visual schedule, offering a two-minute verbal and visual countdown, and keeping a quiet corner available can help your child feel secure and prepared for what comes next.',
        },
        {
          'id': 'res_3',
          'category': 'Professional Support',
          'title': 'Preparing for a Developmental Consultation',
          'readTime': '3 min read',
          'summary':
              'What to bring, questions to ask, and how screening summaries support conversations with specialists.',
          'content':
              'When meeting with a pediatrician, speech-language pathologist, or developmental specialist, bringing concrete examples of daily routines, strengths, and questions helps make the visit productive. Remember that a screening tool is a starting point for conversation—not a diagnosis.',
        },
      ];

  static List<Map<String, String>> get faqs => const [
        {
          'q': 'Does this app provide an autism diagnosis?',
          'a':
              'No. Kindred Path provides structured developmental screening observations and educational guidance only. A formal diagnosis can only be made by a qualified healthcare professional through comprehensive clinical evaluation.',
        },
        {
          'q': 'Can I manage profiles for more than one child or myself?',
          'a':
              'Yes. You can create and switch between multiple Parent/Caregiver profiles as well as a Self-Assessment profile from the Profiles tab.',
        },
        {
          'q': 'What happens if I pause an assessment midway?',
          'a':
              'Your answers are saved automatically on your device during your session. You can resume from the Dashboard whenever you are ready.',
        },
        {
          'q': 'How is my family’s privacy protected?',
          'a':
              'In this demonstration, all profile details and screening responses remain locally on your device. You also have granular consent controls for data collection and sharing.',
        },
      ];
}
