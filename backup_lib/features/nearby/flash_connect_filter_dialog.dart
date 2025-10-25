import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/models/flash_connect_filter.dart';
import '../core/providers.dart'; // Assuming your providers are here

class FlashConnectFilterDialog extends ConsumerStatefulWidget {
  const FlashConnectFilterDialog({super.key});

  @override
  ConsumerState<FlashConnectFilterDialog> createState() => _FlashConnectFilterDialogState();
}

class _FlashConnectFilterDialogState extends ConsumerState<FlashConnectFilterDialog> {
  final _bioController = TextEditingController();
  final _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final filter = ref.read(flashConnectFilterProvider);
    _bioController.text = filter.quickBio ?? '';
    _locationController.text = filter.location ?? '';
  }

  @override
  void dispose() {
    _bioController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    Navigator.of(context).pop();
  }

  void _quickApply(String availability, String dateType) {
    final filter = ref.read(flashConnectFilterProvider.notifier);
    filter.state = filter.state.copyWith(
      availability: availability,
      dateType: dateType,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final filter = ref.watch(flashConnectFilterProvider);
    final filterNotifier = ref.read(flashConnectFilterProvider.notifier);

    return Dialog(
      backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Flash Connect',
                  style: TextStyle(
                    color: isDarkMode ? Colors.orange[200] : Colors.orange[800],
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Quick Options
            Text(
              'Quick Connect',
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _QuickOptionChip(
                  label: '☕ Coffee Now',
                  onTap: () => _quickApply('Now', 'Coffee/Chat'),
                ),
                _QuickOptionChip(
                  label: '🍽️ Dinner Tonight',
                  onTap: () => _quickApply('Tonight', 'Dinner'),
                ),
                _QuickOptionChip(
                  label: '🚶 Walk & Talk',
                  onTap: () => _quickApply('Today', 'Walk'),
                ),
                _QuickOptionChip(
                  label: '🎬 Weekend Fun',
                  onTap: () => _quickApply('Weekend', 'Movie/Event'),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Location
            _FilterSection(
              title: '📍 Location',
              isDarkMode: isDarkMode,
              children: [
                TextField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    hintText: 'Current city or area',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onChanged: (value) {
                    filterNotifier.state = filter.copyWith(location: value);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Within ${filter.distanceRange?.round()} km',
                            style: TextStyle(
                              color: isDarkMode ? Colors.white : Colors.black,
                            ),
                          ),
                          Slider(
                            value: filter.distanceRange ?? 10.0,
                            min: 1,
                            max: 50,
                            divisions: 49,
                            onChanged: (value) {
                              filterNotifier.state = filter.copyWith(distanceRange: value);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Switch(
                      value: filter.openToTravel,
                      onChanged: (value) {
                        filterNotifier.state = filter.copyWith(openToTravel: value);
                      },
                    ),
                    Text('Open to travel', style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black,
                    )),
                  ],
                ),
              ],
            ),

            // Availability
            _FilterSection(
              title: '🕒 When',
              isDarkMode: isDarkMode,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    'Now', 'Today', 'Tonight', 'Tomorrow', 'This Week', 'Weekend'
                  ].map((time) => FilterChip(
                    label: Text(time),
                    selected: filter.availability == time,
                    onSelected: (selected) {
                      filterNotifier.state = filter.copyWith(
                        availability: selected ? time : null,
                      );
                    },
                  )).toList(),
                ),
              ],
            ),

            // Date Type
            _FilterSection(
              title: '💫 What',
              isDarkMode: isDarkMode,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    'Coffee/Chat', 'Lunch/Dinner', 'Walk', 'Movie/Event', 'Spontaneous', 'Just Chat'
                  ].map((type) => FilterChip(
                    label: Text(type),
                    selected: filter.dateType == type,
                    onSelected: (selected) {
                      filterNotifier.state = filter.copyWith(
                        dateType: selected ? type : null,
                      );
                    },
                  )).toList(),
                ),
              ],
            ),

            // Vibe
            _FilterSection(
              title: '🌊 Vibe',
              isDarkMode: isDarkMode,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    'Fun', 'Chill', 'Romantic', 'Adventurous', 'Serious', 'Casual'
                  ].map((vibe) => FilterChip(
                    label: Text(vibe),
                    selected: filter.vibe == vibe,
                    onSelected: (selected) {
                      filterNotifier.state = filter.copyWith(
                        vibe: selected ? vibe : null,
                      );
                    },
                  )).toList(),
                ),
              ],
            ),

            // Quick Bio
            _FilterSection(
              title: '💬 Quick Bio',
              isDarkMode: isDarkMode,
              children: [
                TextField(
                  controller: _bioController,
                  maxLength: 60,
                  decoration: InputDecoration(
                    hintText: 'e.g., "Looking for spontaneous coffee chat today!"',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onChanged: (value) {
                    filterNotifier.state = filter.copyWith(quickBio: value);
                  },
                ),
              ],
            ),

            // Safety & Preferences
            _FilterSection(
              title: '⚙️ Preferences',
              isDarkMode: isDarkMode,
              children: [
                Row(
                  children: [
                    Switch(
                      value: filter.publicPlaceOnly,
                      onChanged: (value) {
                        filterNotifier.state = filter.copyWith(publicPlaceOnly: value);
                      },
                    ),
                    Text('Public places only', style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black,
                    )),
                    const Spacer(),
                    Switch(
                      value: filter.verifiedOnly,
                      onChanged: (value) {
                        filterNotifier.state = filter.copyWith(verifiedOnly: value);
                      },
                    ),
                    Text('Verified only', style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black,
                    )),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      filterNotifier.state = FlashConnectFilter();
                      Navigator.of(context).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Reset',
                      style: TextStyle(
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[400],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'Apply',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  final String title;
  final bool isDarkMode;
  final List<Widget> children;

  const _FilterSection({
    required this.title,
    required this.isDarkMode,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          title,
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }
}

class _QuickOptionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickOptionChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.orange.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isDarkMode ? Colors.orange[200] : Colors.orange[800],
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}