import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/analytics_model.dart';
import '../providers/analytics_provider.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  Future<void> _generatePdfReport(BuildContext context, AnalyticsProvider provider) async {
    final pdf = pw.Document();
    final data = provider.analyticsData;
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Smart Water Management - Weekly Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Text('Date Generated: ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}'),
              pw.SizedBox(height: 20),
              
              pw.Text('1. Overall Usage', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Text('Total Monthly Consumption: ${data.monthlyConsumption} L'),
              pw.SizedBox(height: 20),
              
              pw.Text('2. Water Saving Metrics', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Text('Water Saved: ${data.waterSaved} L'),
              pw.Text('Overflows Prevented: ${data.overflowPrevented} incidents'),
              pw.Text('Leakages Detected: ${data.leakageReports} incidents'),
              pw.Text('Emergency Alerts: ${data.emergencyAlerts} incidents'),
              pw.SizedBox(height: 20),

              pw.Text('3. Weekly Consumption by Day', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              ...data.weeklyConsumption.entries.map((e) => pw.Text('${e.key}: ${e.value} L')),
              pw.SizedBox(height: 20),

              pw.Text('4. AI Predictions', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              ...data.predictions.entries.map((e) => pw.Text('${e.key}: ${e.value}')),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'SmartWater_Report_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = Provider.of<AnalyticsProvider>(context);
    final AnalyticsModel data = provider.analyticsData;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Insights Section
            _buildInsightsSection(isDark, data),
            const SizedBox(height: 24),

            // Weekly Consumption Chart
            const Text('Weekly Water Consumption', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildWeeklyChart(isDark, data),
            const SizedBox(height: 24),

            // Motor Runtime Chart
            const Text('Motor Runtime (Weekly)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildMotorRuntimeChart(isDark, data),
            const SizedBox(height: 24),

            // Mode Distribution
            const Text('Mode Distribution', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildModePieChart(isDark, data),
            const SizedBox(height: 24),

            // Daily Refills
            const Text('Tank Refills Per Week', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildRefillsChart(isDark, data),
            const SizedBox(height: 24),

            // Water Saving Metrics
            const Text('System Efficiency', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildEfficiencyGrid(data),
            const SizedBox(height: 24),

            // Avg Water Levels
            const Text('Average Water Levels', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildAverageLevels(isDark, data),
            const SizedBox(height: 24),

            // Predictions
            const Text('AI Predictions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildPredictionsList(isDark, data),
            const SizedBox(height: 32),

            CustomButton(
              text: 'Generate Weekly Report (PDF)',
              onPressed: () => _generatePdfReport(context, provider),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildCardWrap(bool isDark, Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          child,
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Source: IoT Sensor Data', style: TextStyle(fontSize: 10, color: Colors.grey)),
              Text('Updated: Live', style: TextStyle(fontSize: 10, color: Colors.green[400])),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildInsightsSection(bool isDark, AnalyticsModel data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.lightbulb, color: AppColors.primary),
              SizedBox(width: 8),
              Text('Smart Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 16),
          _buildInsightRow('Highest Consumption', 'Wing E (1100 L)'),
          _buildInsightRow('Lowest Consumption', 'Wing D (640 L)'),
          _buildInsightRow('Most Efficient Wing', 'Wing A'),
          _buildInsightRow('Highest Motor Usage', 'Wing D (5.0 hrs)'),
          _buildInsightRow('Critical Wing', 'Wing D'),
        ],
      ),
    );
  }

  Widget _buildInsightRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(bool isDark, AnalyticsModel data) {
    final List<String> days = data.weeklyConsumption.keys.toList();
    final List<int> values = data.weeklyConsumption.values.toList();
    
    double maxVal = 1000.0;
    if (values.isNotEmpty) {
      maxVal = values.reduce((int a, int b) => a > b ? a : b).toDouble() + 500;
    }

    return _buildCardWrap(isDark, SizedBox(
      height: 250,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxVal,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem('${rod.toY.toInt()} L', const TextStyle(color: Colors.white, fontWeight: FontWeight.bold));
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (double value, TitleMeta meta) {
                  if (value.toInt() >= 0 && value.toInt() < days.length) {
                    return SideTitleWidget(axisSide: meta.axisSide, child: Text(days[value.toInt()], style: const TextStyle(fontSize: 12)));
                  }
                  return const SizedBox();
                },
              ),
            ),
            leftTitles: AxisTitles(
              axisNameWidget: const Text('Liters', style: TextStyle(fontSize: 12, color: Colors.grey)),
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (val, meta) => Text(val.toInt().toString(), style: const TextStyle(fontSize: 10)),
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(days.length, (i) {
            return BarChartGroupData(
              x: i, 
              barRods: [BarChartRodData(toY: values[i].toDouble(), color: AppColors.primary, width: 16, borderRadius: BorderRadius.circular(4))]
            );
          }),
        ),
      ),
    ));
  }

  Widget _buildMotorRuntimeChart(bool isDark, AnalyticsModel data) {
    final List<String> wings = data.motorRuntime.keys.toList();
    final List<double> hours = data.motorRuntime.values.toList();
    
    return _buildCardWrap(isDark, SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 6.0,
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  if (val.toInt() >= 0 && val.toInt() < wings.length) {
                    return SideTitleWidget(axisSide: meta.axisSide, child: Text(wings[val.toInt()].replaceAll('Wing ', 'W-'), style: const TextStyle(fontSize: 10)));
                  }
                  return const SizedBox();
                },
              ),
            ),
            leftTitles: AxisTitles(
              axisNameWidget: const Text('Hours', style: TextStyle(fontSize: 12, color: Colors.grey)),
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (val, meta) => Text(val.toStringAsFixed(1), style: const TextStyle(fontSize: 10)),
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(wings.length, (i) {
            return BarChartGroupData(
              x: i, 
              barRods: [BarChartRodData(toY: hours[i], color: AppColors.secondary, width: 14, borderRadius: BorderRadius.circular(4))]
            );
          }),
        ),
      ),
    ));
  }

  Widget _buildModePieChart(bool isDark, AnalyticsModel data) {
    return _buildCardWrap(isDark, SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          sections: [
            PieChartSectionData(
              color: AppColors.primary,
              value: data.autoModePercentage,
              title: 'Auto\n${data.autoModePercentage.toInt()}%',
              radius: 60,
              titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            PieChartSectionData(
              color: AppColors.secondary,
              value: data.smartModePercentage,
              title: 'Smart\n${data.smartModePercentage.toInt()}%',
              radius: 60,
              titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            PieChartSectionData(
              color: AppColors.alertMedium,
              value: data.manualModePercentage,
              title: 'Manual\n${data.manualModePercentage.toInt()}%',
              radius: 60,
              titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      ),
    ));
  }

  Widget _buildRefillsChart(bool isDark, AnalyticsModel data) {
    final List<String> wings = data.refillCounts.keys.toList();
    final List<int> refills = data.refillCounts.values.toList();

    return _buildCardWrap(isDark, SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  if (val.toInt() >= 0 && val.toInt() < wings.length) {
                    return SideTitleWidget(axisSide: meta.axisSide, child: Text(wings[val.toInt()].replaceAll('Wing ', 'W-'), style: const TextStyle(fontSize: 10)));
                  }
                  return const SizedBox();
                },
              ),
            ),
            leftTitles: AxisTitles(
              axisNameWidget: const Text('Refills', style: TextStyle(fontSize: 12, color: Colors.grey)),
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (val, meta) => Text(val.toInt().toString(), style: const TextStyle(fontSize: 10)),
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(wings.length, (i) => FlSpot(i.toDouble(), refills[i].toDouble())),
              isCurved: true,
              color: Colors.purple,
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: true, color: Colors.purple.withOpacity(0.2)),
            ),
          ],
        ),
      ),
    ));
  }

  Widget _buildEfficiencyGrid(AnalyticsModel data) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: [
        _buildMetricCard('Water Saved', '${data.waterSaved} L', Icons.water_drop, Colors.blue),
        _buildMetricCard('Overflow Prevented', '${data.overflowPrevented}', Icons.shield, Colors.green),
        _buildMetricCard('Leakage Reports', '${data.leakageReports}', Icons.warning, Colors.orange),
        _buildMetricCard('Emergencies', '${data.emergencyAlerts}', Icons.error, Colors.red),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildAverageLevels(bool isDark, AnalyticsModel data) {
    return _buildCardWrap(isDark, Column(
      children: data.averageLevels.entries.map<Widget>((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${entry.value}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: entry.value / 100.0,
                backgroundColor: Colors.grey[300],
                color: entry.value > 50 ? AppColors.secondary : (entry.value > 20 ? AppColors.alertMedium : AppColors.alert),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              )
            ],
          ),
        );
      }).toList(),
    ));
  }

  Widget _buildPredictionsList(bool isDark, AnalyticsModel data) {
    return _buildCardWrap(isDark, Column(
      children: data.predictions.entries.map<Widget>((entry) {
        bool isCritical = entry.value.contains('critical') || entry.value.contains('empty in 1') || entry.value.contains('min');
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.auto_awesome, color: isCritical ? AppColors.alert : AppColors.primary),
          title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isCritical ? AppColors.alert.withOpacity(0.1) : AppColors.secondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(entry.value, style: TextStyle(color: isCritical ? AppColors.alert : AppColors.secondary, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        );
      }).toList(),
    ));
  }
}
