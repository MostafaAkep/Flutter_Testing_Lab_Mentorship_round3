import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_testing_lab/cart_manager_model.dart';

void main() {
  group('CartManager Tests', () {
    late CartManager cart;

    setUp(() {
      // This runs before each test — creates a fresh cart
      cart = CartManager();
    });

    test('Add a new item to the cart', () {
      cart.addItem('1', 'iPhone', 999.99, discount: 0.1);

      expect(cart.items.length, 1);
      expect(cart.items.first.name, 'iPhone');
      expect(cart.items.first.quantity, 1);
      expect(cart.items.first.discount, 0.1);
    });

    test('Add same item twice increases its quantity', () {
      cart.addItem('1', 'iPhone', 999.99);
      cart.addItem('1', 'iPhone', 999.99);

      expect(cart.items.length, 1); // still one item
      expect(cart.items.first.quantity, 2); // but quantity increased
    });

    test('Remove item from the cart', () {
      cart.addItem('1', 'iPhone', 999.99);
      cart.removeItem('1');

      expect(cart.items.isEmpty, true);
    });

    test('Update item quantity', () {
      cart.addItem('1', 'iPhone', 999.99);
      cart.updateQuantity('1', 3);

      expect(cart.items.first.quantity, 3);
    });

    test('Updating quantity to zero removes item', () {
      cart.addItem('1', 'iPhone', 999.99);
      cart.updateQuantity('1', 0);

      expect(cart.items.isEmpty, true);
    });

    test('Clear all items from cart', () {
      cart.addItem('1', 'iPhone', 999.99);
      cart.addItem('2', 'Galaxy', 899.99);
      cart.clearCart();

      expect(cart.items.isEmpty, true);
    });

    test('Calculate subtotal correctly', () {
      cart.addItem('1', 'iPhone', 100.0);
      cart.addItem('2', 'Galaxy', 200.0);
      expect(cart.subtotal, 300.0);
    });

    test('Calculate total discount correctly', () {
      cart.addItem('1', 'iPhone', 100.0, discount: 10.0);
      cart.addItem('2', 'Galaxy', 200.0, discount: 20.0);
      expect(cart.totalDiscount, 30.0);
    });

    test('Calculate total amount (subtotal - discount)', () {
      cart.addItem('1', 'iPhone', 100.0, discount: 10.0);
      cart.addItem('2', 'Galaxy', 200.0, discount: 20.0);

      // subtotal = 300, totalDiscount = 30 → totalAmount = 270
      expect(cart.totalAmount, 270.0);
    });

    test('Calculate total items count', () {
      cart.addItem('1', 'iPhone', 100.0);
      cart.addItem('2', 'Galaxy', 200.0);
      cart.addItem('1', 'iPhone', 100.0);

      // iPhone quantity = 2, Galaxy = 1 → total = 3
      expect(cart.totalItems, 3);
    });
  });
}
