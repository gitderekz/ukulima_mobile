// // // lib/core/services/printing_service.dart
// // import 'dart:convert';
// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:printing/printing.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pw;
// //
// // class PrintingService {
// //   static final PrintingService _instance = PrintingService._internal();
// //   factory PrintingService() => _instance;
// //   PrintingService._internal();
// //
// //   Future<void> printReceipt({
// //     required BuildContext context,
// //     required String title,
// //     required Map<String, dynamic> data,
// //     required List<Map<String, dynamic>> items,
// //     required double totalAmount,
// //     String? receiptNumber,
// //     DateTime? date,
// //   }) async {
// //     final pdf = await _generateReceiptPdf(
// //       title: title,
// //       data: data,
// //       items: items,
// //       totalAmount: totalAmount,
// //       receiptNumber: receiptNumber,
// //       date: date,
// //     );
// //
// //     await Printing.layoutPdf(
// //       onLayout: (PdfPageFormat format) async => pdf.save(),
// //     );
// //   }
// //
// //   Future<pw.Document> _generateReceiptPdf({
// //     required String title,
// //     required Map<String, dynamic> data,
// //     required List<Map<String, dynamic>> items,
// //     required double totalAmount,
// //     String? receiptNumber,
// //     DateTime? date,
// //   }) async {
// //     final pdf = pw.Document();
// //     final now = date ?? DateTime.now();
// //
// //     pdf.addPage(
// //       pw.Page(
// //         pageFormat: PdfPageFormat.roll80,
// //         build: (pw.Context context) {
// //           return pw.Column(
// //             crossAxisAlignment: pw.CrossAxisAlignment.start,
// //             children: [
// //               // Header
// //               pw.Center(
// //                 child: pw.Column(
// //                   children: [
// //                     pw.Text(
// //                       'UKULIMA ERP',
// //                       style: pw.TextStyle(
// //                         fontSize: 16,
// //                         fontWeight: pw.FontWeight.bold,
// //                       ),
// //                     ),
// //                     pw.SizedBox(height: 4),
// //                     pw.Text(title, style: const pw.TextStyle(fontSize: 12)),
// //                     if (receiptNumber != null)
// //                       pw.Text('Receipt: $receiptNumber',
// //                           style: const pw.TextStyle(fontSize: 10)),
// //                     pw.Text(
// //                       '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute}',
// //                       style: const pw.TextStyle(fontSize: 10),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               pw.SizedBox(height: 10),
// //               pw.Divider(),
// //               pw.SizedBox(height: 10),
// //
// //               // Customer/Data Info
// //               ...data.entries.map((entry) => pw.Padding(
// //                 padding: const pw.EdgeInsets.symmetric(vertical: 2),
// //                 child: pw.Row(
// //                   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
// //                   children: [
// //                     pw.Text('${entry.key}:',
// //                         style: const pw.TextStyle(fontSize: 10)),
// //                     pw.Text(entry.value.toString(),
// //                         style: pw.TextStyle(
// //                             fontSize: 10,
// //                             fontWeight: pw.FontWeight.bold)),
// //                   ],
// //                 ),
// //               )),
// //
// //               pw.SizedBox(height: 10),
// //               pw.Divider(),
// //               pw.SizedBox(height: 10),
// //
// //               // Items Header
// //               pw.Row(
// //                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   pw.Expanded(
// //                     flex: 3,
// //                     child: pw.Text('Item',
// //                         style: pw.TextStyle(
// //                             fontSize: 10, fontWeight: pw.FontWeight.bold)),
// //                   ),
// //                   pw.Expanded(
// //                     flex: 1,
// //                     child: pw.Text('Qty',
// //                         style: pw.TextStyle(
// //                             fontSize: 10, fontWeight: pw.FontWeight.bold)),
// //                   ),
// //                   pw.Expanded(
// //                     flex: 2,
// //                     child: pw.Text('Amount',
// //                         textAlign: pw.TextAlign.right,
// //                         style: pw.TextStyle(
// //                             fontSize: 10, fontWeight: pw.FontWeight.bold)),
// //                   ),
// //                 ],
// //               ),
// //               pw.Divider(),
// //
// //               // Items
// //               ...items.map((item) => pw.Padding(
// //                 padding: const pw.EdgeInsets.symmetric(vertical: 4),
// //                 child: pw.Row(
// //                   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
// //                   children: [
// //                     pw.Expanded(
// //                       flex: 3,
// //                       child: pw.Text(item['name'].toString(),
// //                           style: const pw.TextStyle(fontSize: 10)),
// //                     ),
// //                     pw.Expanded(
// //                       flex: 1,
// //                       child: pw.Text(item['quantity'].toString(),
// //                           style: const pw.TextStyle(fontSize: 10)),
// //                     ),
// //                     pw.Expanded(
// //                       flex: 2,
// //                       child: pw.Text(
// //                         _formatCurrency(item['amount']),
// //                         textAlign: pw.TextAlign.right,
// //                         style: const pw.TextStyle(fontSize: 10),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               )),
// //
// //               pw.SizedBox(height: 10),
// //               pw.Divider(),
// //               pw.SizedBox(height: 10),
// //
// //               // Total
// //               pw.Row(
// //                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   pw.Text('TOTAL:',
// //                       style: pw.TextStyle(
// //                           fontSize: 12, fontWeight: pw.FontWeight.bold)),
// //                   pw.Text(
// //                     _formatCurrency(totalAmount),
// //                     style: pw.TextStyle(
// //                         fontSize: 14, fontWeight: pw.FontWeight.bold),
// //                   ),
// //                 ],
// //               ),
// //
// //               pw.SizedBox(height: 20),
// //
// //               // Footer
// //               pw.Center(
// //                 child: pw.Column(
// //                   children: [
// //                     pw.Text('Thank you for your business!',
// //                         style: const pw.TextStyle(fontSize: 10)),
// //                     pw.SizedBox(height: 4),
// //                     pw.Text('Powered by Ukulima ERP',
// //                         style: const pw.TextStyle(fontSize: 8)),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //
// //     return pdf;
// //   }
// //
// //   String _formatCurrency(dynamic amount) {
// //     final value = amount is double ? amount : double.tryParse(amount.toString()) ?? 0;
// //     return 'TZS ${value.toStringAsFixed(0)}';
// //   }
// //
// //   // Share PDF
// //   Future<void> shareReceipt({
// //     required String title,
// //     required Map<String, dynamic> data,
// //     required List<Map<String, dynamic>> items,
// //     required double totalAmount,
// //     String? receiptNumber,
// //     DateTime? date,
// //   }) async {
// //     final pdf = await _generateReceiptPdf(
// //       title: title,
// //       data: data,
// //       items: items,
// //       totalAmount: totalAmount,
// //       receiptNumber: receiptNumber,
// //       date: date,
// //     );
// //
// //     await Printing.sharePdf(
// //       bytes: await pdf.save(),
// //       filename: 'receipt_${receiptNumber ?? DateTime.now().millisecondsSinceEpoch}.pdf',
// //     );
// //   }
// // }
// // lib/core/services/printing_service.dart
// import 'package:flutter/material.dart';
// import 'package:printing/printing.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
//
// class PrintingService {
//   static final PrintingService _instance = PrintingService._internal();
//   factory PrintingService() => _instance;
//   PrintingService._internal();
//
//   // Professional A4 Receipt Printing
//   Future<void> printA4Receipt({
//     required String title,
//     required String receiptNumber,
//     required DateTime date,
//     required List<Map<String, String>> headerInfo,
//     required List<String> tableHeaders,
//     required List<List<dynamic>> tableRows,
//     required List<String> totalsLabels,
//     required List<String> totalsValues,
//     required List totalsRow,
//     String? footerNote,
//   }) async {
//     final pdf = pw.Document();
//
//     pdf.addPage(
//       pw.MultiPage(
//         pageFormat: PdfPageFormat.a4,
//         margin: const pw.EdgeInsets.all(40),
//         build: (context) => [
//           // ========== GREEN HEADER BANNER ==========
//           pw.Container(
//             width: double.infinity,
//             padding: const pw.EdgeInsets.symmetric(vertical: 15, horizontal: 20),
//             color: PdfColor.fromHex('#3d8b3d'),
//             child: pw.Column(
//               crossAxisAlignment: pw.CrossAxisAlignment.center,
//               children: [
//                 pw.Text('UKULIMA',
//                     style: pw.TextStyle(
//                         fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
//                 pw.SizedBox(height: 4),
//                 pw.Text(title.toUpperCase(),
//                     style: pw.TextStyle(fontSize: 16, color: PdfColors.white)),
//               ],
//             ),
//           ),
//           pw.SizedBox(height: 20),
//
//           // ========== INFO SECTION ==========
//           pw.Text('Receipt: $receiptNumber',
//               style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
//           pw.Text('Date: ${_formatDate(date)} ${_formatTime(date)}',
//               style: const pw.TextStyle(fontSize: 11)),
//           pw.SizedBox(height: 8),
//           ...headerInfo.map((info) => pw.Padding(
//             padding: const pw.EdgeInsets.symmetric(vertical: 2),
//             child: pw.Row(
//               children: [
//                 pw.SizedBox(
//                     width: 100,
//                     child: pw.Text('${info['label']}:',
//                         style: pw.TextStyle(
//                             fontSize: 11, fontWeight: pw.FontWeight.bold))),
//                 pw.Expanded(
//                     child: pw.Text(info['value'] ?? '',
//                         style: const pw.TextStyle(fontSize: 11))),
//               ],
//             ),
//           )),
//           pw.SizedBox(height: 20),
//
//           // ========== TABLE ==========
//           pw.Table(
//             border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.5),
//             children: [
//               // Header row
//               pw.TableRow(
//                 decoration: const pw.BoxDecoration(color: PdfColors.grey300),
//                 children: tableHeaders
//                     .map((h) => pw.Padding(
//                   padding: const pw.EdgeInsets.all(6),
//                   child: pw.Text(h,
//                       style: pw.TextStyle(
//                           fontSize: 10, fontWeight: pw.FontWeight.bold),
//                       textAlign: pw.TextAlign.center),
//                 ))
//                     .toList(),
//               ),
//               // Data rows
//               ...tableRows.asMap().entries.map((entry) {
//                 final rowIndex = entry.key;
//                 final row = entry.value;
//                 return pw.TableRow(
//                   decoration: rowIndex % 2 == 1
//                       ? const pw.BoxDecoration(color: PdfColors.grey100)
//                       : null,
//                   children: row
//                       .map((cell) => pw.Padding(
//                     padding: const pw.EdgeInsets.all(6),
//                     child: pw.Text(cell.toString(),
//                         style: const pw.TextStyle(fontSize: 10),
//                         textAlign: cell is num
//                             ? pw.TextAlign.right
//                             : pw.TextAlign.left),
//                   ))
//                       .toList(),
//                 );
//               }),
//               // Totals row
//               pw.TableRow(
//                 decoration: const pw.BoxDecoration(color: PdfColors.grey300),
//                 children: List.generate(tableHeaders.length, (i) {
//                   if (i == 0) {
//                     return pw.Padding(
//                       padding: const pw.EdgeInsets.all(6),
//                       child: pw.Text('TOTALS',
//                           style: pw.TextStyle(
//                               fontSize: 10, fontWeight: pw.FontWeight.bold)),
//                     );
//                   }
//                   if(i==4){
//                     return pw.Padding(
//                       padding: const pw.EdgeInsets.all(6),
//                       child: pw.Text('${totalsRow[0]}',
//                           style: pw.TextStyle(
//                               fontSize: 10, fontWeight: pw.FontWeight.bold)),
//                     );
//                   }
//                   if(i==6){
//                     return pw.Padding(
//                       padding: const pw.EdgeInsets.all(6),
//                       child: pw.Text('${totalsRow[1]}',
//                           style: pw.TextStyle(
//                               fontSize: 10, fontWeight: pw.FontWeight.bold)),
//                     );
//                   }
//                   return pw.Padding(
//                     padding: const pw.EdgeInsets.all(6),
//                     child: pw.Text('', style: const pw.TextStyle(fontSize: 10)),
//                   );
//                 }),
//               ),
//             ],
//           ),
//           pw.SizedBox(height: 20),
//
//           // ========== SUMMARY BOX ==========
//           pw.Align(
//             alignment: pw.Alignment.centerRight,
//             child: pw.Container(
//               width: 250,
//               padding: const pw.EdgeInsets.all(12),
//               decoration: pw.BoxDecoration(
//                 color: PdfColors.grey200,
//                 border: pw.Border.all(color: PdfColors.grey400),
//               ),
//               child: pw.Column(
//                 crossAxisAlignment: pw.CrossAxisAlignment.start,
//                 children: [
//                   ...List.generate(totalsLabels.length, (index) {
//                     final isLast = index == totalsLabels.length - 1;
//                     final label = totalsLabels[index];
//                     final value = totalsValues[index];
//                     return pw.Row(
//                       mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                       children: [
//                         pw.Text(label,
//                             style: pw.TextStyle(
//                                 fontSize: isLast ? 14 : 11,
//                                 fontWeight:
//                                 isLast ? pw.FontWeight.bold : null)),
//                         pw.Text(value,
//                             style: pw.TextStyle(
//                                 fontSize: isLast ? 14 : 11,
//                                 fontWeight:
//                                 isLast ? pw.FontWeight.bold : null)),
//                       ],
//                     );
//                   }),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//
//     await Printing.layoutPdf(onLayout: (format) async => pdf.save());
//   }
//
//   // For thermal printers (continuous roll)
//   Future<void> printThermalReceipt({
//     required String title,
//     required String receiptNumber,
//     required DateTime date,
//     required List<Map<String, String>> headerInfo,
//     required List<Map<String, String>> items,
//     required String totalLabel,
//     required String totalValue,
//   }) async {
//     final pdf = pw.Document();
//
//     pdf.addPage(
//       pw.Page(
//         pageFormat: PdfPageFormat.roll80,
//         build: (context) => pw.Column(
//           crossAxisAlignment: pw.CrossAxisAlignment.start,
//           children: [
//             pw.Center(
//               child: pw.Text('UKULIMA ERP',
//                   style: pw.TextStyle(
//                       fontSize: 14, fontWeight: pw.FontWeight.bold)),
//             ),
//             pw.Center(child: pw.Text(title, style: const pw.TextStyle(fontSize: 12))),
//             pw.Center(
//                 child: pw.Text('Receipt: $receiptNumber',
//                     style: const pw.TextStyle(fontSize: 10))),
//             pw.Center(
//                 child: pw.Text(_formatDate(date),
//                     style: const pw.TextStyle(fontSize: 10))),
//             pw.SizedBox(height: 8),
//             pw.Divider(),
//             ...headerInfo.map((info) => pw.Row(
//               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//               children: [
//                 pw.Text('${info['label']}:', style: const pw.TextStyle(fontSize: 10)),
//                 pw.Text(info['value'] ?? '', style: const pw.TextStyle(fontSize: 10)),
//               ],
//             )),
//             pw.Divider(),
//             ...items.map((item) => pw.Padding(
//               padding: const pw.EdgeInsets.symmetric(vertical: 2),
//               child: pw.Column(
//                 crossAxisAlignment: pw.CrossAxisAlignment.start,
//                 children: [
//                   pw.Text(item['name'] ?? '',
//                       style: pw.TextStyle(
//                           fontSize: 10, fontWeight: pw.FontWeight.bold)),
//                   if (item['detail'] != null)
//                     pw.Text(item['detail']!,
//                         style: const pw.TextStyle(fontSize: 8)),
//                   pw.Row(
//                     mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//                     children: [
//                       pw.Text(item['quantity'] ?? '',
//                           style: const pw.TextStyle(fontSize: 10)),
//                       pw.Text(item['amount'] ?? '',
//                           style: pw.TextStyle(
//                               fontSize: 10, fontWeight: pw.FontWeight.bold)),
//                     ],
//                   ),
//                 ],
//               ),
//             )),
//             pw.Divider(),
//             pw.Row(
//               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//               children: [
//                 pw.Text(totalLabel,
//                     style: pw.TextStyle(
//                         fontSize: 12, fontWeight: pw.FontWeight.bold)),
//                 pw.Text(totalValue,
//                     style: pw.TextStyle(
//                         fontSize: 14, fontWeight: pw.FontWeight.bold)),
//               ],
//             ),
//             pw.SizedBox(height: 16),
//             pw.Center(
//                 child: pw.Text('Thank you for your business!',
//                     style: const pw.TextStyle(fontSize: 10))),
//           ],
//         ),
//       ),
//     );
//
//     await Printing.layoutPdf(onLayout: (format) async => pdf.save());
//   }
//
//   String _formatDate(DateTime date) {
//     return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
//   }
//
//   String _formatTime(DateTime date) {
//     return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
//   }
// }

