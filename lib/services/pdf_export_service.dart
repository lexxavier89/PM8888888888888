import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../models/wallet.dart';
import '../models/transaction.dart' as model;
import '../models/budget.dart';

class PdfExportService {
  static Future<File?> generatePdfReport({
    required User user,
    required List<Wallet> wallets,
    required List<model.Transaction> transactions,
    required List<Budget> budgets,
  }) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('MMM dd, yyyy');
    
    // Use PHP instead of peso symbol for better compatibility
    String formatCurrency(double amount) {
      return 'PHP ${amount.toStringAsFixed(2).replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      )}';
    }

    // Calculate totals
    final totalBalance = wallets.fold<double>(0, (sum, w) => sum + w.balance);
    final totalIncome = transactions
        .where((t) => t.type == 'Income')
        .fold<double>(0, (sum, t) => sum + t.amount);
    final totalExpense = transactions
        .where((t) => t.type == 'Expense')
        .fold<double>(0, (sum, t) => sum + t.amount);

    // Page 1: Overview
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                decoration: pw.BoxDecoration(
                  gradient: pw.LinearGradient(
                    colors: [
                      PdfColor.fromHex('#2D6F5E'),
                      PdfColor.fromHex('#4A9B8E'),
                    ],
                  ),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Financial Report',
                          style: pw.TextStyle(
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          dateFormat.format(DateTime.now()),
                          style: pw.TextStyle(
                            fontSize: 11,
                            color: PdfColors.white.shade(0.7),
                          ),
                        ),
                      ],
                    ),
                    pw.Text(
                      'Stash',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 30),

              // User Info
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColor.fromHex('#E5E7EB')),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Account Holder',
                      style: pw.TextStyle(
                        fontSize: 11,
                        color: PdfColor.fromHex('#6B7280'),
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      user.fullName,
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      user.email,
                      style: const pw.TextStyle(
                        fontSize: 11,
                        color: PdfColors.grey700,
                      ),
                    ),
                    if (user.phoneNumber != null) ...[
                      pw.SizedBox(height: 4),
                      pw.Text(
                        user.phoneNumber!,
                        style: const pw.TextStyle(
                          fontSize: 11,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              pw.SizedBox(height: 30),

              // Financial Summary
              pw.Text(
                'Summary',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#111827'),
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Row(
                children: [
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(16),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('#F3F4F6'),
                        border: pw.Border.all(color: PdfColor.fromHex('#D1D5DB')),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Total Balance',
                            style: pw.TextStyle(
                              fontSize: 10,
                              color: PdfColor.fromHex('#6B7280'),
                            ),
                          ),
                          pw.SizedBox(height: 6),
                          pw.Text(
                            formatCurrency(totalBalance),
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColor.fromHex('#111827'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(16),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('#F3F4F6'),
                        border: pw.Border.all(color: PdfColor.fromHex('#D1D5DB')),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Income',
                            style: pw.TextStyle(
                              fontSize: 10,
                              color: PdfColor.fromHex('#6B7280'),
                            ),
                          ),
                          pw.SizedBox(height: 6),
                          pw.Text(
                            formatCurrency(totalIncome),
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColor.fromHex('#059669'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(16),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('#F3F4F6'),
                        border: pw.Border.all(color: PdfColor.fromHex('#D1D5DB')),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Expenses',
                            style: pw.TextStyle(
                              fontSize: 10,
                              color: PdfColor.fromHex('#6B7280'),
                            ),
                          ),
                          pw.SizedBox(height: 6),
                          pw.Text(
                            formatCurrency(totalExpense),
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColor.fromHex('#DC2626'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 30),

              // Statistics
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Wallets', wallets.length),
                  _buildStatItem('Transactions', transactions.length),
                  _buildStatItem('Active Budgets', budgets.length),
                ],
              ),
            ],
          );
        },
      ),
    );

    // Page 2: Wallets
    if (wallets.isNotEmpty) {
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Wallets',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#111827'),
                  ),
                ),
                pw.SizedBox(height: 16),
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColor.fromHex('#E5E7EB')),
                  children: [
                    pw.TableRow(
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('#F9FAFB'),
                      ),
                      children: [
                        _buildTableHeader('Wallet Name'),
                        _buildTableHeader('Type'),
                        _buildTableHeader('Balance'),
                      ],
                    ),
                    ...wallets.map((wallet) {
                      return pw.TableRow(
                        children: [
                          _buildTableCell(wallet.name),
                          _buildTableCell(wallet.type),
                          _buildTableCell(formatCurrency(wallet.balance)),
                        ],
                      );
                    }),
                  ],
                ),
              ],
            );
          },
        ),
      );
    }

    // Page 3: Transactions
    if (transactions.isNotEmpty) {
      final sortedTransactions = List<model.Transaction>.from(transactions)
        ..sort((a, b) => b.date.compareTo(a.date));

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return [
              pw.Text(
                'Transaction History',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#111827'),
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColor.fromHex('#E5E7EB')),
                columnWidths: {
                  0: const pw.FixedColumnWidth(70),
                  1: const pw.FixedColumnWidth(60),
                  2: const pw.FixedColumnWidth(80),
                  3: const pw.FixedColumnWidth(100),
                  4: const pw.FlexColumnWidth(),
                },
                children: [
                  pw.TableRow(
                    decoration: pw.BoxDecoration(
                      color: PdfColor.fromHex('#F9FAFB'),
                    ),
                    children: [
                      _buildTableHeader('Date'),
                      _buildTableHeader('Type'),
                      _buildTableHeader('Category'),
                      _buildTableHeader('Amount'),
                      _buildTableHeader('Note'),
                    ],
                  ),
                  ...sortedTransactions.map((txn) {
                    return pw.TableRow(
                      children: [
                        _buildTableCell(dateFormat.format(txn.date)),
                        _buildTableCell(txn.type),
                        _buildTableCell(txn.category),
                        _buildTableCell(formatCurrency(txn.amount)),
                        _buildTableCell(txn.description.isEmpty ? '-' : txn.description),
                      ],
                    );
                  }),
                ],
              ),
            ];
          },
        ),
      );
    }

    // Page 4: Budgets
    if (budgets.isNotEmpty) {
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Budget Overview',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#111827'),
                  ),
                ),
                pw.SizedBox(height: 16),
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColor.fromHex('#E5E7EB')),
                  children: [
                    pw.TableRow(
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('#F9FAFB'),
                      ),
                      children: [
                        _buildTableHeader('Category'),
                        _buildTableHeader('Period'),
                        _buildTableHeader('Limit'),
                        _buildTableHeader('Spent'),
                        _buildTableHeader('Remaining'),
                      ],
                    ),
                    ...budgets.map((budget) {
                      final remaining = budget.limit - budget.spent;
                      return pw.TableRow(
                        children: [
                          _buildTableCell(budget.category),
                          _buildTableCell(budget.period),
                          _buildTableCell(formatCurrency(budget.limit)),
                          _buildTableCell(formatCurrency(budget.spent)),
                          _buildTableCell(formatCurrency(remaining)),
                        ],
                      );
                    }),
                  ],
                ),
              ],
            );
          },
        ),
      );
    }

    // Save PDF
    try {
      final pdfBytes = await pdf.save();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'Stash_Report_$timestamp.pdf';
      
      Directory? downloadsDir;
      
      if (Platform.isAndroid) {
        final isEmulator = Platform.environment['ANDROID_EMU'] != null ||
            Platform.environment['FLUTTER_TEST'] != null;
        
        if (isEmulator) {
          try {
            final windowsDownloads = Directory('C:\\Users\\PC\\Downloads');
            if (await windowsDownloads.exists()) {
              downloadsDir = windowsDownloads;
            } else {
              downloadsDir = Directory('/storage/emulated/0/Download');
              if (!await downloadsDir.exists()) {
                downloadsDir = Directory('/storage/emulated/0/Downloads');
              }
            }
          } catch (e) {
            downloadsDir = Directory('/storage/emulated/0/Download');
            if (!await downloadsDir.exists()) {
              downloadsDir = Directory('/storage/emulated/0/Downloads');
            }
          }
        } else {
          downloadsDir = Directory('/storage/emulated/0/Download');
          if (!await downloadsDir.exists()) {
            downloadsDir = Directory('/storage/emulated/0/Downloads');
          }
        }
      } else {
        downloadsDir = await getApplicationDocumentsDirectory();
      }
      
      final file = File('${downloadsDir.path}/$fileName');
      await file.writeAsBytes(pdfBytes);
      
      return file;
    } catch (e) {
      return null;
    }
  }

  static pw.Widget _buildStatItem(String label, int value) {
    return pw.Column(
      children: [
        pw.Text(
          value.toString(),
          style: pw.TextStyle(
            fontSize: 28,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromHex('#2D6F5E'),
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 10,
            color: PdfColor.fromHex('#6B7280'),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTableHeader(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
          color: PdfColor.fromHex('#374151'),
        ),
      ),
    );
  }

  static pw.Widget _buildTableCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          color: PdfColor.fromHex('#111827'),
        ),
      ),
    );
  }
}

