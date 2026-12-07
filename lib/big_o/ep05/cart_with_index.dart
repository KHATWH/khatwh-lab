import 'cart_item.dart';

/// A cart that also keeps a Map from id to item, so find is O(1).
/// Every change has to update both, in the same way, every time.
class Cart {
  final _items = <CartItem>[];
  final _byId = <String, CartItem>{};

  List<CartItem> get items => List.unmodifiable(_items);

  void add(CartItem item) {
    _items.add(item);
    _byId[item.id] = item;
  }

  void setQuantity(String id, int quantity) {
    final i = _items.indexWhere((item) => item.id == id);
    if (i == -1) return;
    final updated = CartItem(id, quantity);
    _items[i] = updated;
    _byId[id] = updated;
  }

  void remove(String id) {
    _items.removeWhere((item) => item.id == id);
    _byId.remove(id);
  }

  CartItem? find(String id) => _byId[id];
}
