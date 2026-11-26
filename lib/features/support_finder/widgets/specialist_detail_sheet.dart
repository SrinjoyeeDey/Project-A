import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';
import '../data/demo_specialists_data.dart';

void showSpecialistDetailSheet(
  BuildContext context,
  SupportListing listing, {
  DemoLocationPreset? userArea,
}) {
  final distanceText = userArea != null
      ? listing.distanceLabelFrom(userArea)
      : listing.distanceLabelFrom(DemoSpecialistsData.demoAreas.first);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mintSage,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.obsidian, width: 1.0),
                    ),
                    child: Text(
                      listing.specialisation,
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.obsidian,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (listing.isDemoListing)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        'Demo listing',
                        style: AppTypography.caption.copyWith(fontSize: 11.5),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(listing.name, style: AppTypography.headingMedium),
              const SizedBox(height: 4),
              Text(
                listing.designation,
                style: AppTypography.bodySmall.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.local_hospital_outlined,
                      label: 'Clinic / Hospital',
                      value: listing.facilityName,
                    ),
                    const Divider(height: 18),
                    _DetailRow(
                      icon: Icons.location_on_outlined,
                      label: 'Address',
                      value: '${listing.address} ($distanceText)',
                    ),
                    if (listing.rating != null) ...[
                      const Divider(height: 18),
                      _DetailRow(
                        icon: Icons.star_outline_rounded,
                        label: 'Rating',
                        value: '${listing.rating!.toStringAsFixed(1)} / 5.0',
                      ),
                    ],
                    if (listing.availability != null) ...[
                      const Divider(height: 18),
                      _DetailRow(
                        icon: Icons.schedule_outlined,
                        label: 'Availability',
                        value: listing.availability!,
                      ),
                    ],
                    if (listing.phone != null) ...[
                      const Divider(height: 18),
                      _DetailRow(
                        icon: Icons.phone_outlined,
                        label: 'Contact',
                        value: listing.phone!,
                      ),
                    ],
                    if (listing.consultationInfo != null) ...[
                      const Divider(height: 18),
                      _DetailRow(
                        icon: Icons.medical_information_outlined,
                        label: 'Consultation',
                        value: listing.consultationInfo!,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.mintSageSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'Sample directory entry for demonstration. Please verify credentials and appointment availability directly with the care centre.',
                  style: AppTypography.bodySmall.copyWith(fontSize: 13),
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Get Directions',
                icon: Icons.directions_outlined,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Directions to ${listing.facilityName} (${listing.address})',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                label: 'Close',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppColors.obsidian),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.caption.copyWith(fontSize: 12.5),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTypography.bodyMedium.copyWith(fontSize: 15),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
