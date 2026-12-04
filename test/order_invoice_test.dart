import 'package:flutter_test/flutter_test.dart';
import 'package:salesforce_business_manager/core/enums.dart';
import 'package:salesforce_business_manager/core/utils/money.dart';
import 'package:salesforce_business_manager/models/business.dart';
import 'package:salesforce_business_manager/models/order.dart';
import 'package:salesforce_business_manager/services/order_invoice_service.dart';

void main() {
  const order = Order(
    id: 'ORD-000001',
    businessId: 'b',
    productId: 'p',
    productName: 'Keyboard',
    quantity: 2,
    sellingCost: Money(20000),
    gstPercent: 18,
  );

  test('ex-GST selling cost and GST split sum to the inclusive total', () {
    expect(order.sellingCostExGst, const Money(16949));
    expect(order.sellingCostExGst * 2 + order.gstAmount, order.totalRevenue);
    expect(Order.fromMap(order.toMap()).gstPercent, 18);
    expect(order.toMap()['sellingCostExGstMinor'], 16949);
  });

  test('invoice PDF builds', () async {
    final bytes = await const OrderInvoiceService().buildPdfBytes(
      order: order,
      business: const Business(
          id: 'b', name: 'Evora', gstin: '29ABCDE1234F1Z5', address: 'Bangalore'),
      customer: null,
    );
    expect(bytes.length, greaterThan(1000));
  });

  test('invoice PDF builds for both product kinds', () async {
    for (final kind in ProductKind.values) {
      final bytes = await const OrderInvoiceService().buildPdfBytes(
        order: order,
        business: null,
        customer: null,
        kind: kind,
      );
      expect(bytes.length, greaterThan(1000));
    }
  });
}
