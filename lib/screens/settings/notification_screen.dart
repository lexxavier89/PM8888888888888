import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // General
  bool _pushNotifications = true;

  // Alerts
  bool _budgetAlerts = true;
  bool _transactionAlerts = true;
  bool _savingGoalAlerts = false;

  // Reports
  bool _weeklySummary = true;
  bool _monthlyReport = false;

  // Email
  bool _tipsAndOffers = false;

  @override
  Widget build(BuildContext context) {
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
                  _buildSectionHeader('GENERAL'),
                  _buildToggleItem(
                    icon: Icons.notifications_outlined,
                    title: 'Push Notifications',
                    subtitle: 'Enable or block notifications',
                    value: _pushNotifications,
                    onChanged: (value) {
                      setState(() {
                        _pushNotifications = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildSectionHeader('ALERTS'),
                  _buildToggleItem(
                    icon: Icons.warning_amber_outlined,
                    title: 'Budget Alerts',
                    subtitle: 'Notify you if limit is high',
                    value: _budgetAlerts,
                    onChanged: (value) {
                      setState(() {
                        _budgetAlerts = value;
                      });
                    },
                  ),
                  _buildToggleItem(
                    icon: Icons.receipt_long_outlined,
                    title: 'Transaction Alerts',
                    subtitle: 'New entry transaction is added',
                    value: _transactionAlerts,
                    onChanged: (value) {
                      setState(() {
                        _transactionAlerts = value;
                      });
                    },
                  ),
                  _buildToggleItem(
                    icon: Icons.savings_outlined,
                    title: 'Saving Goal Alerts',
                    subtitle: 'Notify you on saving target',
                    value: _savingGoalAlerts,
                    onChanged: (value) {
                      setState(() {
                        _savingGoalAlerts = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildSectionHeader('REPORTS'),
                  _buildToggleItem(
                    icon: Icons.calendar_today_outlined,
                    title: 'Weekly Summary',
                    subtitle: 'Get report on daily funding',
                    value: _weeklySummary,
                    onChanged: (value) {
                      setState(() {
                        _weeklySummary = value;
                      });
                    },
                  ),
                  _buildToggleItem(
                    icon: Icons.assessment_outlined,
                    title: 'Monthly Report',
                    subtitle: 'It\'s summary report and all item it',
                    value: _monthlyReport,
                    onChanged: (value) {
                      setState(() {
                        _monthlyReport = value;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildSectionHeader('EMAIL'),
                  _buildToggleItem(
                    icon: Icons.email_outlined,
                    title: 'Tips & Offers',
                    subtitle: 'Get newly product updates from app',
                    value: _tipsAndOffers,
                    onChanged: (value) {
                      setState(() {
                        _tipsAndOffers = value;
                      });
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
                    'Notification',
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
          // Notification Bell Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_outlined,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Manage your notifications',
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

  Widget _buildToggleItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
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
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF28A99E),
            activeTrackColor: const Color(0xFF28A99E).withOpacity(0.5),
          ),
        ],
      ),
    );
  }
}
