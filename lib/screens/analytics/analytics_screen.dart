import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/app_state.dart';
import '../wallets/quick_add_popup.dart';
import '../../l10n/app_localizations.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedPeriod = 'WEEK';
  int _chartType = 1; // 0=bar, 1=donut, 2=line
  int _touchedIndex = -1;

  // Get period-filtered transactions
  List<dynamic> _getFilteredTransactions(AppState appState) {
    final now = DateTime.now();
    DateTime startDate;
    
    switch (_selectedPeriod) {
      case 'WEEK':
        startDate = now.subtract(const Duration(days: 7));
        break;
      case 'MONTH':
        startDate = now.subtract(const Duration(days: 30));
        break;
      case 'YEAR':
        startDate = now.subtract(const Duration(days: 365));
        break;
      default:
        startDate = now.subtract(const Duration(days: 7));
    }
    
    return appState.transactions
        .where((t) => t.date.isAfter(startDate))
        .toList();
  }

  // Calculate daily average based on actual days with transactions
  double _getDailyAverage(AppState appState) {
    final filtered = _getFilteredTransactions(appState);
    final expenses = filtered
        .where((t) => t.type == 'Expense')
        .toList();
    
    if (expenses.isEmpty) return 0;
    
    final totalExpenses = expenses.fold(0.0, (sum, t) => sum + t.amount);
    
    // Find earliest and latest transaction dates
    final dates = expenses.map((t) => t.date).toList()..sort();
    final firstDate = dates.first;
    final lastDate = dates.last;
    
    // Calculate actual days between first and last transaction (minimum 1 day)
    final actualDays = lastDate.difference(firstDate).inDays + 1;
    
    return totalExpenses / actualDays;
  }

  // Get total income for period (exclude transfers)
  double _getTotalIncome(AppState appState) {
    final filtered = _getFilteredTransactions(appState);
    return filtered
        .where((t) => t.type == 'Income')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // Get total expenses for period (exclude transfers)
  double _getTotalExpenses(AppState appState) {
    final filtered = _getFilteredTransactions(appState);
    return filtered
        .where((t) => t.type == 'Expense')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // Calculate net savings (exclude transfers)
  double _getNetSavings(AppState appState) {
    final filtered = _getFilteredTransactions(appState);
    final income = filtered
        .where((t) => t.type == 'Income')
        .fold(0.0, (sum, t) => sum + t.amount);
    final expenses = filtered
        .where((t) => t.type == 'Expense')
        .fold(0.0, (sum, t) => sum + t.amount);
    return income - expenses;
  }

  // Calculate category breakdown (top 8 + Other)
  Map<String, double> _getCategoryBreakdown(AppState appState) {
    final filtered = _getFilteredTransactions(appState);
    final categoryExpenses = <String, double>{};
    
    for (var transaction in filtered) {
      if (transaction.type == 'Expense') {
        categoryExpenses[transaction.category] =
            (categoryExpenses[transaction.category] ?? 0) + transaction.amount;
      }
    }
    
    // If more than 8 categories, combine the rest into "Other"
    if (categoryExpenses.length > 8) {
      final sortedEntries = categoryExpenses.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      
      final top8 = sortedEntries.take(8).toList();
      final remaining = sortedEntries.skip(8).toList();
      
      final otherTotal = remaining.fold(0.0, (sum, entry) => sum + entry.value);
      
      final result = <String, double>{};
      for (var entry in top8) {
        result[entry.key] = entry.value;
      }
      if (otherTotal > 0) {
        result['Other'] = otherTotal;
      }
      
      return result;
    }
    
    return categoryExpenses;
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(appState),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(23, 23, 23, 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(25),
                        bottomRight: Radius.circular(25),
                      ),
                    ),
                    child: _buildDailyOverviewChart(appState),
                  ),
                  const SizedBox(height: 24),
                  _buildCategoryBreakdownList(appState),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: const Color(0xFF28A99E),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const QuickAddPopup(showTransfer: false),
              );
            },
            customBorder: const CircleBorder(),
            child: const Icon(
              Icons.add,
              color: Colors.white,
              size: 26,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildHeader(AppState appState) {
    final netSavings = _getNetSavings(appState);
    final dailyAverage = _getDailyAverage(appState);
    final totalIncome = _getTotalIncome(appState);
    final totalExpenses = _getTotalExpenses(appState);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 25,
        right: 25,
        bottom: 20,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).get('analytics'),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/settings');
                },
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.settings,
                    size: 16,
                    color: Color(0xFF4FB9AF),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildPeriodSelector(),
          const SizedBox(height: 16),
          // Top row: Net Savings and Daily Average
          Row(
            children: [
              Expanded(
                child: _buildStatCardWithSubtitle(
                  icon: Icons.savings_outlined,
                  label: AppLocalizations.of(context).get('net_savings'),
                  amount: netSavings,
                  subtitle: _selectedPeriod,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCardWithSubtitle(
                  icon: Icons.calendar_today_outlined,
                  label: AppLocalizations.of(context).get('daily_average'),
                  amount: dailyAverage,
                  subtitle: _selectedPeriod,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Bottom row: Total Income and Total Expenses
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.trending_up,
                  label: AppLocalizations.of(context).get('total_income'),
                  amount: totalIncome,
                  color: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.trending_down,
                  label: AppLocalizations.of(context).get('total_expenses'),
                  amount: totalExpenses,
                  color: const Color(0xFFEF4444),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(child: _buildPeriodButton(AppLocalizations.of(context).get('week'))),
          Expanded(child: _buildPeriodButton(AppLocalizations.of(context).get('month'))),
          Expanded(child: _buildPeriodButton(AppLocalizations.of(context).get('year'))),
        ],
      ),
    );
  }

  Widget _buildPeriodButton(String period) {
    // Map display text to internal value
    final localizations = AppLocalizations.of(context);
    final Map<String, String> periodMap = {
      localizations.get('week'): 'WEEK',
      localizations.get('month'): 'MONTH',
      localizations.get('year'): 'YEAR',
    };
    
    final internalValue = periodMap[period] ?? period;
    final isSelected = _selectedPeriod == internalValue;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = internalValue;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          period,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? const Color(0xFF025043) : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required double amount,
    Color? color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: color ?? const Color(0xFF6B7280),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '₱${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color ?? const Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCardWithSubtitle({
    required IconData icon,
    required String label,
    required double amount,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: const Color(0xFF6B7280),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '₱${amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyOverviewChart(AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context).get('spending_overview'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            // Chart type selector
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildChartTypeButton(0, Icons.bar_chart_rounded),
                  const SizedBox(width: 6),
                  _buildChartTypeButton(1, Icons.pie_chart_outline_rounded),
                  const SizedBox(width: 6),
                  _buildChartTypeButton(2, Icons.show_chart_rounded),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: SizedBox(
              height: 280,
              child: _chartType == 0
                  ? _buildBarChart(appState)
                  : _chartType == 1
                      ? _buildDonutChart(appState)
                      : _buildLineChart(appState),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChartTypeButton(int type, IconData icon) {
    final isSelected = _chartType == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _chartType = type;
          _touchedIndex = -1;
        });
      },
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE5E7EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isSelected ? const Color(0xFF28A99E) : const Color(0xFF6B7280),
        ),
      ),
    );
  }

  Widget _buildDonutChart(AppState appState) {
    final categoryExpenses = _getCategoryBreakdown(appState);
    final localizations = AppLocalizations.of(context);

    if (categoryExpenses.isEmpty) {
      return Center(
        child: Text(
          localizations.get('no_data_available'),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: Color(0xFF9CA3AF),
          ),
        ),
      );
    }

    final colors = [
      const Color(0xFFEF4444), // Red
      const Color(0xFFF97316), // Orange
      const Color(0xFFFBBF24), // Yellow
      const Color(0xFF10B981), // Green
      const Color(0xFF14B8A6), // Teal
      const Color(0xFF3B82F6), // Blue
      const Color(0xFF8B5CF6), // Purple
      const Color(0xFFEC4899), // Pink
      const Color(0xFF6B7280), // Gray
    ];

    final sortedEntries = categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final total = categoryExpenses.values.fold(0.0, (sum, val) => sum + val);

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      _touchedIndex = -1;
                      return;
                    }
                    _touchedIndex =
                        pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              sections: List.generate(sortedEntries.length, (index) {
                final isTouched = index == _touchedIndex;
                final radius = isTouched ? 70.0 : 60.0;
                final entry = sortedEntries[index];
                final percentage = (entry.value / total * 100);
                
                return PieChartSectionData(
                  value: entry.value,
                  title: '${percentage.toStringAsFixed(1)}%',
                  color: colors[index % colors.length],
                  radius: radius,
                  titleStyle: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: isTouched ? 14 : 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                );
              }),
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              startDegreeOffset: -90,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(sortedEntries.length, (index) {
                final entry = sortedEntries[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: colors[index % colors.length],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.key,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1F2937),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '₱${entry.value.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 9,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBarChart(AppState appState) {
    final filtered = _getFilteredTransactions(appState);
    
    if (filtered.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context).get('no_data_available'),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: Color(0xFF9CA3AF),
          ),
        ),
      );
    }

    // Group by time period
    final Map<String, Map<String, double>> groupedData = {};
    
    for (var transaction in filtered) {
      String groupKey;
      if (_selectedPeriod == 'WEEK') {
        // Group by day
        groupKey = '${transaction.date.month}/${transaction.date.day}';
      } else if (_selectedPeriod == 'MONTH') {
        // Group by week
        final weekNumber = ((transaction.date.day - 1) / 7).floor() + 1;
        groupKey = 'W$weekNumber';
      } else {
        // Group by month
        groupKey = '${transaction.date.month}';
      }
      
      if (!groupedData.containsKey(groupKey)) {
        groupedData[groupKey] = {'income': 0.0, 'expense': 0.0};
      }
      
      if (transaction.type == 'Income') {
        groupedData[groupKey]!['income'] = 
            groupedData[groupKey]!['income']! + transaction.amount;
      } else if (transaction.type == 'Expense') {
        groupedData[groupKey]!['expense'] = 
            groupedData[groupKey]!['expense']! + transaction.amount;
      }
    }

    final sortedKeys = groupedData.keys.toList();
    final maxY = groupedData.values
        .map((v) => v.values.reduce((a, b) => a > b ? a : b))
        .reduce((a, b) => a > b ? a : b);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY * 1.2,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final type = rodIndex == 0 ? 'Income' : 'Expense';
              return BarTooltipItem(
                '$type\n₱${rod.toY.toStringAsFixed(0)}',
                const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const Text('');
                return Text(
                  value >= 1000 
                      ? '${(value / 1000).toStringAsFixed(0)}k'
                      : value.toStringAsFixed(0),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: Color(0xFF9CA3AF),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < sortedKeys.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      sortedKeys[index],
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 9,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 5,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: const Color(0xFFE5E7EB),
              strokeWidth: 1,
            );
          },
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(sortedKeys.length, (index) {
          final key = sortedKeys[index];
          final income = groupedData[key]!['income']!;
          final expense = groupedData[key]!['expense']!;
          
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: income,
                color: const Color(0xFF10B981),
                width: 12,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
              BarChartRodData(
                toY: expense,
                color: const Color(0xFFEF4444),
                width: 12,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLineChart(AppState appState) {
    final filtered = _getFilteredTransactions(appState);
    
    if (filtered.isEmpty) {
      return const Center(
        child: Text(
          'No transaction data available',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: Color(0xFF9CA3AF),
          ),
        ),
      );
    }

    // Calculate daily/period expenses
    final now = DateTime.now();
    List<FlSpot> spots = [];
    List<String> labels = [];
    
    if (_selectedPeriod == 'WEEK') {
      // Last 7 days
      for (int i = 6; i >= 0; i--) {
        final date = now.subtract(Duration(days: i));
        final dayExpense = filtered.where((t) {
          return t.type == 'Expense' &&
                 t.date.year == date.year &&
                 t.date.month == date.month &&
                 t.date.day == date.day;
        }).fold(0.0, (sum, t) => sum + t.amount);
        
        spots.add(FlSpot((6 - i).toDouble(), dayExpense));
        labels.add('${date.month}/${date.day}');
      }
    } else if (_selectedPeriod == 'MONTH') {
      // Last 4 weeks
      for (int i = 3; i >= 0; i--) {
        final endDate = now.subtract(Duration(days: i * 7));
        final startDate = endDate.subtract(const Duration(days: 7));
        final weekExpense = filtered.where((t) {
          return t.type == 'Expense' &&
                 t.date.isAfter(startDate) &&
                 t.date.isBefore(endDate);
        }).fold(0.0, (sum, t) => sum + t.amount);
        
        spots.add(FlSpot((3 - i).toDouble(), weekExpense));
        labels.add('W${4 - i}');
      }
    } else {
      // Last 12 months
      for (int i = 11; i >= 0; i--) {
        final month = DateTime(now.year, now.month - i, 1);
        final monthExpense = filtered.where((t) {
          return t.type == 'Expense' &&
                 t.date.year == month.year &&
                 t.date.month == month.month;
        }).fold(0.0, (sum, t) => sum + t.amount);
        
        spots.add(FlSpot((11 - i).toDouble(), monthExpense));
        final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                           'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        labels.add(monthNames[month.month - 1]);
      }
    }

    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    if (maxY == 0) {
      return Center(
        child: Text(
          AppLocalizations.of(context).get('no_data_available'),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: Color(0xFF9CA3AF),
          ),
        ),
      );
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 5,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: const Color(0xFFE5E7EB),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < labels.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      labels[index],
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 9,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const Text('');
                return Text(
                  value >= 1000 
                      ? '${(value / 1000).toStringAsFixed(0)}k'
                      : value.toStringAsFixed(0),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: Color(0xFF9CA3AF),
                  ),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (spots.length - 1).toDouble(),
        minY: 0,
        maxY: maxY * 1.2,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  '₱${spot.y.toStringAsFixed(0)}',
                  const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF28A99E),
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: const Color(0xFF28A99E),
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF28A99E).withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdownList(AppState appState) {
    final categoryExpenses = _getCategoryBreakdown(appState);
    
    if (categoryExpenses.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 23),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Center(
            child: Text(
              'No expense categories yet',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: Color(0xFF9CA3AF),
              ),
            ),
          ),
        ),
      );
    }

    final sortedEntries = categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final total = categoryExpenses.values.fold(0.0, (sum, val) => sum + val);

    // Category icons
    final categoryIcons = {
      'Essential': Icons.home,
      'Transportation': Icons.directions_car,
      'Food & Dining': Icons.restaurant,
      'Healthcare': Icons.medical_services,
      'Entertainment': Icons.movie,
      'Others': Icons.more_horiz,
      'Salary': Icons.attach_money,
      'Allowance': Icons.card_giftcard,
      'Freelance': Icons.work,
      'Bonus': Icons.star,
      'Gifts': Icons.card_giftcard,
      'Refunds': Icons.money_off,
      'Other': Icons.more_horiz,
    };

    final colors = [
      const Color(0xFFEF4444), // Red
      const Color(0xFFF97316), // Orange
      const Color(0xFFFBBF24), // Yellow
      const Color(0xFF10B981), // Green
      const Color(0xFF14B8A6), // Teal
      const Color(0xFF3B82F6), // Blue
      const Color(0xFF8B5CF6), // Purple
      const Color(0xFFEC4899), // Pink
      const Color(0xFF6B7280), // Gray
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 23),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Category Breakdown',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(sortedEntries.length, (index) {
            final entry = sortedEntries[index];
            final percentage = (entry.value / total * 100);
            final icon = categoryIcons[entry.key] ?? Icons.category;
            final color = colors[index % colors.length];
            
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          icon,
                          color: color,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.key,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                            Text(
                              '${percentage.toStringAsFixed(1)}% of total',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₱${entry.value.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: const Color(0xFFE5E7EB),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFD9D9D9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            offset: const Offset(0, -2),
            blurRadius: 4,
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, AppLocalizations.of(context).get('home'), 0),
              _buildNavItem(Icons.account_balance_wallet, AppLocalizations.of(context).get('wallets'), 1),
              _buildNavItem(Icons.receipt_long, AppLocalizations.of(context).get('transactions'), 2),
              _buildNavItem(Icons.pie_chart, AppLocalizations.of(context).get('budgets'), 3),
              _buildNavItem(Icons.bar_chart, AppLocalizations.of(context).get('analytics'), 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = index == 4; // Analytics is index 4
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/wallets');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/transactions');
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, '/budgets');
          }
        },
        child: Container(
          color: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 3,
                width: 30,
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF28A99E) : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              Icon(
                icon,
                color: isSelected ? const Color(0xFF28A99E) : Colors.grey[600],
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF28A99E) : Colors.grey[600],
                  fontSize: 9,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
