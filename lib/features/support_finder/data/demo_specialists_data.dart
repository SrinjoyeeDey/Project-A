import 'package:latlong2/latlong.dart';

enum SupportCategory {
  all('All'),
  developmentalPaediatrician('Developmental Paediatricians'),
  childPsychologist('Child Psychologists'),
  clinicalPsychologist('Clinical Psychologists'),
  speechTherapist('Speech Therapists'),
  occupationalTherapist('Occupational Therapists'),
  autismAssessmentCentre('Autism Assessment Centres'),
  hospital('Hospitals');

  final String label;
  const SupportCategory(this.label);
}

enum SupportSortOption {
  nearest('Nearest first'),
  rating('Highest rated'),
  specialisation('Specialisation (A–Z)');

  final String label;
  const SupportSortOption(this.label);
}

class SupportListing {
  final String id;
  final String name;
  final String designation;
  final SupportCategory category;
  final String specialisation;
  final String facilityName;
  final String address;
  final String area;
  final double latitude;
  final double longitude;
  final double? rating;
  final String? availability;
  final String? phone;
  final String? consultationInfo;
  final bool isDemoListing;

  const SupportListing({
    required this.id,
    required this.name,
    required this.designation,
    required this.category,
    required this.specialisation,
    required this.facilityName,
    required this.address,
    required this.area,
    required this.latitude,
    required this.longitude,
    this.rating,
    this.availability,
    this.phone,
    this.consultationInfo,
    this.isDemoListing = true,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  double distanceFromKm(DemoLocationPreset origin) {
    const distance = Distance();
    final meters = distance.as(
      LengthUnit.Meter,
      origin.latLng,
      latLng,
    );
    return meters / 1000.0;
  }

  String distanceLabelFrom(DemoLocationPreset origin) =>
      '${distanceFromKm(origin).toStringAsFixed(1)} km away';
}

class DemoLocationPreset {
  final String name;
  final double latitude;
  final double longitude;

  const DemoLocationPreset({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  LatLng get latLng => LatLng(latitude, longitude);
}

class DemoSpecialistsData {
  DemoSpecialistsData._();

  static const List<DemoLocationPreset> demoAreas = [
    DemoLocationPreset(
      name: 'Central Bengaluru (Cubbon Park)',
      latitude: 12.9756,
      longitude: 77.5929,
    ),
    DemoLocationPreset(
      name: 'Indiranagar',
      latitude: 12.9784,
      longitude: 77.6408,
    ),
    DemoLocationPreset(
      name: 'Koramangala',
      latitude: 12.9352,
      longitude: 77.6245,
    ),
    DemoLocationPreset(
      name: 'Jayanagar',
      latitude: 12.9299,
      longitude: 77.5824,
    ),
  ];

  static const List<SupportListing> listings = [
    SupportListing(
      id: 'sup_1',
      name: 'Dr. Ananya Rao',
      designation: 'MD, Developmental Paediatrics',
      category: SupportCategory.developmentalPaediatrician,
      specialisation: 'Developmental Paediatrician',
      facilityName: 'Kindred Child Development Clinic',
      address: '14 Richmond Road, Shanthala Nagar, Bengaluru',
      area: 'Richmond Town',
      latitude: 12.9668,
      longitude: 77.6012,
      rating: 4.8,
      availability: 'Mon–Fri, 9:30 AM – 4:30 PM',
      phone: '+91 80 4123 8910',
      consultationInfo: 'In-clinic & caregiver review sessions (45 mins)',
    ),
    SupportListing(
      id: 'sup_2',
      name: 'Oakridge Autism & Neurodevelopment Centre',
      designation: 'Multidisciplinary Assessment Centre',
      category: SupportCategory.autismAssessmentCentre,
      specialisation: 'Autism Assessment Centre',
      facilityName: 'Oakridge Care Campus',
      address: '100 Feet Road, HAL 2nd Stage, Indiranagar, Bengaluru',
      area: 'Indiranagar',
      latitude: 12.9742,
      longitude: 77.6401,
      rating: 4.7,
      availability: 'Tue–Sat, 9:00 AM – 5:00 PM',
      phone: '+91 80 4290 1122',
      consultationInfo: 'Comprehensive ISAA & developmental evaluations',
    ),
    SupportListing(
      id: 'sup_3',
      name: 'Dr. David Menon',
      designation: 'PhD, Child & Adolescent Psychology',
      category: SupportCategory.childPsychologist,
      specialisation: 'Child Psychologist',
      facilityName: 'Koramangala Family Guidance Practice',
      address: '4th Block, 80 Feet Road, Koramangala, Bengaluru',
      area: 'Koramangala',
      latitude: 12.9369,
      longitude: 77.6267,
      availability: 'Wed–Sat, 10:00 AM – 6:00 PM',
      phone: '+91 80 4182 7741',
      consultationInfo: 'Parent-child behavioural observation & family guidance',
    ),
    SupportListing(
      id: 'sup_4',
      name: 'Meera Krishnan',
      designation: 'M.Sc. Speech-Language Pathology',
      category: SupportCategory.speechTherapist,
      specialisation: 'Speech-Language Therapist',
      facilityName: 'ClearVoice Paediatric Therapy',
      address: '11th Main Road, 3rd Block, Jayanagar, Bengaluru',
      area: 'Jayanagar',
      latitude: 12.9318,
      longitude: 77.5837,
      rating: 4.9,
      availability: 'Mon–Fri, 10:00 AM – 6:00 PM',
      consultationInfo: 'Early communication, AAC & social pragmatics support',
    ),
    SupportListing(
      id: 'sup_5',
      name: 'Central Paediatric & Neurodevelopment Hospital',
      designation: 'Paediatric Neurodevelopment Wing',
      category: SupportCategory.hospital,
      specialisation: 'Paediatric & Developmental Hospital',
      facilityName: 'Central Medical Complex',
      address: 'Vittal Mallya Road, Ashok Nagar, Bengaluru',
      area: 'Ashok Nagar',
      latitude: 12.9711,
      longitude: 77.5964,
      rating: 4.6,
      availability: 'Mon–Sat, Outpatient 8:30 AM – 3:30 PM',
      phone: '+91 80 2600 4500',
      consultationInfo: 'Referral-based paediatric neurology & developmental clinic',
    ),
    SupportListing(
      id: 'sup_6',
      name: 'Rohan Deshmukh',
      designation: 'MOT, Paediatric Occupational Therapy',
      category: SupportCategory.occupationalTherapist,
      specialisation: 'Occupational Therapist',
      facilityName: 'SensorySteps Therapy Studio',
      address: 'Sampige Road, Malleswaram, Bengaluru',
      area: 'Malleswaram',
      latitude: 12.9968,
      longitude: 77.5714,
      phone: '+91 80 4112 3390',
      consultationInfo: 'Sensory integration, fine motor & daily living skills',
    ),
    SupportListing(
      id: 'sup_7',
      name: 'Dr. Sarah Alverez',
      designation: 'PsyD, Clinical Psychology',
      category: SupportCategory.clinicalPsychologist,
      specialisation: 'Clinical Psychologist',
      facilityName: 'Ulsoor Lake Behavioural Health',
      address: 'Ulsoor Road, Halasuru, Bengaluru',
      area: 'Ulsoor',
      latitude: 12.9817,
      longitude: 77.6213,
      rating: 4.7,
      availability: 'Mon, Tue, Thu, 9:00 AM – 5:00 PM',
      consultationInfo: 'Diagnostic evaluation & caregiver counselling',
    ),
  ];
}
