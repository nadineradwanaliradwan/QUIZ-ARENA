import '../models/category.dart';

/// Stand-in until the real list comes from the API (#19). The ids are the
/// real Open Trivia DB ids, so nothing else changes when the API lands.
const List<Category> fakeCategories = [
  Category(id: 9, name: 'General Knowledge'),
  Category(id: 11, name: 'Film'),
  Category(id: 12, name: 'Music'),
  Category(id: 15, name: 'Video Games'),
  Category(id: 17, name: 'Science & Nature'),
  Category(id: 18, name: 'Computers'),
  Category(id: 21, name: 'Sports'),
  Category(id: 22, name: 'Geography'),
  Category(id: 23, name: 'History'),
  Category(id: 27, name: 'Animals'),
];