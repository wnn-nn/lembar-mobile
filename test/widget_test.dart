import 'package:flutter_test/flutter_test.dart';
import 'package:lembar/models/book_model.dart';

void main() {
  test('BookModel membaca JSON snake_case dengan benar', () {
    final buku = BookModel.fromJson({
      'id': 1,
      'title': 'Senja di Kota Tua',
      'author': 'Alya Pramesti',
      'price': '68000',
      'stock': 12,
      'genre': {'id': 1, 'name': 'Romance'},
      'cover_url': null,
    });

    expect(buku.title, 'Senja di Kota Tua');
    expect(buku.price, 68000);
    expect(buku.genre, 'Romance');
    expect(buku.coverUrl, isNull);
    expect(buku.habis, false);
  });
}
