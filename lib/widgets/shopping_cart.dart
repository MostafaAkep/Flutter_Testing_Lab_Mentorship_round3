import 'package:flutter/material.dart';
import 'package:flutter_testing_lab/cart_manager_model.dart';

/// A stateful widget that represents a shopping cart.
/// It can add, remove, and update cart items dynamically using setState.
class ShoppingCart extends StatefulWidget {
  const ShoppingCart({super.key, required this.cart});
  final CartManager cart;

  @override
  State<ShoppingCart> createState() => _ShoppingCartState();
}

class _ShoppingCartState extends State<ShoppingCart> {
  /// Helper method to safely rebuild the UI after any change
  void _updateUI(VoidCallback action) {
    setState(action);
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.cart.items;

    return Column(
      children: [
        /// Buttons to simulate adding items to the cart
        Wrap(
          spacing: 8,
          children: [
            ElevatedButton(
              onPressed: () => _updateUI(
                () => widget.cart.addItem(
                  '1',
                  'Apple iPhone',
                  999.99,
                  discount: 0.1,
                ),
              ),
              child: const Text('Add iPhone'),
            ),
            ElevatedButton(
              onPressed: () => _updateUI(
                () => widget.cart.addItem(
                  '2',
                  'Samsung Galaxy',
                  899.99,
                  discount: 0.15,
                ),
              ),
              child: const Text('Add Galaxy'),
            ),
            ElevatedButton(
              onPressed: () => _updateUI(
                () => widget.cart.addItem('3', 'iPad Pro', 1099.99),
              ),
              child: const Text('Add iPad'),
            ),
            ElevatedButton(
              onPressed: () => _updateUI(
                () => widget.cart.addItem(
                  '1',
                  'Apple iPhone',
                  999.99,
                  discount: 0.1,
                ),
              ),
              child: const Text('Add iPhone Again'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        /// Summary box showing totals and clear button
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Total items + clear cart button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total Items: ${widget.cart.totalItems}'),
                  ElevatedButton(
                    onPressed: () => _updateUI(widget.cart.clearCart),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text('Clear Cart'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              /// Subtotal and discount display
              Text(
                'Subtotal: \$${widget.cart.subtotal.toStringAsFixed(2)}',
              ),
              Text(
                'Total Discount: \$${widget.cart.totalDiscount.toStringAsFixed(2)}',
              ),
              const Divider(),

              /// Final total amount
              Text(
                'Total Amount: \$${widget.cart.totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        /// If no items are in the cart, show empty message
        items.isEmpty
            ? const Center(child: Text('Cart is empty'))
            /// Otherwise, list all cart items
            : ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final itemTotal = item.price * item.quantity;

                  return Card(
                    child: ListTile(
                      title: Text(item.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price: \$${item.price.toStringAsFixed(2)} each',
                          ),
                          if (item.discount > 0)
                            Text(
                              'Discount: ${(item.discount * 100).toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: Colors.green,
                              ),
                            ),
                          Text(
                            'Item Total: \$${itemTotal.toStringAsFixed(2)}',
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          /// Decrease quantity button
                          IconButton(
                            onPressed: () => _updateUI(
                              () => widget.cart.updateQuantity(
                                item.id,
                                item.quantity - 1,
                              ),
                            ),
                            icon: const Icon(Icons.remove),
                          ),

                          /// Quantity display box
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('${item.quantity}'),
                          ),

                          /// Increase quantity button
                          IconButton(
                            onPressed: () => _updateUI(
                              () => widget.cart.updateQuantity(
                                item.id,
                                item.quantity + 1,
                              ),
                            ),
                            icon: const Icon(Icons.add),
                          ),

                          /// Delete item button
                          IconButton(
                            onPressed: () => _updateUI(
                              () => widget.cart.removeItem(item.id),
                            ),
                            icon: const Icon(Icons.delete),
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ],
    );
  }
}
