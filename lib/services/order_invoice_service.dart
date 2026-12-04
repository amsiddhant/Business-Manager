import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/enums.dart';
import '../core/utils/date_utils.dart';
import '../core/utils/money.dart';
import '../models/business.dart';
import '../models/customer.dart';
import '../models/order.dart';
import 'invoice_service.dart';

/// Renders a tax invoice (with GST split) for a single [Order]. Everything is
/// read from the order, its business, product and customer; nothing is typed
/// in at print time. Reuses [InvoiceService.download] for the browser save.
class OrderInvoiceService {
  const OrderInvoiceService();

  static final _purple = PdfColor.fromInt(0xFF582DD3);
  static final _purpleLight = PdfColor.fromInt(0xFFEEE9FB);
  static final _ink = PdfColor.fromInt(0xFF1F2937);
  static final _muted = PdfColor.fromInt(0xFF6B7280);
  static final _line = PdfColor.fromInt(0xFFE6E8F0);
  static final _head = PdfColor.fromInt(0xFFE5E7EF);

  /// "ORD-000001" → "INV-000001".
  static String invoiceNumber(Order o) =>
      'INV-${o.id.replaceFirst(RegExp(r'^ORD-'), '')}';

  static String filenameFor(Order o) => '${invoiceNumber(o)}.pdf';

  Future<void> generateAndDownload({
    required Order order,
    required Business? business,
    required Customer? customer,
    ProductKind kind = ProductKind.goods,
    Uint8List? signatureBytes,
  }) async {
    final bytes = await buildPdfBytes(
        order: order,
        business: business,
        customer: customer,
        kind: kind,
        signatureBytes: signatureBytes);
    const InvoiceService().download(bytes, filenameFor(order));
  }

