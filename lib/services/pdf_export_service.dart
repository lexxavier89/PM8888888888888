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
    final currencyFormat = NumberFormat.currency(symbol: '₱', decimalDigits: 2);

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
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#4FB9AF'),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Stash Financial Report',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      'Generated on ${dateFormat.format(DateTime.now())}',
                      style: const pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 30),

              // User Info
              pw.Text(
                'Account Information',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#025043'),
                ),
              ),
              pw.SizedBox(height: 10),
              _buildInfoRow('Name:', user.fullName),
              _buildInfoRow('Email:', user.email),
              if (user.phoneNumber != null) _buildInfoRow('Phone:', user.phoneNumber!),
              pw.SizedBox(height: 30),

              // Financial Summary
              pw.Text(
                'Financial Summary',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#025043'),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _buildSummaryCard('Total Balance', currencyFormat.format(totalBalance), '#4FB9AF'),
                  _buildSummaryCard('Total Income', currencyFormat.format(totalIncome), '#10B981'),
                  _buildSummaryCard('Total Expenses', currencyFormat.format(totalExpense), '#EF4444'),
                ],
              ),
              pw.SizedBox(height: 30),

              // Statistics
              pw.Text(
                'Statistics',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#025043'),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildStatBox('Wallets', wallets.length.toString()),
                  _buildStatBox('Transactions', transactions.length.toString()),
                  _buildStatBox('Budgets', budgets.length.toString()),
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
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Wallets',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#025043'),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Table.fromTextArray(
                  headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                  headerDecoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#4FB9AF'),
                  ),
                  cellAlignment: pw.Alignment.centerLeft,
                  headers: ['Name', 'Type', 'Balance'],
                  data: wallets.map((wallet) {
                    return [
                      wallet.name,
                      wallet.type,
                      currencyFormat.format(wallet.balance),
                    ];
                  }).toList(),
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
          build: (pw.Context context) {
            return [
              pw.Text(
                'Transactions',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#025043'),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                  fontSize: 10,
                ),
                cellStyle: const pw.TextStyle(fontSize: 9),
                headerDecoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#4FB9AF'),
                ),
                cellAlignment: pw.Alignment.centerLeft,
                headers: ['Date', 'Type', 'Category', 'Amount', 'Description'],
                data: sortedTransactions.map((txn) {
                  return [
                    dateFormat.format(txn.date),
                    txn.type,
                    txn.category,
                    currencyFormat.format(txn.amount),
                    txn.description.isEmpty ? '-' : txn.description,
                  ];
                }).toList(),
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
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Budgets',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#025043'),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Table.fromTextArray(
                  headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                  headerDecoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#4FB9AF'),
                  ),
                  cellAlignment: pw.Alignment.centerLeft,
                  headers: ['Category', 'Period', 'Limit', 'Spent', 'Remaining'],
                  data: budgets.map((budget) {
                    final remaining = budget.limit - budget.spent;
                    return [
                      budget.category,
                      budget.period,
                      currencyFormat.format(budget.limit),
                      currencyFormat.format(budget.spent),
                      currencyFormat.format(remaining),
                    ];
                  }).toList(),
                ),
              ],
            );
          },
        ),
      );
    }

    // Save PDF
    // Save PDF
    try {
      final pdfBytes = await pdf.save();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'Stash_Report_$timestamp.pdf';
      
      Directory? downloadsDir;
      
      if (Platform.isAndroid) {
        // Check if running on emulator by checking device characteristics
        // Emulators typically have 'sdk' or 'generic' in their build properties
        final isEmulator = Platform.environment['ANDROID_EMU'] != null ||
            Platform.environment['FLUTTER_TEST'] != null;
        
        if (isEmulator) {
          // For emulator - try to save to Windows PC Downloads folder
          try {
            // Try to access Windows Downloads through shared folder
            final windowsDownloads = Directory('C:\\Users\\PC\\Downloads');
            if (await windowsDownloads.exists()) {
              downloadsDir = windowsDownloads;
            } else {
              // Fallback to Android Downloads
              downloadsDir = Directory('/storage/emulated/0/Download');
              if (!await downloadsDir.exists()) {
                downloadsDir = Directory('/storage/emulated/0/Downloads');
              }
            }
          } catch (e) {
            // If Windows path fails, use Android Downloads
            downloadsDir = Directory('/storage/emulated/0/Download');
            if (!await downloadsDir.exists()) {
              downloadsDir = Directory('/storage/emulated/0/Downloads');
            }
          }
        } else {
          // For real Android device - save to Downloads folder
          downloadsDir = Directory('/storage/emulated/0/Download');
          if (!await downloadsDir.exists()) {
            downloadsDir = Directory('/storage/emulated/0/Downloads');
          }
        }
      } else {
        // For other platforms
        downloadsDir = await getApplicationDocumentsDirectory();
      }
      
      final file = File('${downloadsDir.path}/$fileName');
      await file.writeAsBytes(pdfBytes);
      
      print('PDF saved to: ${file.path}');
      
      return file;
    } catch (e) {
      print('Error saving PDF: $e');
      return null;
    }
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 100,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryCard(String label, String value, String colorHex) {
    return pw.Container(
      width: 150,
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex(colorHex).shade(0.1),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
        border: pw.Border.all(color: PdfColor.fromHex(colorHex)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColor.fromHex('#6B7280'),
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex(colorHex),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildStatBox(String label, String value) {
    return pw.Container(
      width: 120,
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#F9FAFB'),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
        border: pw.Border.all(color: PdfColor.fromHex('#E5E7EB')),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#4FB9AF'),
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColor.fromHex('#6B7280'),
            ),
          ),
        ],
      ),
    );
  }
}
