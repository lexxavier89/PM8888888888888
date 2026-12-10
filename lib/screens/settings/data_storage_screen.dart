import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import '../../providers/app_state.dart';
import '../../services/pdf_export_service.dart';
import '../../services/firestore_service.dart';
import '../../services/database_helper.dart';
import '../../services/database_sync_extension.dart';
import 'database_viewer_screen.dart';

class DataStorageScreen extends StatelessWidget {
  const DataStorageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final transactionCount = appState.transactions.length;
    final walletCount = appState.wallets.length;
    final budgetCount = appState.budgets.length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildStatsCards(transactionCount, walletCount, budgetCount),
                  const SizedBox(height: 30),
                  _buildSectionHeader('BACKUP & CLOUD'),
                  _buildSettingItem(
                    context,
                    icon: Icons.cloud_upload_outlined,
                    title: 'Import Data to Cloud',
                    subtitle: 'Upload all your data to cloud storage',
                    onTap: () {
                      _showImportToCloudDialog(context, appState);
                    },
                  ),
                  _buildSettingItem(
                    context,
                    icon: Icons.cloud_download_outlined,
                    title: 'Retrieve Data from Cloud',
                    subtitle: 'Download all your data from cloud storage',
                    onTap: () {
                      _showRetrieveFromCloudDialog(context, appState);
                    },
                  ),
                  _buildSettingItem(
                    context,
                    icon: Icons.file_download_outlined,
                    title: 'Export to PDF',
                    subtitle: 'Download PDF report with all data',
                    onTap: () {
                      _showExportDialog(context);
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildSectionHeader('DANGER ZONE'),
                  _buildSettingItem(
                    context,
                    icon: Icons.storage,
                    title: 'View Database',
                    subtitle: 'Browse tables and data (for demo purposes)',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DatabaseViewerScreen(),
                        ),
                      );
                    },
                  ),
                  _buildDangerItem(
                    context,
                    icon: Icons.delete_outline,
                    title: 'Clear Local Data',
                    subtitle: 'Delete from this device only',
                    onTap: () {
                      _showClearDataDialog(context, appState);
                    },
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 25,
        right: 25,
        bottom: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4FB9AF), Color(0xFF025043)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const Expanded(
                child: Center(
                  child: Text(
                    'Data & Storage',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 24), // Balance the back button
            ],
          ),
          const SizedBox(height: 20),
          // Storage Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.storage_outlined,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Manage your data and storage',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(int transactions, int wallets, int budgets) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard('$transactions', 'Transactions'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard('$wallets', 'Wallets'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard('$budgets', 'Budgets'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String count, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4FB9AF),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 0, 25, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF9CA3AF),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF4FB9AF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF4FB9AF),
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Color(0xFF9CA3AF),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Clear All Data',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Color(0xFF9CA3AF),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Export Data',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your data will be exported as a PDF file.',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'This includes:',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4),
            Text(
              '• Account information\n• All transactions\n• Wallets\n• Budgets\n• Financial summary',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              
              // Show loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF4FB9AF),
                  ),
                ),
              );
              
              try {
                final file = await PdfExportService.generatePdfReport(
                  user: appState.currentUser!,
                  wallets: appState.wallets,
                  transactions: appState.transactions,
                  budgets: appState.budgets,
                );
                
                // Hide loading
                Navigator.pop(context);
                
                if (file != null) {
                  // Show success and open PDF
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('PDF saved to Downloads folder!'),
                      backgroundColor: const Color(0xFF4FB9AF),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
                      action: SnackBarAction(
                        label: 'View',
                        textColor: Colors.white,
                        onPressed: () async {
                          await Printing.layoutPdf(
                            onLayout: (format) => file.readAsBytesSync(),
                          );
                        },
                      ),
                    ),
                  );
                  
                  // Also open the PDF viewer
                  await Printing.layoutPdf(
                    onLayout: (format) => file.readAsBytesSync(),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to export PDF'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      margin: EdgeInsets.only(bottom: 20, left: 20, right: 20),
                    ),
                  );
                }
              } catch (e) {
                // Hide loading
                Navigator.pop(context);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
                  ),
                );
              }
            },
            child: const Text(
              'Export PDF',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFF4FB9AF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Import Data',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'Select a backup file to restore your data. This will replace your current data.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data imported successfully'),
                  backgroundColor: Color(0xFF4FB9AF),
                  behavior: SnackBarBehavior.floating,
                  margin: EdgeInsets.only(bottom: 20, left: 20, right: 20),
                ),
              );
            },
            child: const Text(
              'Select File',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFF4FB9AF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Clear Local Data',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: Colors.red,
          ),
        ),
        content: const Text(
          'This will permanently delete all your data from this device only. Your cloud data will remain safe and you can retrieve it anytime. This action cannot be undone.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              if (context.mounted) {
                Navigator.pop(context);
              }
              
              // Show loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(
                    color: Colors.red,
                  ),
                ),
              );
              
              try {
                // Clear local data only
                await appState.clearAllData();
                
                // Hide loading
                if (context.mounted) {
                  Navigator.pop(context);
                }
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Local data cleared. Cloud data is safe.'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      margin: EdgeInsets.only(bottom: 20, left: 20, right: 20),
                    ),
                  );
                }
              } catch (e) {
                // Hide loading
                if (context.mounted) {
                  Navigator.pop(context);
                }
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error clearing data: $e'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Delete All',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImportToCloudDialog(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Import Data to Cloud',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: Color(0xFF4FB9AF),
          ),
        ),
        content: const Text(
          'This will upload all your wallets, transactions, and budgets from this device to the cloud. Any existing cloud data will be overwritten.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              if (context.mounted) {
                Navigator.pop(context);
              }
              
              // Show loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF4FB9AF),
                  ),
                ),
              );
              
              try {
                if (appState.currentUser == null) {
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please log in first'),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                        margin: EdgeInsets.only(bottom: 20, left: 20, right: 20),
                      ),
                    );
                  }
                  return;
                }

                final userId = appState.currentUser!.id;

                // Clear cloud data first, then upload
                await FirestoreService.instance.clearAllUserData(userId).timeout(const Duration(seconds: 10));

                await Future.wait([
                  ...appState.wallets.map((w) => FirestoreService.instance.syncWallet(w, userId)),
                  ...appState.transactions.map((t) => FirestoreService.instance.syncTransaction(t, userId)),
                  ...appState.budgets.map((b) => FirestoreService.instance.syncBudget(b, userId)),
                ]).timeout(const Duration(seconds: 10));

                final totalCount = appState.wallets.length + appState.transactions.length + appState.budgets.length;

                if (context.mounted) {
                  Navigator.pop(context);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Uploaded $totalCount items'),
                      backgroundColor: const Color(0xFF4FB9AF),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
                    ),
                  );
                }
              } on TimeoutException {
                if (context.mounted) {
                  Navigator.pop(context);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Upload timeout - check your internet'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      margin: EdgeInsets.only(bottom: 20, left: 20, right: 20),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Upload failed: $e'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Upload to Cloud',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFF4FB9AF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRetrieveFromCloudDialog(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Retrieve Data from Cloud',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: Color(0xFF4FB9AF),
          ),
        ),
        content: const Text(
          'This will download all your data from the cloud and replace your current local data. This action cannot be undone.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              if (context.mounted) {
                Navigator.pop(context);
              }
              
              // Show loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF4FB9AF),
                  ),
                ),
              );
              
              try {
                if (appState.currentUser == null) {
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please log in first'),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                        margin: EdgeInsets.only(bottom: 20, left: 20, right: 20),
                      ),
                    );
                  }
                  return;
                }

                final userId = int.parse(appState.currentUser!.id);
                
                // Import from Firebase using extension method
                final db = DatabaseHelper.instance;
                await db.syncFromFirebase(userId).timeout(const Duration(seconds: 10));
                
                // Reload all data
                await appState.loadUserData();

                // Hide loading - check if context is still valid
                if (context.mounted) {
                  Navigator.pop(context);
                }

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Successfully retrieved data from cloud! ${appState.wallets.length} wallets, ${appState.transactions.length} transactions, ${appState.budgets.length} budgets'),
                      backgroundColor: const Color(0xFF4FB9AF),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
                      duration: const Duration(seconds: 4),
                    ),
                  );
                }
              } on TimeoutException {
                if (context.mounted) {
                  Navigator.pop(context);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Download timeout - check your internet'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      margin: EdgeInsets.only(bottom: 20, left: 20, right: 20),
                    ),
                  );
                }
              } catch (e) {
                // Hide loading - check if context is still valid
                if (context.mounted) {
                  Navigator.pop(context);
                }
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error retrieving from cloud: $e'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Download from Cloud',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Color(0xFF4FB9AF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
