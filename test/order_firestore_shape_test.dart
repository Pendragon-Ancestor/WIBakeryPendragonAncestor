import 'package:flutter_test/flutter_test.dart';
import 'package:wib_bakery/core/models/order_model.dart';

void main() {
  test('order Firestore round-trip (web shape)', () {
    final order = OrderModel(
      userId: 0,
      userName: 'Fanduy',
      orderNumber: 'WIB-TEST-1',
      subtotal: 50000,
      discount: 0,
      shippingCost: 10000,
      totalPrice: 60000,
      status: 'pending',
      orderDate: '2026-12-14T10:00:00.000',
      items: const [
        OrderDetailModel(
          orderId: 0,
          productId: 7,
          quantity: 2,
          price: 30000,
          subtotal: 60000,
          productName: 'Brownies Cokelat',
        ),
      ],
    );

    final map = order.toFirestore(
      firebaseUserId: 'uid-test-123',
      paymentMethod: 'cash',
      paymentStatus: 'pending',
    );
    expect(map['userId'], 'uid-test-123');
    expect(map['total_price'], 60000);
    expect(map['payment_method'], 'cash');
    expect((map['status_history'] as List).length, 1);

    final back = OrderModel.fromFirestore('doc-abc', map, items: order.items);
    expect(back.firebaseDocId, 'doc-abc');
    expect(back.orderNumber, 'WIB-TEST-1');
    expect(back.totalPrice, 60000);
    expect(back.items.single.productName, 'Brownies Cokelat');
    expect(back.userName, 'Fanduy');
  });
}