  Future<Uint8List> buildPdfBytes({
    required Order order,
    required Business? business,
    required Customer? customer,
    ProductKind kind = ProductKind.goods,
    Uint8List? signatureBytes,
  }) async {
    final currency = business?.currency ?? CurrencyCode.inr;
    final fmt = currency == CurrencyCode.inr
        ? NumberFormat.currency(locale: 'en_IN', symbol: 'Rs. ', decimalDigits: 2)
        : NumberFormat.currency(
            locale: 'en_US', symbol: currency.symbol, decimalDigits: 2);
    final num = NumberFormat.decimalPatternDigits(
        locale: currency == CurrencyCode.inr ? 'en_IN' : 'en_US',
        decimalDigits: 2);
    String m(Money v) => fmt.format(v.major);
    String n(Money v) => num.format(v.major);

    final date = order.orderDate ?? DateTime.now();
    final sig = signatureBytes == null ? null : pw.MemoryImage(signatureBytes);

    final subtotal = order.sellingCostExGst * order.quantity;
    final gstLabel = order.gstPercent > 0
        ? 'GST (${_pct(order.gstPercent)}%)'
        : 'GST';

    final b = business;
    final contact = [
      if (b != null && b.email.trim().isNotEmpty) 'Email: ${b.email.trim()}',
      if (b != null && b.phone.trim().isNotEmpty) 'Phone: ${b.phone.trim()}',
    ].join('   |   ');
    final sellerLines = [
      if (b != null && b.address.trim().isNotEmpty) b.address.trim(),
      if (b != null && b.gstin.trim().isNotEmpty) 'GSTIN: ${b.gstin.trim()}',
      if (contact.isNotEmpty) contact,
    ];

    final buyerName = customer?.name.trim().isNotEmpty == true
        ? customer!.name.trim()
        : (order.customerReference.isEmpty ? 'Walk-in customer' : order.customerReference);
    final buyerLines = [
      if (customer != null && customer.location.trim().isNotEmpty)
        customer.location.trim(),
      if (customer != null && customer.email.trim().isNotEmpty)
        'Email: ${customer.email.trim()}',
      if (customer != null && customer.contactNo.trim().isNotEmpty)
        'Phone: ${customer.contactNo.trim()}',
    ];

    final doc = pw.Document(
      title: invoiceNumber(order),
      author: b?.name ?? '',
      subject: 'Invoice for order ${order.id}',
    );

    pw.TextStyle ts(double size,
            {bool bold = false, PdfColor? color}) =>
        pw.TextStyle(
            fontSize: size,
            color: color ?? _ink,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal);

    pw.Widget lines(List<String> l) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (final s in l)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: pw.Text(s, style: ts(9.5)),
              ),
          ],
        );

    pw.Widget metaRow(String k, String v) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 3),
          child: pw.Row(children: [
            pw.SizedBox(width: 80, child: pw.Text(k, style: ts(9.5, bold: true))),
            pw.Text(v, style: ts(9.5)),
          ]),
        );

    pw.Widget cell(String t,
            {bool bold = false,
            pw.Alignment align = pw.Alignment.centerLeft,
            double size = 9.5}) =>
        pw.Container(
          alignment: align,
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: pw.Text(t, style: ts(size, bold: bold)),
        );

    pw.Widget sumRow(String k, String v, {bool strong = false}) => pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: strong
              ? pw.BoxDecoration(
                  color: _purpleLight,
                  borderRadius: pw.BorderRadius.circular(6))
              : pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: _line))),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(k, style: ts(strong ? 11 : 9.5, bold: strong)),
              pw.Text(v, style: ts(strong ? 12 : 9.5, bold: strong)),
            ],
          ),
        );

    final right = pw.Alignment.centerRight;
    final centre = pw.Alignment.center;

    final extraRows = <(String, Money)>[
      if (order.shippingRevenue.isPositive) ('Shipping', order.shippingRevenue),
      if (order.otherRevenue.isPositive) ('Other charges', order.otherRevenue),
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 36),
        build: (_) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(width: 5, height: 36, color: _purple),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(b?.name ?? 'Business', style: ts(22, bold: true)),
                    if (b != null && b.type.trim().isNotEmpty)
                      pw.Text(b.type.trim(), style: ts(10.5)),
                  ],
                ),
              ),
              pw.Text('INVOICE',
                  style: pw.TextStyle(
                      fontSize: 26,
                      fontWeight: pw.FontWeight.bold,
                      color: _ink,
                      letterSpacing: 4)),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: lines(sellerLines)),
              pw.SizedBox(
                width: 210,
                child: pw.Column(children: [
                  metaRow('Invoice No:', invoiceNumber(order)),
                  metaRow('Invoice Date:', AppDate.format(date)),
                  metaRow('Order / Ref No:', order.id),
                ]),
              ),
            ],
          ),
          pw.SizedBox(height: 14),
          pw.Divider(color: _line),
          pw.SizedBox(height: 10),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (final title in ['Bill To', 'Ship To'])
                pw.Expanded(
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.only(right: 16),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(title, style: ts(12, bold: true)),
                        pw.SizedBox(height: 4),
                        pw.Text(buyerName, style: ts(11, bold: true)),
                        pw.SizedBox(height: 3),
                        lines(title == 'Bill To'
                            ? buyerLines
                            : buyerLines.where((l) => !l.startsWith('Email') && !l.startsWith('Phone')).toList()),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: _line),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Table(
              border: pw.TableBorder.symmetric(
                  inside: pw.BorderSide(color: _line)),
              columnWidths: {
                0: const pw.FixedColumnWidth(28),
                1: const pw.FlexColumnWidth(4),
                2: const pw.FixedColumnWidth(40),
                3: const pw.FlexColumnWidth(1.6),
                4: const pw.FlexColumnWidth(1.6),
              },
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: _head),
                  children: [
                    cell('#', bold: true, size: 10),
                    cell('Item / Description', bold: true, size: 10),
                    cell('Qty', bold: true, align: centre, size: 10),
                    cell('Unit Price (excl. GST)', bold: true, align: right, size: 10),
                    cell('Amount', bold: true, align: right, size: 10),
                  ],
                ),
                pw.TableRow(children: [
                  cell('1'),
                  cell(order.productName, bold: true),
                  cell('${order.quantity}', align: centre),
                  cell(n(order.sellingCostExGst), align: right),
                  cell(n(subtotal), align: right),
                ]),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Invoice Summary', style: ts(12, bold: true)),
                    pw.SizedBox(height: 6),
                    metaRow('Order Status:', order.status.label),
                    if (b != null && b.country.trim().isNotEmpty)
                      metaRow('Country:', b.country.trim()),
                  ],
                ),
              ),
              pw.SizedBox(
                width: 240,
                child: pw.Column(children: [
                  sumRow('Subtotal (excl. GST)', m(subtotal)),
                  for (final r in extraRows) sumRow(r.$1, m(r.$2)),
                  if (order.discount.isPositive)
                    sumRow('Discount', '- ${m(order.discount)}'),
                  sumRow(gstLabel, m(order.gstAmount)),
                  pw.SizedBox(height: 4),
                  sumRow('Total Amount', m(order.totalRevenue), strong: true),
                ]),
              ),
            ],
          ),
          if (order.notes.trim().isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text('Notes', style: ts(11, bold: true)),
            pw.SizedBox(height: 3),
            pw.Text(order.notes.trim(), style: ts(9.5, color: _muted)),
          ],
          pw.SizedBox(height: 24),
          pw.Divider(color: _line),
          pw.SizedBox(height: 8),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Terms & Notes', style: ts(11, bold: true)),
                    pw.SizedBox(height: 4),
                    for (final term in _terms(kind, b))
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(bottom: 2.5),
                        child: pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.SizedBox(
                                width: 9,
                                child: pw.Text('-', style: ts(8.5, color: _muted))),
                            pw.Expanded(
                                child: pw.Text(term,
                                    style: ts(8.5, color: _muted))),
                          ],
                        ),
                      ),
                    if (b != null && b.website.trim().isNotEmpty) ...[
                      pw.SizedBox(height: 6),
                      pw.Text(b.website.trim(), style: ts(9, color: _muted)),
                    ],
                  ],
                ),
              ),
              pw.SizedBox(width: 24),
              pw.Column(children: [
                if (sig != null) pw.Image(sig, height: 40),
                pw.Text('Authorized Signatory', style: ts(10)),
                pw.Text(b?.name ?? '', style: ts(10)),
              ]),
            ],
          ),
        ],
      ),
    );
    return doc.save();
  }

  /// Plain-language terms for the invoice, specific to what was sold.
  static List<String> _terms(ProductKind kind, Business? b) {
    final email = b?.email.trim() ?? '';
    final contact = email.isEmpty
        ? 'Please contact us if you have any question about this invoice.'
        : 'If you have any question about this invoice, write to $email.';
    return switch (kind) {
      ProductKind.goods => [
          'Prices include GST. The GST amount is shown separately above.',
          'Please check your parcel when it arrives. If an item is damaged, '
              'missing or not what you ordered, tell us within 48 hours.',
          'Returns and refunds follow our return policy. Items must be '
              'unused and in their original packaging.',
          'Delivery dates are estimates and may change because of the '
              'courier or weather.',
          'The goods belong to the seller until the full payment is received.',
          contact,
          'This is a computer-generated invoice and does not need a '
              'signature.',
        ],
      ProductKind.itService => [
          'Prices include GST. The GST amount is shown separately above.',
          'The work covers only what was agreed with you. Anything extra '
              'will be quoted and charged separately.',
          'We need your content, logins and approvals on time. Delays '
              'caused by missing details can move the delivery date.',
          'Source code, designs and licences become yours only after the '
              'full payment is received.',
          'Domains, hosting and other third-party tools follow their '
              'provider\'s own terms and prices.',
          'Support and maintenance run for the period stated and renew '
              'only when you agree. We may pause the service if payment '
              'is overdue.',
          'Fees for services already started are not refundable.',
          contact,
          'This is a computer-generated invoice and does not need a '
              'signature.',
        ],
    };
  }

  static String _pct(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
