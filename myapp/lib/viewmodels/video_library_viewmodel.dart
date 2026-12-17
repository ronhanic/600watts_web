import 'package:flutter/material.dart';
import '../models/training_video.dart';

class VideoLibraryViewModel extends ChangeNotifier {
  final List<String> sections = [
    'About',
    'ProTrainR',
  ];

  final List<String> categories = [
    'All',
    'Cycling',
    'Running',
  ];

  String _selectedSection = 'ProTrainR';
  String _selectedCategory = 'All';

  String get selectedSection => _selectedSection;
  String get selectedCategory => _selectedCategory;

  final List<TrainingVideo> _videos = const [
    TrainingVideo(
      title: 'Running Training',
      section: 'ProTrainR',
      category: 'Running',
      youtubeId: '679I2tcj4uc',
      url: 'https://www.youtube.com/watch?v=679I2tcj4uc&t=11s',
    ),
  ];

  List<TrainingVideo> get filteredVideos {
    return _videos.where((video) {
      final matchesSection =
          video.section == _selectedSection;

      final matchesCategory =
          _selectedCategory == 'All' ||
          video.category == _selectedCategory;

      return matchesSection && matchesCategory;
    }).toList();
  }

  void selectSection(String section) {
    _selectedSection = section;
    _selectedCategory = 'All';
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}