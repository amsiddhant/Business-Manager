import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:web/web.dart' as web;

import '../../core/enums.dart';
import '../../models/order.dart';
import '../../services/invoice_service.dart';
import '../../services/order_invoice_service.dart';
import '../../state/data_controller.dart';
import '../../widgets/common/confirm_dialog.dart';

/// Builds the invoice for [order] from the loaded business / customer data and
/// opens a preview dialog where the user can review it, then Save as PDF or
/// Print.
Future<void> generateOrderInvoice(BuildContext context, Order order) async {
  final data = context.read<DataController>();
  final business = data.businessById(order.businessId);
  final customer = order.customerReference.isEmpty
      ? null
      : data.customerById(order.customerReference);
  try {
    Uint8List? sig;
    try {
      sig = (await rootBundle.load('assets/images/signature.png'))
          .buffer
          .asUint8List();
    } catch (_) {}
    final bytes = await const OrderInvoiceService().buildPdfBytes(
      order: order,
      business: business,
      customer: customer,
      kind: data.productById(order.productId)?.kind ?? ProductKind.goods,
      signatureBytes: sig,
    );
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _InvoicePreviewDialog(
        bytes: bytes,
        filename: OrderInvoiceService.filenameFor(order),
        title: 'Invoice ${OrderInvoiceService.invoiceNumber(order)}',
      ),
    );
  } catch (e) {
    if (context.mounted) showErrorSnack(context, e);
  }
}

class _InvoicePreviewDialog extends StatelessWidget {
  const _InvoicePreviewDialog({
    required this.bytes,
    required this.filename,
    required this.title,
  });

  final Uint8List bytes;
  final String filename;
  final String title;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: size.width < 900 ? size.width : 900,
        height: size.height * 0.9,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(title,
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      const InvoiceService().download(bytes, filename);
                      showSuccessSnack(context, '$filename downloaded');
                    },
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: const Text('Save as PDF'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => Printing.layoutPdf(
                      name: filename,
                      onLayout: (_) async => bytes,
                    ),
                    icon: const Icon(Icons.print_outlined, size: 18),
                    label: const Text('Print'),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _PdfFrame(bytes: bytes),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows [bytes] in the browser's built-in PDF viewer (an iframe on a blob
/// URL), so no script has to be downloaded to render the preview.
class _PdfFrame extends StatefulWidget {
  const _PdfFrame({required this.bytes});

  final Uint8List bytes;

  @override
  State<_PdfFrame> createState() => _PdfFrameState();
}

class _PdfFrameState extends State<_PdfFrame> {
  late final String _url = web.URL.createObjectURL(
    web.Blob(
      [widget.bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'application/pdf'),
    ),
  );

  @override
  void dispose() {
    web.URL.revokeObjectURL(_url);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView.fromTagName(
      tagName: 'iframe',
      onElementCreated: (element) {
        (element as web.HTMLIFrameElement)
          ..src = _url
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%';
      },
    );
  }
}
