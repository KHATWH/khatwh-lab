import 'cart_item.dart';

/// The same cart with one List. find is O(n), and n is the items in one cart.
class Cart {
  final _items = <CartItem>[];

  List<CartItem> get items => List.unmodifiable(_items);

  void add(CartItem item) => _items.add(item);

  void setQuantity(String id, int quantity) {
    final i = _items.indexWhere((item) => item.id == id);
    if (i != -1) _items[i] = CartItem(id, quantity);
  }

  void remove(String id) => _items.removeWhere((item) => item.id == id);

  CartItem? find(String id) => _items.where((item) => item.id == id).firstOrNull;
}
