import 'package:flutter_test/flutter_test.dart';
import 'package:wib_bakery/features/cart/providers/cart_provider.dart';

void main() {
  test('memory cart: add, merge, +/- quantity, delete, clear', () async {
    final cart = CartProvider(useMemory: true);

    await cart.addToCart(
      userId: 0,
      productId: 1,
      price: 10000,
      quantity: 2,
      productName: 'Roti',
    );
    expect(cart.items.length, 1);
    expect(cart.items.single.quantity, 2);
    expect(cart.subtotal, 20000);

    // Produk sama ditambah lagi: gabung, bukan baris baru.
    await cart.addToCart(
        userId: 0, productId: 1, price: 10000, quantity: 1);
    expect(cart.items.length, 1);
    expect(cart.items.single.quantity, 3);

    final id = cart.items.single.cartDetailId!;
    await cart.updateQuantity(id, 4);
    expect(cart.items.single.quantity, 4);

    // Kurang sampai 0 = item hilang (samakan perilaku SQLite lama).
    await cart.updateQuantity(id, 0);
    expect(cart.items, isEmpty);

    await cart.addToCart(
        userId: 0, productId: 2, price: 5000, quantity: 1);
    await cart.removeItem(cart.items.single.cartDetailId!);
    expect(cart.items, isEmpty);

    await cart.addToCart(
        userId: 0, productId: 3, price: 7000, quantity: 1);
    await cart.clearCart();
    expect(cart.items, isEmpty);
    expect(cart.itemCount, 0);
  });
}
