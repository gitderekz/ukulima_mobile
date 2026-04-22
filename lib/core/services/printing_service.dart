// lib/core/services/printing_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PrintingService {
  static final PrintingService _instance = PrintingService._internal();
  factory PrintingService() => _instance;
  PrintingService._internal();

  Future<void> printReceipt({
    required BuildContext context,
    required String title,
    required Map<String, dynamic> data,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    String? receiptNumber,
    DateTime? date,
  }) async {
    final pdf = await _generateReceiptPdf(
      title: title,
      data: data,
      items: items,
      totalAmount: totalAmount,
      receiptNumber: receiptNumber,
      date: date,
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<pw.Document> _generateReceiptPdf({
    required String title,
    required Map<String, dynamic> data,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    String? receiptNumber,
    DateTime? date,
  }) async {
    final pdf = pw.Document();
    final now = date ?? DateTime.now();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'UKULIMA ERP',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(title, style: const pw.TextStyle(fontSize: 12)),
                    if (receiptNumber != null)
                      pw.Text('Receipt: $receiptNumber',
                          style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(
                      '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 10),

              // Customer/Data Info
              ...data.entries.map((entry) => pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('${entry.key}:',
                        style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(entry.value.toString(),
                        style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              )),

              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 10),

              // Items Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                    flex: 3,
                    child: pw.Text('Item',
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text('Qty',
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text('Amount',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  ),
                ],
              ),
              pw.Divider(),

              // Items
              ...items.map((item) => pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 4),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(item['name'].toString(),
                          style: const pw.TextStyle(fontSize: 10)),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(item['quantity'].toString(),
                          style: const pw.TextStyle(fontSize: 10)),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        _formatCurrency(item['amount']),
                        textAlign: pw.TextAlign.right,
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                ),
              )),

              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 10),

              // Total
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL:',
                      style: pw.TextStyle(
                          fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text(
                    _formatCurrency(totalAmount),
                    style: pw.TextStyle(
                        fontSize: 14, fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),

              pw.SizedBox(height: 20),

              // Footer
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text('Thank you for your business!',
                        style: const pw.TextStyle(fontSize: 10)),
                    pw.SizedBox(height: 4),
                    pw.Text('Powered by Ukulima ERP',
                        style: const pw.TextStyle(fontSize: 8)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  String _formatCurrency(dynamic amount) {
    final value = amount is double ? amount : double.tryParse(amount.toString()) ?? 0;
    return 'TZS ${value.toStringAsFixed(0)}';
  }

  // Share PDF
  Future<void> shareReceipt({
    required String title,
    required Map<String, dynamic> data,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    String? receiptNumber,
    DateTime? date,
  }) async {
    final pdf = await _generateReceiptPdf(
      title: title,
      data: data,
      items: items,
      totalAmount: totalAmount,
      receiptNumber: receiptNumber,
      date: date,
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'receipt_${receiptNumber ?? DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }
}