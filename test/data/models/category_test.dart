import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/data/models/category.dart';

void main() {
  test('parses the api_category.php response', () {
    final body = {
      'trivia_categories': [
        {'id': 9, 'name': 'General Knowledge'},
        {'id': 10, 'name': 'Entertainment: Books'},
      ],
    };
    final list = Category.listFromJson(body);
    expect(list, [
      const Category(id: 9, name: 'General Knowledge'),
      const Category(id: 10, name: 'Entertainment: Books'),
    ]);
  });

  test('toMap / fromMap round-trip', () {
    const c = Category(id: 9, name: 'General Knowledge');
    expect(Category.fromMap(c.toMap()), c);
  });
}