import '../../models/profile_model.dart';
import '../../models/report_model.dart';

/// Realistic local dummy data for profiles, sample reports, resources, and FAQs.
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

  static List<ReportModel> initialReports() {
    final now = DateTime.now();
    return [
      ReportModel(
        id: 'rep_maya_01',
        profileId: 'prof_maya',
        profileName: 'Maya Lin',
        profileAgeLabel: '3 yrs 4 mo',
        instrumentPlaceholder: 'ISAA Score Card (40 Items) • Demo Report',
        assessmentDate: now.subtract(const Duration(days: 14)),
        completionStatus: 'Completed',
        isaaTotalScore: 84,
        isaaMinScore: 40,
        isaaMaxScore: 200,
        isaaPrintedBandLabel: 'Mild autism',
        isaaDomainScores: const [
          DomainScoreSummary(
            domainId: 'domain_1',
            domainTitle: 'Social Relationship & Reciprocity',
            itemCount: 9,
            score: 21,
            maxScore: 45,
          ),
          DomainScoreSummary(
            domainId: 'domain_2',
            domainTitle: 'Emotional Responsiveness',
            itemCount: 5,
            score: 9,
            maxScore: 25,
          ),
          DomainScoreSummary(
            domainId: 'domain_3',
            domainTitle: 'Speech-Language & Communication',
            itemCount: 9,
            score: 22,
            maxScore: 45,
          ),
          DomainScoreSummary(
            domainId: 'domain_4',
            domainTitle: 'Behaviour Patterns',
            itemCount: 7,
            score: 14,
            maxScore: 35,
          ),
          DomainScoreSummary(
            domainId: 'domain_5',
            domainTitle: 'Sensory Aspects',
            itemCount: 6,
            score: 11,
            maxScore: 30,
          ),
          DomainScoreSummary(
            domainId: 'domain_6',
            domainTitle: 'Cognitive Component',
            itemCount: 4,
            score: 7,
            maxScore: 20,
          ),
        ],
        supplementaryEntries: const [
          SupplementaryAnswerEntry(
            sectionTitle: 'A. Developmental History',
            questionPrompt:
                'At what age did your child start using their first meaningful words?',
            answerDisplay: '18–24 months',
          ),
          SupplementaryAnswerEntry(
            sectionTitle: 'F. Daily Living and Strengths',
            questionPrompt:
                "What are your child's strongest interests or abilities?",
            answerDisplay: 'Music or singing, Building or arranging objects',
          ),
        ],
        screeningOutcomeTitle: 'Professional evaluation recommended',
        screeningOutcomeDescription:
            'The printed ISAA score-card band is shown for informational reference only, subject to verification of official scoring instructions and professional authorization. This is not a standalone medical diagnosis.',
        professionalObservations:
            'Pending qualified specialist review. Caregiver notes highlight strong musical memory alongside emerging joint-attention gestures.',
        professionalReviewStatus: 'Pending Specialist Review',
        domainObservations: const [
          DomainObservation(
            domainName: 'Social Relationship & Reciprocity',
            summary:
                'Responds consistently in quiet one-on-one settings; occasionally needs extra prompting in busy group environments.',
            status: DomainStatus.monitorClosely,
            keyNotes: [
              'Enjoys parallel play alongside familiar peers',
              'Warm eye contact during shared songs and books',
            ],
          ),
          DomainObservation(
            domainName: 'Speech-Language & Communication',
            summary:
                'Uses gestures to request items; joint-attention pointing to share interest was noted as emerging.',
            status: DomainStatus.followUpSuggested,
            keyNotes: [
              'Follows familiar 1-step verbal requests',
              'Would benefit from speech-language observation',
            ],
          ),
          DomainObservation(
            domainName: 'Behaviour Patterns',
            summary:
                'Finds predictability comforting and shows strong focus when arranging objects by colour or size.',
            status: DomainStatus.monitorClosely,
            keyNotes: [
              'Visual transition cues help during activity changes',
            ],
          ),
          DomainObservation(
            domainName: 'Sensory Aspects',
            summary:
                'Occasional sensitivity to sudden loud household appliances.',
            status: DomainStatus.typicalObservation,
            keyNotes: [
              'Comfortable with familiar caregivers and water play',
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
        instrumentPlaceholder: 'ISAA Score Card (40 Items) • Demo Report',
        assessmentDate: now.subtract(const Duration(days: 5)),
        completionStatus: 'Completed',
        isaaTotalScore: 64,
        isaaMinScore: 40,
        isaaMaxScore: 200,
        isaaPrintedBandLabel: 'No autism',
        isaaDomainScores: const [
          DomainScoreSummary(
            domainId: 'domain_1',
            domainTitle: 'Social Relationship & Reciprocity',
            itemCount: 9,
            score: 15,
            maxScore: 45,
          ),
          DomainScoreSummary(
            domainId: 'domain_2',
            domainTitle: 'Emotional Responsiveness',
            itemCount: 5,
            score: 8,
            maxScore: 25,
          ),
          DomainScoreSummary(
            domainId: 'domain_3',
            domainTitle: 'Speech-Language & Communication',
            itemCount: 9,
            score: 13,
            maxScore: 45,
          ),
          DomainScoreSummary(
            domainId: 'domain_4',
            domainTitle: 'Behaviour Patterns',
            itemCount: 7,
            score: 12,
            maxScore: 35,
          ),
          DomainScoreSummary(
            domainId: 'domain_5',
            domainTitle: 'Sensory Aspects',
            itemCount: 6,
            score: 9,
            maxScore: 30,
          ),
          DomainScoreSummary(
            domainId: 'domain_6',
            domainTitle: 'Cognitive Component',
            itemCount: 4,
            score: 7,
            maxScore: 20,
          ),
        ],
        supplementaryEntries: const [
          SupplementaryAnswerEntry(
            sectionTitle: 'D. Routines and Behaviour',
            questionPrompt:
                'How does your child respond when an expected routine changes?',
            answerDisplay: 'Needs some time to adjust',
          ),
        ],
        screeningOutcomeTitle: 'Screening information available',
        screeningOutcomeDescription:
            'The printed ISAA score-card band is shown for informational reference only, subject to verification of official scoring instructions and professional authorization. This is not a standalone medical diagnosis.',
        professionalObservations:
            'Reviewed by Care Team (Demo): Strong verbal curiosity; simple classroom transition countdowns recommended.',
        professionalReviewStatus: 'Reviewed by Care Team (Demo)',
        domainObservations: const [
          DomainObservation(
            domainName: 'Social Relationship & Reciprocity',
            summary:
                'Engages enthusiastically around shared topics of interest such as space and trains.',
            status: DomainStatus.typicalObservation,
            keyNotes: [
              'Initiates conversations with trusted adults',
            ],
          ),
          DomainObservation(
            domainName: 'Behaviour Patterns',
            summary:
                'Prefers advance notice before switching activities at school.',
            status: DomainStatus.monitorClosely,
            keyNotes: [
              'Responds well to a 5-minute countdown timer',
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
          'title': 'ISAA Screening Summary Generated',
          'subtitle': 'Maya Lin • 40 ISAA items + Additional Information',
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
          'q': 'How are the 40 ISAA items scored?',
          'a':
              'Each of the 40 original ISAA items is scored from 1 (Rarely) to 5 (Always), giving a total between 40 and 200. The Additional Developmental Information section is kept completely separate and never added to the ISAA score.',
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
