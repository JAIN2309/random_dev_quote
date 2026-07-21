import 'package:flutter_test/flutter_test.dart';
import 'package:random_dev_quote_app/models/quote.dart';

void main() {
  group('Quote Model Tests', () {
    test('Quote parsing from JSON should succeed', () {
      final jsonMap = {
        'id': 42,
        'quote': 'Test Quote',
        'author': 'Test Author',
        'category': 'Test Category',
      };

      final quote = Quote.fromJson(jsonMap);

      expect(quote.id, 42);
      expect(quote.quote, 'Test Quote');
      expect(quote.author, 'Test Author');
      expect(quote.category, 'Test Category');
    });

    test('Quote serialization to JSON should succeed', () {
      final quote = Quote(
        id: 99,
        quote: 'Hello World',
        author: 'Coder',
        category: 'Logic',
      );

      final jsonMap = quote.toJson();

      expect(jsonMap['id'], 99);
      expect(jsonMap['quote'], 'Hello World');
      expect(jsonMap['author'], 'Coder');
      expect(jsonMap['category'], 'Logic');
    });
  });
}
