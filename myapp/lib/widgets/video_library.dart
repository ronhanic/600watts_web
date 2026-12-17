import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/training_video.dart';
import '../viewmodels/video_library_viewmodel.dart';

class VideoLibrary extends StatelessWidget {
  const VideoLibrary({super.key});

  static const Color accentColor = Color(0xFF215E3D);
  static const Color darkColor = Color(0xFF14181C);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VideoLibraryViewModel(),
      child: Consumer<VideoLibraryViewModel>(
        builder: (context, viewModel, child) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 32,
              vertical: 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'VIDEO LIBRARY',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: darkColor,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Explore endurance training, exercise science '
                  'and ProTrainR.',
                  style: TextStyle(
                    fontSize: 17,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 24),

                // Main section buttons.
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: viewModel.sections.map((section) {
                    return _buildSectionButton(
                      title: section,
                      selected:
                          viewModel.selectedSection == section,
                      onPressed: () {
                        viewModel.selectSection(section);
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // Category buttons.
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: viewModel.categories.map((category) {
                    final selected =
                        viewModel.selectedCategory == category;

                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: accentColor,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected
                            ? Colors.white
                            : darkColor,
                        fontWeight: FontWeight.w600,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      onSelected: (_) {
                        viewModel.selectCategory(category);
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 30),

                // Videos.
                if (viewModel.filteredVideos.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Text(
                      'Videos coming soon.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
                    ),
                  )
                else
                  Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    children: viewModel.filteredVideos
                        .map((video) => _buildVideoCard(
                              context,
                              video,
                            ))
                        .toList(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionButton({
    required String title,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 160,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              selected ? accentColor : darkColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildVideoCard(
    BuildContext context,
    TrainingVideo video,
  ) {
    return SizedBox(
      width: 340,
      child: Card(
        color: Colors.white,
        elevation: 3,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: () => _openVideo(context, video.url),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      video.thumbnailUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                            return Container(
                            color: darkColor,
                                );
                          },
                    ),

                    Container(
                      color: Colors.black26,
                    ),

                    const Center(
                      child: Icon(
                        Icons.play_circle_fill,
                        color: Colors.white,
                        size: 64,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.category.toUpperCase(),
                      style: const TextStyle(
                        color: accentColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      video.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Row(
                      children: [
                        Icon(
                          Icons.play_arrow,
                          color: accentColor,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Watch Video',
                          style: TextStyle(
                            color: accentColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openVideo(
    BuildContext context,
    String url,
  ) async {
    final opened = await launchUrl(
      Uri.parse(url),
      webOnlyWindowName: '_blank',
    );

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open video.'),
        ),
      );
    }
  }
}