import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../data/demo_specialists_data.dart';
import '../widgets/monochrome_support_map.dart';
import '../widgets/specialist_detail_sheet.dart';

class FindSupportScreen extends StatefulWidget {
  const FindSupportScreen({super.key});

  @override
  State<FindSupportScreen> createState() => _FindSupportScreenState();
}

class _FindSupportScreenState extends State<FindSupportScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<SupportCategory> _selectedCategories = {};
  SupportSortOption _sortOption = SupportSortOption.nearest;
  DemoLocationPreset _userArea = DemoSpecialistsData.demoAreas.first;
  String _selectedId = DemoSpecialistsData.listings.first.id;
  bool _mobileListOnly = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<SupportListing> get _filteredListings {
    final query = _searchCtrl.text.trim().toLowerCase();
    var list = DemoSpecialistsData.listings.where((item) {
      if (_selectedCategories.isNotEmpty &&
          !_selectedCategories.contains(item.category)) {
        return false;
      }
      if (query.isEmpty) return true;
      return item.name.toLowerCase().contains(query) ||
          item.specialisation.toLowerCase().contains(query) ||
          item.facilityName.toLowerCase().contains(query) ||
          item.area.toLowerCase().contains(query) ||
          item.address.toLowerCase().contains(query);
    }).toList();

    switch (_sortOption) {
      case SupportSortOption.nearest:
        list.sort((a, b) => a
            .distanceFromKm(_userArea)
            .compareTo(b.distanceFromKm(_userArea)));
        break;
      case SupportSortOption.rating:
        list.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
        break;
      case SupportSortOption.specialisation:
        list.sort((a, b) => a.specialisation.compareTo(b.specialisation));
        break;
    }
    return list;
  }

  void _selectListing(SupportListing item) {
    setState(() => _selectedId = item.id);
  }

  void _openAreaPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Select demo area', style: AppTypography.headingMedium),
              const SizedBox(height: 6),
              Text(
                'GPS location is not active in this demo. Choose an area to preview nearby specialists.',
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 14),
              ...DemoSpecialistsData.demoAreas.map((area) {
                final selected = area.name == _userArea.name;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color:
                            selected ? AppColors.obsidian : AppColors.border,
                        width: selected ? 1.35 : 1.0,
                      ),
                    ),
                    tileColor:
                        selected ? AppColors.mintSageSoft : AppColors.white,
                    leading: const Icon(
                      Icons.place_outlined,
                      color: AppColors.obsidian,
                    ),
                    title: Text(area.name, style: AppTypography.labelLarge),
                    trailing: selected
                        ? const Icon(Icons.check_rounded,
                            color: AppColors.obsidian)
                        : null,
                    onTap: () {
                      setState(() => _userArea = area);
                      Navigator.of(ctx).pop();
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Filter & Sort', style: AppTypography.headingMedium),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedCategories.clear();
                          _sortOption = SupportSortOption.nearest;
                        });
                        setModalState(() {});
                      },
                      child: Text(
                        'Reset',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.forestGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Sort by', style: AppTypography.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: SupportSortOption.values.map((opt) {
                    final selected = _sortOption == opt;
                    return ChoiceChip(
                      label: Text(
                        opt.label,
                        style: AppTypography.labelLarge.copyWith(
                          fontSize: 13,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: AppColors.obsidian,
                        ),
                      ),
                      selected: selected,
                      selectedColor: AppColors.warmApricot,
                      backgroundColor: AppColors.white,
                      checkmarkColor: AppColors.obsidian,
                      side: BorderSide(
                        color: AppColors.obsidian,
                        width: selected ? 1.3 : 1.0,
                      ),
                      onSelected: (_) {
                        setState(() => _sortOption = opt);
                        setModalState(() {});
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Text('Specialisations', style: AppTypography.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: SupportCategory.values
                      .where((c) => c != SupportCategory.all)
                      .map((cat) {
                    final selected = _selectedCategories.contains(cat);
                    return FilterChip(
                      label: Text(
                        cat.label,
                        style: AppTypography.labelLarge.copyWith(
                          fontSize: 13,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: AppColors.obsidian,
                        ),
                      ),
                      selected: selected,
                      selectedColor: AppColors.warmApricot,
                      backgroundColor: AppColors.white,
                      checkmarkColor: AppColors.obsidian,
                      side: BorderSide(
                        color: AppColors.obsidian,
                        width: selected ? 1.3 : 1.0,
                      ),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _selectedCategories.add(cat);
                          } else {
                            _selectedCategories.remove(cat);
                          }
                        });
                        setModalState(() {});
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.obsidian,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Apply Filters'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listings = _filteredListings;
    final selected = listings.where((e) => e.id == _selectedId).firstOrNull ??
        (listings.isNotEmpty ? listings.first : null);
    final isDesktop = MediaQuery.sizeOf(context).width >= 860;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: isDesktop
            ? _buildDesktopLayout(listings, selected)
            : _buildMobileLayout(listings, selected),
      ),
    );
  }

  Widget _buildDesktopLayout(
    List<SupportListing> listings,
    SupportListing? selected,
  ) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // LEFT PANEL: Floating white specialist listing panel
          Container(
            width: 396,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.obsidian, width: 1.25),
              boxShadow: AppColors.softCardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: () => context.pop(),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.obsidian,
                                  width: 1.2,
                                ),
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                size: 18,
                                color: AppColors.obsidian,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Find Nearby Support',
                              style: AppTypography.headingMedium.copyWith(
                                fontSize: 20,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Filter & Sort',
                            onPressed: _openFilterSheet,
                            style: IconButton.styleFrom(
                              minimumSize: const Size(44, 44),
                              side: const BorderSide(
                                color: AppColors.obsidian,
                                width: 1.15,
                              ),
                            ),
                            icon: const Icon(
                              Icons.tune_rounded,
                              size: 19,
                              color: AppColors.obsidian,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Looking for professional guidance? Explore developmental specialists and care centres near you.',
                        style: AppTypography.bodySmall.copyWith(fontSize: 13.5),
                      ),
                      const SizedBox(height: 12),
                      _SearchInputField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 10),
                      _CategoryChipsStrip(
                        selectedCategories: _selectedCategories,
                        onSelect: (cat) {
                          setState(() {
                            if (cat == SupportCategory.all) {
                              _selectedCategories.clear();
                            } else if (_selectedCategories.contains(cat)) {
                              _selectedCategories.remove(cat);
                            } else {
                              _selectedCategories.add(cat);
                            }
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: listings.isEmpty
                      ? _EmptyFilterState(
                          onReset: () => setState(() {
                            _searchCtrl.clear();
                            _selectedCategories.clear();
                          }),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(14),
                          itemCount: listings.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = listings[index];
                            return _SpecialistCard(
                              listing: item,
                              distanceLabel: item.distanceLabelFrom(_userArea),
                              isSelected: selected?.id == item.id,
                              onTap: () => _selectListing(item),
                              onViewDetails: () => showSpecialistDetailSheet(
                                context,
                                item,
                                userArea: _userArea,
                              ),
                              onDirections: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Directions to ${item.facilityName} (${item.address})',
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // RIGHT PANEL: Dominant Interactive Map + Bottom-Right Floating Detail Card
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFDCDEDB),
                        width: 1.0,
                      ),
                    ),
                    child: MonochromeSupportMap(
                      listings: listings,
                      selectedListing: selected,
                      userArea: _userArea,
                      onSelectListing: _selectListing,
                      onChangeAreaTap: _openAreaPicker,
                    ),
                  ),
                ),
                if (selected != null)
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: 18,
                    child: _FloatingSelectedOverlayCard(
                      listing: selected,
                      distanceLabel: selected.distanceLabelFrom(_userArea),
                      onViewDetails: () => showSpecialistDetailSheet(
                        context,
                        selected,
                        userArea: _userArea,
                      ),
                      onDirections: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Directions to ${selected.facilityName} (${selected.address})',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(
    List<SupportListing> listings,
    SupportListing? selected,
  ) {
    if (_mobileListOnly) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: _MobileTopOverlayHeader(
              searchCtrl: _searchCtrl,
              userArea: _userArea,
              isListOnly: true,
              onSearchChanged: (_) => setState(() {}),
              onFilterTap: _openFilterSheet,
              onAreaTap: _openAreaPicker,
              onToggleView: () => setState(() => _mobileListOnly = false),
            ),
          ),
          _CategoryChipsStrip(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            selectedCategories: _selectedCategories,
            onSelect: (cat) {
              setState(() {
                if (cat == SupportCategory.all) {
                  _selectedCategories.clear();
                } else if (_selectedCategories.contains(cat)) {
                  _selectedCategories.remove(cat);
                } else {
                  _selectedCategories.add(cat);
                }
              });
            },
          ),
          const SizedBox(height: 10),
          Expanded(
            child: listings.isEmpty
                ? _EmptyFilterState(
                    onReset: () => setState(() {
                      _searchCtrl.clear();
                      _selectedCategories.clear();
                    }),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: listings.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = listings[index];
                      return _SpecialistCard(
                        listing: item,
                        distanceLabel: item.distanceLabelFrom(_userArea),
                        isSelected: selected?.id == item.id,
                        onTap: () {
                          _selectListing(item);
                          setState(() => _mobileListOnly = false);
                        },
                        onViewDetails: () => showSpecialistDetailSheet(
                          context,
                          item,
                          userArea: _userArea,
                        ),
                        onDirections: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Directions to ${item.facilityName}',
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        // Full-screen Map (occupies ~72% of initial screen above collapsed sheet)
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 110),
            child: MonochromeSupportMap(
              listings: listings,
              selectedListing: selected,
              userArea: _userArea,
              onSelectListing: _selectListing,
              onChangeAreaTap: _openAreaPicker,
              showAreaPill: false,
            ),
          ),
        ),

        // Floating Top Search & Location Bar
        Positioned(
          top: 10,
          left: 12,
          right: 12,
          child: _MobileTopOverlayHeader(
            searchCtrl: _searchCtrl,
            userArea: _userArea,
            isListOnly: false,
            onSearchChanged: (_) => setState(() {}),
            onFilterTap: _openFilterSheet,
            onAreaTap: _openAreaPicker,
            onToggleView: () => setState(() => _mobileListOnly = true),
          ),
        ),

        // Uber/Rapido-inspired Expandable Bottom Sheet
        DraggableScrollableSheet(
          initialChildSize: 0.32,
          minChildSize: 0.24,
          maxChildSize: 0.74,
          snap: true,
          snapSizes: const [0.32, 0.74],
          builder: (ctx, scrollCtrl) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(
                  top: BorderSide(color: Color(0xFFD5D8D6), width: 1.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x1C0E0F11),
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        '${listings.length} nearby ${listings.length == 1 ? 'result' : 'results'}',
                        style: AppTypography.labelLarge.copyWith(fontSize: 15),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _openFilterSheet,
                        icon: const Icon(Icons.sort_rounded, size: 17),
                        label: Text(
                          _sortOption.label,
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.forestGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (selected != null) ...[
                    const SizedBox(height: 6),
                    _SpecialistCard(
                      listing: selected,
                      distanceLabel: selected.distanceLabelFrom(_userArea),
                      isSelected: true,
                      onTap: () => showSpecialistDetailSheet(
                        context,
                        selected,
                        userArea: _userArea,
                      ),
                      onViewDetails: () => showSpecialistDetailSheet(
                        context,
                        selected,
                        userArea: _userArea,
                      ),
                      onDirections: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Directions to ${selected.facilityName}',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 14),
                  _CategoryChipsStrip(
                    selectedCategories: _selectedCategories,
                    onSelect: (cat) {
                      setState(() {
                        if (cat == SupportCategory.all) {
                          _selectedCategories.clear();
                        } else if (_selectedCategories.contains(cat)) {
                          _selectedCategories.remove(cat);
                        } else {
                          _selectedCategories.add(cat);
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  ...listings
                      .where((e) => e.id != selected?.id)
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _SpecialistCard(
                            listing: item,
                            distanceLabel: item.distanceLabelFrom(_userArea),
                            isSelected: false,
                            onTap: () => _selectListing(item),
                            onViewDetails: () => showSpecialistDetailSheet(
                              context,
                              item,
                              userArea: _userArea,
                            ),
                            onDirections: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Directions to ${item.facilityName}',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _MobileTopOverlayHeader extends StatelessWidget {
  final TextEditingController searchCtrl;
  final DemoLocationPreset userArea;
  final bool isListOnly;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onFilterTap;
  final VoidCallback onAreaTap;
  final VoidCallback onToggleView;

  const _MobileTopOverlayHeader({
    required this.searchCtrl,
    required this.userArea,
    required this.isListOnly,
    required this.onSearchChanged,
    required this.onFilterTap,
    required this.onAreaTap,
    required this.onToggleView,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.obsidian, width: 1.25),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => context.pop(),
                borderRadius: BorderRadius.circular(10),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 20,
                    color: AppColors.obsidian,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Find Nearby Support',
                  style: AppTypography.headingSmall.copyWith(fontSize: 17),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              InkWell(
                onTap: onToggleView,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mintSageSoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.obsidian, width: 1.1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isListOnly ? Icons.map_outlined : Icons.list_rounded,
                        size: 16,
                        color: AppColors.obsidian,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isListOnly ? 'Map' : 'List',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.obsidian,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _SearchInputField(
                  controller: searchCtrl,
                  onChanged: onSearchChanged,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Filter & Sort',
                onPressed: onFilterTap,
                style: IconButton.styleFrom(
                  minimumSize: const Size(46, 46),
                  backgroundColor: AppColors.surfaceMuted,
                  side: const BorderSide(color: AppColors.obsidian, width: 1.1),
                ),
                icon: const Icon(
                  Icons.tune_rounded,
                  size: 19,
                  color: AppColors.obsidian,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: onAreaTap,
            borderRadius: BorderRadius.circular(10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.place_outlined,
                  size: 15,
                  color: AppColors.forestGreen,
                ),
                const SizedBox(width: 4),
                Text(
                  'Area: ${userArea.name} (Demo) · Change',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.obsidian,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchInputField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchInputField({
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: AppTypography.bodyMedium.copyWith(fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Search doctor, clinic, speciality, or area...',
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          filled: true,
          fillColor: AppColors.surfaceMuted,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.obsidian, width: 1.3),
          ),
        ),
      ),
    );
  }
}

class _CategoryChipsStrip extends StatelessWidget {
  final Set<SupportCategory> selectedCategories;
  final ValueChanged<SupportCategory> onSelect;
  final EdgeInsetsGeometry padding;

  const _CategoryChipsStrip({
    required this.selectedCategories,
    required this.onSelect,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        padding: padding,
        scrollDirection: Axis.horizontal,
        itemCount: SupportCategory.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final cat = SupportCategory.values[index];
          final isSelected = cat == SupportCategory.all
              ? selectedCategories.isEmpty
              : selectedCategories.contains(cat);

          return ChoiceChip(
            label: Text(
              cat.label,
              style: AppTypography.labelMedium.copyWith(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: AppColors.obsidian,
              ),
            ),
            selected: isSelected,
            selectedColor: AppColors.warmApricot,
            backgroundColor: AppColors.white,
            checkmarkColor: AppColors.obsidian,
            side: BorderSide(
              color: isSelected ? AppColors.obsidian : AppColors.border,
              width: isSelected ? 1.3 : 1.0,
            ),
            onSelected: (_) => onSelect(cat),
          );
        },
      ),
    );
  }
}

class _SpecialistCard extends StatelessWidget {
  final SupportListing listing;
  final String distanceLabel;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onViewDetails;
  final VoidCallback onDirections;

  const _SpecialistCard({
    required this.listing,
    required this.distanceLabel,
    required this.isSelected,
    required this.onTap,
    required this.onViewDetails,
    required this.onDirections,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.mintSageSoft : AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.obsidian : AppColors.border,
              width: isSelected ? 1.35 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.name,
                          style: AppTypography.labelLarge.copyWith(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          listing.specialisation,
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.forestGreen,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.mintSage : AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.obsidian
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      distanceLabel,
                      style: AppTypography.labelMedium.copyWith(
                        fontSize: 11.5,
                        color: AppColors.obsidian,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                listing.facilityName,
                style: AppTypography.bodyMedium.copyWith(fontSize: 14),
              ),
              Text(
                listing.address,
                style: AppTypography.bodySmall.copyWith(fontSize: 13),
              ),
              if (listing.rating != null || listing.availability != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    if (listing.rating != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: AppColors.obsidian,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            listing.rating!.toStringAsFixed(1),
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.obsidian,
                            ),
                          ),
                        ],
                      ),
                    if (listing.availability != null)
                      Text(
                        listing.availability!,
                        style: AppTypography.caption.copyWith(fontSize: 12.5),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: onViewDetails,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.obsidian,
                          backgroundColor: AppColors.white,
                          side: const BorderSide(
                            color: AppColors.obsidian,
                            width: 1.15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('View Details'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: onDirections,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.obsidian,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.directions_outlined, size: 17),
                        label: const Text('Directions'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingSelectedOverlayCard extends StatelessWidget {
  final SupportListing listing;
  final String distanceLabel;
  final VoidCallback onViewDetails;
  final VoidCallback onDirections;

  const _FloatingSelectedOverlayCard({
    required this.listing,
    required this.distanceLabel,
    required this.onViewDetails,
    required this.onDirections,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0E2E0), width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x160E0F11),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            listing.name,
                            style: AppTypography.headingSmall.copyWith(
                              fontSize: 17,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.mintSage,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.obsidian,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            listing.specialisation,
                            style: AppTypography.labelMedium.copyWith(
                              fontSize: 11.5,
                              color: AppColors.obsidian,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 20,
                      runSpacing: 4,
                      children: [
                        _MiniMeta(
                          label: 'Facility',
                          value: listing.facilityName,
                        ),
                        _MiniMeta(
                          label: 'Distance',
                          value: distanceLabel,
                        ),
                        if (listing.availability != null)
                          _MiniMeta(
                            label: 'Hours',
                            value: listing.availability!,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: onViewDetails,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(110, 44),
                  foregroundColor: AppColors.obsidian,
                  side: const BorderSide(color: AppColors.obsidian, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('View Details'),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: onDirections,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(136, 44),
                  backgroundColor: AppColors.obsidian,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.directions_outlined, size: 17),
                label: const Text('Get Directions'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMeta extends StatelessWidget {
  final String label;
  final String value;

  const _MiniMeta({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption.copyWith(fontSize: 11.5)),
        Text(
          value,
          style: AppTypography.labelLarge.copyWith(fontSize: 13.5),
        ),
      ],
    );
  }
}

class _EmptyFilterState extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptyFilterState({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 34,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 10),
            Text(
              'No matching specialists found',
              style: AppTypography.headingSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Try clearing your search or selecting another specialisation.',
              style: AppTypography.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: onReset,
              child: const Text('Reset Filters'),
            ),
          ],
        ),
      ),
    );
  }
}
