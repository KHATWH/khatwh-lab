class Product {
  const Product(this.name, this.price, this.photoUrl);

  final String name;
  final int price;

  /// The photo the seller uploaded, straight from the phone camera.
  final String photoUrl;
}