// lib/core/services/printing_service.dart
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PrintingService {
  static final PrintingService _instance = PrintingService._internal();
  factory PrintingService() => _instance;
  PrintingService._internal();

  // Professional A4 Receipt Printing
  Future<void> printA4Receipt({
    required String title,
    required String receiptNumber,
    required DateTime date,
    required List<Map<String, String>> headerInfo, // 🔥 Kept as List<Map>
    required List<String> tableHeaders,
    required List<List<dynamic>> tableRows,
    required List<String> totalsLabels,
    required List<String> totalsValues,
    List<dynamic>? totalsRow,
    String? footerNote,
  }) async {
    final pdf = pw.Document();

    // 🔥 Split headerInfo into left and right columns
    final midPoint = (headerInfo.length / 2).ceil();
    final leftHeaders = headerInfo.sublist(0, midPoint);
    final rightHeaders = headerInfo.sublist(midPoint);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          // ========== GREEN HEADER BANNER ==========
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(vertical: 15, horizontal: 20),
            color: PdfColor.fromHex('#3d8b3d'),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text('UKULIMA',
                    style: pw.TextStyle(
                        fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                pw.SizedBox(height: 4),
                pw.Text(title.toUpperCase(),
                    style: pw.TextStyle(fontSize: 16, color: PdfColors.white)),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // ========== RECEIPT INFO LINE ==========
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Receipt: $receiptNumber',
                  style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
              pw.Text('Date: ${_formatDate(date)} ${_formatTime(date)}',
                  style: const pw.TextStyle(fontSize: 11)),
            ],
          ),
          pw.Divider(),
          pw.SizedBox(height: 12),

          // ========== TWO-COLUMN INFO SECTION ==========
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // 🔥 LEFT COLUMN
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: leftHeaders.map((info) {
                    return pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 2),
                      child: pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.SizedBox(
                            width: 100,
                            child: pw.Text(
                              '${info['label']}:',
                              style: pw.TextStyle(
                                fontSize: 11,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                          pw.Expanded(
                            child: pw.Text(
                              info['value'] ?? '',
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              pw.SizedBox(width: 40),
              // 🔥 RIGHT COLUMN
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: rightHeaders.map((info) {
                    return pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 2),
                      child: pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.SizedBox(
                            width: 100,
                            child: pw.Text(
                              '${info['label']}:',
                              style: pw.TextStyle(
                                fontSize: 11,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                          pw.Expanded(
                            child: pw.Text(
                              info['value'] ?? '',
                              style: const pw.TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),

          // ========== TABLE ==========
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.5),
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: tableHeaders
                    .map((h) => pw.Padding(
                  padding: const pw.EdgeInsets.all(6),
                  child: pw.Text(h,
                      style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                      textAlign: pw.TextAlign.center),
                ))
                    .toList(),
              ),
              // Data rows
              ...tableRows.asMap().entries.map((entry) {
                final rowIndex = entry.key;
                final row = entry.value;
                return pw.TableRow(
                  decoration: rowIndex % 2 == 1
                      ? const pw.BoxDecoration(color: PdfColors.grey100)
                      : null,
                  children: row
                      .map((cell) => pw.Padding(
                    padding: const pw.EdgeInsets.all(6),
                    child: pw.Text(cell.toString(),
                        style: const pw.TextStyle(fontSize: 10),
                        textAlign: cell is num ? pw.TextAlign.right : pw.TextAlign.left),
                  ))
                      .toList(),
                );
              }),
              // Totals row
              if (totalsRow != null)
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  children: List.generate(tableHeaders.length, (i) {
                    if (i == 0) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('TOTALS',
                            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      );
                    }
                    if (totalsRow.length > 0 && i == tableHeaders.length - 3) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('${totalsRow[0] ?? ''}',
                            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                            textAlign: pw.TextAlign.right),
                      );
                    }
                    if (totalsRow.length > 1 && i == tableHeaders.length - 1) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text('${totalsRow[1] ?? ''}',
                            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                            textAlign: pw.TextAlign.right),
                      );
                    }
                    return pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text('', style: const pw.TextStyle(fontSize: 10)),
                    );
                  }),
                ),
            ],
          ),
          pw.SizedBox(height: 20),

          // ========== SUMMARY BOX (Right-aligned) ==========
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 250,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey200,
                border: pw.Border.all(color: PdfColors.grey400),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  ...List.generate(totalsLabels.length, (index) {
                    final isLast = index == totalsLabels.length - 1;
                    final label = totalsLabels[index];
                    final value = totalsValues.length > index ? totalsValues[index] : '';
                    return pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 2),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(label,
                              style: pw.TextStyle(
                                  fontSize: isLast ? 14 : 11,
                                  fontWeight: isLast ? pw.FontWeight.bold : null)),
                          pw.Text(value,
                              style: pw.TextStyle(
                                  fontSize: isLast ? 14 : 11,
                                  fontWeight: isLast ? pw.FontWeight.bold : null)),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // ========== FOOTER ==========
          if (footerNote != null) ...[
            pw.SizedBox(height: 20),
            pw.Center(
              child: pw.Text(footerNote, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
            ),
          ],
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // For thermal printers (continuous roll)
  Future<void> printThermalReceipt({
    required String title,
    required String receiptNumber,
    required DateTime date,
    required List<Map<String, String>> headerInfo,
    required List<Map<String, String>> items,
    required String totalLabel,
    required String totalValue,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Text('UKULIMA ERP',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            ),
            pw.Center(child: pw.Text(title, style: const pw.TextStyle(fontSize: 12))),
            pw.Center(child: pw.Text('Receipt: $receiptNumber', style: const pw.TextStyle(fontSize: 10))),
            pw.Center(child: pw.Text(_formatDate(date), style: const pw.TextStyle(fontSize: 10))),
            pw.SizedBox(height: 8),
            pw.Divider(),
            ...headerInfo.map((info) => pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('${info['label']}:', style: const pw.TextStyle(fontSize: 10)),
                pw.Text(info['value'] ?? '', style: const pw.TextStyle(fontSize: 10)),
              ],
            )),
            pw.Divider(),
            ...items.map((item) => pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 2),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(item['name'] ?? '',
                      style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  if (item['detail'] != null)
                    pw.Text(item['detail']!, style: const pw.TextStyle(fontSize: 8)),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(item['quantity'] ?? '', style: const pw.TextStyle(fontSize: 10)),
                      pw.Text(item['amount'] ?? '',
                          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            )),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(totalLabel,
                    style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                pw.Text(totalValue,
                    style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              ],
            ),
            pw.SizedBox(height: 16),
            pw.Center(child: pw.Text('Thank you for your business!', style: const pw.TextStyle(fontSize: 10))),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}