import 'package:flutter_test/flutter_test.dart';
import 'package:lembar/models/book_model.dart';
import 'package:lembar/models/cart_model.dart';
import 'package:lembar/models/order_model.dart';

void main() {
  test('BookModel membaca JSON OpenAPI snake_case dengan benar', () {
    final buku = BookModel.fromJson({
      'id': 54,
      'title': 'Kota di Balik Awan',
      'author': 'Dira Maheswari',
      'category': 'novel',
      'genre_id': 2,
      'genre': 'Fantasy',
      'synopsis': 'Kisah kota di balik awan.',
      'price': '75000.00',
      'stock': 3,
      'cover_url': 'https://placehold.co/400x600/5B2A86/FFFFFF.png?text=Kota+di+Balik+Awan',
    });

    expect(buku.id, 54);
    expect(buku.title, 'Kota di Balik Awan');
    expect(buku.price, 75000);
    expect(buku.genreId, 2);
    expect(buku.genre, 'Fantasy');
    expect(buku.category, 'novel');
    expect(buku.coverUrl, isNotNull);
    expect(buku.habis, false);
  });

  test('CartModel membaca JSON OpenAPI /api/cart dengan objek merchandise', () {
    final cart = CartModel.fromJson({
      'items': [
        {
          'item_id': 1,
          'book_id': 54,
          'quantity': 3,
          'title': 'Kota di Balik Awan',
          'author': 'Dira Maheswari',
          'category': 'novel',
          'genre_id': 2,
          'genre': 'Fantasy',
          'price': '75000.00',
          'stock': 3,
          'cover_url': null,
        }
      ],
      'total_quantity': 3,
      'total_price': '225000.00',
      'merchandise': {
        'id': 1,
        'min_quantity': 3,
        'merch_name': 'Bookmark',
      },
    });

    expect(cart.items.length, 1);
    expect(cart.items.first.id, 1);
    expect(cart.items.first.book.id, 54);
    expect(cart.items.first.book.price, 75000);
    expect(cart.totalQuantity, 3);
    expect(cart.totalPrice, 225000);
    expect(cart.merchName, 'Bookmark');
  });

  test('OrderModel membaca JSON OpenAPI /api/checkout dan /api/orders', () {
    final order = OrderModel.fromJson({
      'id': 14,
      'total_price': '225000.00',
      'total_quantity': 3,
      'merch_name': 'Bookmark',
      'created_at': '2026-12-14T14:23:55.000Z',
      'items': [
        {
          'book_id': 54,
          'book_title': 'Kota di Balik Awan',
          'price': '75000.00',
          'quantity': 3,
        }
      ],
    });

    expect(order.id, 14);
    expect(order.totalPrice, 225000);
    expect(order.totalQuantity, 3);
    expect(order.merchName, 'Bookmark');
    expect(order.items.single.title, 'Kota di Balik Awan');
  });
}
