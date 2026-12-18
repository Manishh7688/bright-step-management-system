import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../app/responsive/responsive_layout.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/care_insights_widgets.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/appointment.dart';
import '../../data/models/branch.dart';
import '../../data/models/child.dart';
import '../../data/repositories/app_state_providers.dart';

class SuperAdminDashboard extends ConsumerWidget {
  const SuperAdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branches = ref.watch(branchesProvider);
    final selectedBranchId = ref.watch(selectedBranchIdProvider);
    final allChildren = ref.watch(childrenProvider);
    final allStaff = ref.watch(staffProvider);
    final allAppointments = ref.watch(appointmentsProvider);
    final allInvoices = ref.watch(invoicesProvider);
    final activityLogs = ref.watch(activityLogsProvider);

    final isAll = selectedBranchId == AppConstants.allBranchesId;
    final filteredBranches = isAll
        ? branches
        : branches.where((b) => b.id == selectedBranchId).toList();
    final filteredChildren = isAll
        ? allChildren
        : allChildren.where((c) => c.branchId == selectedBranchId).toList();
    final filteredTherapists = allStaff
        .where((s) => s.isTherapist && (isAll || s.branchId == selectedBranchId))
        .toList();
    final filteredAppointments = isAll
        ? allAppointments
        : allAppointments.where((a) => a.branchId == selectedBranchId).toList();
    final filteredInvoices = isAll
        ? allInvoices
        : allInvoices.where((i) => i.branchId == selectedBranchId).toList();

    final now = DateTime.now();
    final todaysAppointments = filteredAppointments
        .where((a) =>
            a.dateTime.year == now.year &&
            a.dateTime.month == now.month &&
            a.dateTime.day == now.day)
        .length;
    final activeChildren =
        filteredChildren.where((c) => c.status == ChildStatus.active).length;
    final monthlyRevenue = filteredBranches.fold<double>(
      0,
      (sum, b) => sum + b.monthlyRevenue,
    );
    final outstandingPayments = filteredInvoices.fold<double>(
      0,
      (sum, inv) => sum + inv.balanceDue,
    );
    final totalEnquiries = filteredBranches.fold<int>(
      0,
      (sum, b) => sum + b.enquiriesCount,
    );

    final pad = ResponsiveLayout.pagePadding(context);
    final kpiCols = ResponsiveLayout.gridColumns(
      context,
      mobile: 2,
      tablet: 2,
      desktop: 4,
    );
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    final selectedBranchName = isAll
        ? 'All Bright Steps Centres'
        : (filteredBranches.isNotEmpty ? '${filteredBranches.first.name} Centre' : 'Selected Centre');

    return AppShell(
      title: 'Super Admin Dashboard',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: selectedBranchName,
              subtitle: 'Real-time multi-centre clinical & financial overview',
              trailing: Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.go('/reports'),
                    icon: const Icon(Icons.bar_chart_outlined, size: 18),
                    label: const Text('Reports'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => context.go('/branches'),
                    icon: const Icon(Icons.add_business_outlined, size: 18),
                    label: const Text('Manage Centres'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 8 Required KPI Widgets
            GridView.count(
              crossAxisCount: kpiCols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: isDesktop ? 1.55 : (isTablet ? 1.7 : 1.18),
              children: [
                KpiCard(
                  title: 'Total Centres',
                  value: '${filteredBranches.length}',
                  subtitle: isAll ? 'Bhilwara, Pali, Ajmer' : 'Active branch',
                  trend: '+1 YoY',
                  icon: Icons.location_city_outlined,
                  accentColor: AppColors.primary,
                  onTap: () => context.go('/branches'),
                ),
                KpiCard(
                  title: 'Total Registered Children',
                  value: '${filteredChildren.length}',
                  subtitle: 'Across selected scope',
                  trend: '+14%',
                  icon: Icons.child_care_outlined,
                  accentColor: AppColors.secondary,
                  onTap: () => context.go('/children'),
                ),
                KpiCard(
                  title: 'Active Children',
                  value: '$activeChildren',
                  subtitle: '${filteredChildren.length - activeChildren} pending/hold',
                  trend: '91% active',
                  icon: Icons.favorite_outline,
                  accentColor: AppColors.success,
                  onTap: () => context.go('/children'),
                ),
                KpiCard(
                  title: 'Total Therapists',
                  value: '${filteredTherapists.length}',
                  subtitle: '${filteredTherapists.where((t) => t.isAvailableToday).length} available today',
                  icon: Icons.medical_services_outlined,
                  accentColor: const Color(0xFF5B8DEF),
                  onTap: () => context.go('/staff'),
                ),
                KpiCard(
                  title: "Today's Appointments",
                  value: '$todaysAppointments',
                  subtitle: '${filteredAppointments.length} total scheduled',
                  trend: '+6%',
                  icon: Icons.calendar_today_outlined,
                  accentColor: AppColors.secondary,
                  onTap: () => context.go('/appointments'),
                ),
                KpiCard(
                  title: 'Monthly Revenue',
                  value: AppFormatters.inrCompact(monthlyRevenue),
                  subtitle: AppFormatters.inr(monthlyRevenue),
                  trend: '+8.4%',
                  icon: Icons.currency_rupee,
                  accentColor: AppColors.primary,
                  onTap: () => context.go('/billing'),
                ),
                KpiCard(
                  title: 'Outstanding Payments',
                  value: AppFormatters.inr(outstandingPayments),
                  subtitle: '${filteredInvoices.where((i) => i.balanceDue > 0).length} open invoices',
                  trend: 'Follow-up',
                  trendPositive: false,
                  icon: Icons.pending_actions_outlined,
                  accentColor: AppColors.warning,
                  onTap: () => context.go('/billing'),
                ),
                KpiCard(
                  title: 'New Enquiries',
                  value: '$totalEnquiries',
                  subtitle: 'This month across centres',
                  trend: '+12%',
                  icon: Icons.person_add_alt_1_outlined,
                  accentColor: AppColors.accent,
                  onTap: () => context.go('/children'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Charts Row 1: Monthly Revenue + Branch-wise Performance
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: _MonthlyRevenueChartCard(branchKey: selectedBranchId),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 5,
                    child: _BranchPerformanceChartCard(branches: branches),
                  ),
                ],
              )
            else ...[
              _MonthlyRevenueChartCard(branchKey: selectedBranchId),
              const SizedBox(height: 16),
              _BranchPerformanceChartCard(branches: branches),
            ],

            const SizedBox(height: 16),

            // Charts Row 2: New Child Registrations + Appointment Statistics + Therapy Session Statistics
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: _NewRegistrationsChartCard(branchKey: selectedBranchId),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 4,
                    child: _AppointmentStatsChartCard(appointments: filteredAppointments),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 5,
                    child: _TherapySessionStatsChartCard(appointments: filteredAppointments),
                  ),
                ],
              )
            else ...[
              _NewRegistrationsChartCard(branchKey: selectedBranchId),
              const SizedBox(height: 16),
              _AppointmentStatsChartCard(appointments: filteredAppointments),
              const SizedBox(height: 16),
              _TherapySessionStatsChartCard(appointments: filteredAppointments),
            ],

            const SizedBox(height: 24),

            // Structured Developmental Outcomes & Care Focus
            if (isDesktop)
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: DevelopmentalDomainProgressCard(
                      title: 'Centre-Wide Developmental Outcomes',
                      subtitle: 'Aggregate baseline → current therapy milestone progress across active children',
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    flex: 5,
                    child: CareFocusRecommendationsCard(
                      title: 'Clinical Quality & Care Focus',
                      subtitle: 'Priority therapy workflow recommendations across branches',
                    ),
                  ),
                ],
              )
            else ...[
              const DevelopmentalDomainProgressCard(
                title: 'Centre-Wide Developmental Outcomes',
                subtitle: 'Aggregate baseline → current therapy milestone progress across active children',
              ),
              const SizedBox(height: 16),
              const CareFocusRecommendationsCard(
                title: 'Clinical Quality & Care Focus',
                subtitle: 'Priority therapy workflow recommendations across branches',
              ),
            ],
            const SizedBox(height: 16),
            const ClinicMediaPreviewStrip(),
            const SizedBox(height: 24),

            // Bottom Section: Branch Overview + Recent Activity Logs
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: _BranchOverviewPanel(
                      branches: filteredBranches,
                      allChildren: allChildren,
                      allStaff: allStaff,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 5,
                    child: _RecentActivityPanel(logs: activityLogs),
                  ),
                ],
              )
            else ...[
              _BranchOverviewPanel(
                branches: filteredBranches,
                allChildren: allChildren,
                allStaff: allStaff,
              ),
              const SizedBox(height: 16),
              _RecentActivityPanel(logs: activityLogs),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget chart;
  final double height;

  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.chart,
    this.height = 220,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(subtitle, style: theme.textTheme.bodySmall),
            const SizedBox(height: 20),
            SizedBox(height: height, child: chart),
          ],
        ),
      ),
    );
  }
}

class _MonthlyRevenueChartCard extends StatelessWidget {
  final String branchKey;

  const _MonthlyRevenueChartCard({required this.branchKey});

  @override
  Widget build(BuildContext context) {
    final values = MockData.monthlyRevenueSeries[branchKey] ??
        MockData.monthlyRevenueSeries['all']!;
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    final spots = <FlSpot>[
      for (int i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i] / 100000),
    ];

    return _ChartCard(
      title: 'Monthly Revenue (INR)',
      subtitle: '6-month revenue trajectory in Lakhs (₹L)',
      chart: LineChart(
        LineChartData(
          minY: 0,
          maxY: (maxVal / 100000) * 1.2,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: AppColors.border.withValues(alpha: 0.7),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                getTitlesWidget: (val, _) => Text(
                  '₹${val.toStringAsFixed(1)}L',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, _) {
                  final idx = val.toInt();
                  if (idx < 0 || idx >= MockData.trendMonths.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      MockData.trendMonths[idx],
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppColors.primary,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BranchPerformanceChartCard extends StatelessWidget {
  final List<Branch> branches;

  const _BranchPerformanceChartCard({required this.branches});

  @override
  Widget build(BuildContext context) {
    final maxRev = branches.isEmpty
        ? 5.0
        : branches.map((b) => b.monthlyRevenue / 100000).reduce((a, b) => a > b ? a : b);

    return _ChartCard(
      title: 'Branch-wise Performance',
      subtitle: 'Monthly revenue vs target (₹ Lakhs)',
      chart: BarChart(
        BarChartData(
          maxY: maxRev * 1.3 + 1,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: AppColors.border.withValues(alpha: 0.7),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (v, _) => Text(
                  '₹${v.toStringAsFixed(0)}L',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i >= branches.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      branches[i].name,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (int i = 0; i < branches.length; i++)
              BarChartGroupData(
                x: i,
                barsSpace: 6,
                barRods: [
                  BarChartRodData(
                    toY: branches[i].monthlyRevenue / 100000,
                    color: AppColors.primary,
                    width: 16,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  BarChartRodData(
                    toY: branches[i].monthlyTarget / 100000,
                    color: AppColors.secondary.withValues(alpha: 0.35),
                    width: 16,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _NewRegistrationsChartCard extends StatelessWidget {
  final String branchKey;

  const _NewRegistrationsChartCard({required this.branchKey});

  @override
  Widget build(BuildContext context) {
    final counts = MockData.monthlyRegistrationsSeries[branchKey] ??
        MockData.monthlyRegistrationsSeries['all']!;
    final maxCount = counts.reduce((a, b) => a > b ? a : b);

    return _ChartCard(
      title: 'New Child Registrations',
      subtitle: 'Monthly onboarded children',
      height: 200,
      chart: BarChart(
        BarChartData(
          maxY: (maxCount + 4).toDouble(),
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (v, _) => Text(
                  '${v.toInt()}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i >= MockData.trendMonths.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      MockData.trendMonths[i],
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (int i = 0; i < counts.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: counts[i].toDouble(),
                    color: AppColors.secondary,
                    width: 14,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentStatsChartCard extends StatelessWidget {
  final List<Appointment> appointments;

  const _AppointmentStatsChartCard({required this.appointments});

  @override
  Widget build(BuildContext context) {
    final completed = appointments.where((a) => a.status == AppointmentStatus.completed).length;
    final scheduled = appointments.where((a) => a.status == AppointmentStatus.scheduled).length;
    final active = appointments
        .where((a) =>
            a.status == AppointmentStatus.checkedIn ||
            a.status == AppointmentStatus.inProgress)
        .length;
    final cancelled = appointments
        .where((a) =>
            a.status == AppointmentStatus.cancelled ||
            a.status == AppointmentStatus.noShow)
        .length;

    return _ChartCard(
      title: 'Appointment Statistics',
      subtitle: 'Status breakdown (${appointments.length} total)',
      height: 200,
      chart: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 36,
                sectionsSpace: 2,
                sections: [
                  PieChartSectionData(
                    value: completed == 0 ? 1 : completed.toDouble(),
                    color: AppColors.success,
                    title: '$completed',
                    radius: 42,
                    titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                  PieChartSectionData(
                    value: scheduled == 0 ? 1 : scheduled.toDouble(),
                    color: AppColors.secondary,
                    title: '$scheduled',
                    radius: 42,
                    titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                  PieChartSectionData(
                    value: active == 0 ? 0.5 : active.toDouble(),
                    color: AppColors.accent,
                    title: '$active',
                    radius: 42,
                    titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                  PieChartSectionData(
                    value: cancelled == 0 ? 0.5 : cancelled.toDouble(),
                    color: AppColors.error,
                    title: '$cancelled',
                    radius: 42,
                    titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LegendDot(color: AppColors.success, label: 'Completed ($completed)'),
              const SizedBox(height: 8),
              _LegendDot(color: AppColors.secondary, label: 'Scheduled ($scheduled)'),
              const SizedBox(height: 8),
              _LegendDot(color: AppColors.accent, label: 'In Clinic ($active)'),
              const SizedBox(height: 8),
              _LegendDot(color: AppColors.error, label: 'Cancelled ($cancelled)'),
            ],
          ),
        ],
      ),
    );
  }
}

class _TherapySessionStatsChartCard extends StatelessWidget {
  final List<Appointment> appointments;

  const _TherapySessionStatsChartCard({required this.appointments});

  @override
  Widget build(BuildContext context) {
    final shortLabels = ['Speech', 'OT', 'ABA', 'Psych', 'Sp. Ed', 'Early'];
    final counts = AppConstants.therapyCategories.map((cat) {
      return appointments.where((a) => a.therapyType == cat).length;
    }).toList();
    final maxCount = counts.fold<int>(4, (m, c) => c > m ? c : m);

    return _ChartCard(
      title: 'Therapy Session Statistics',
      subtitle: 'Sessions by therapy discipline',
      height: 200,
      chart: BarChart(
        BarChartData(
          maxY: (maxCount + 3).toDouble(),
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 26,
                getTitlesWidget: (v, _) => Text(
                  '${v.toInt()}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i >= shortLabels.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      shortLabels[i],
                      style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (int i = 0; i < counts.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: counts[i].toDouble(),
                    color: AppColors.chartPalette[i % AppColors.chartPalette.length],
                    width: 16,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _BranchOverviewPanel extends StatelessWidget {
  final List<Branch> branches;
  final List<ChildRecord> allChildren;
  final List<dynamic> allStaff;

  const _BranchOverviewPanel({
    required this.branches,
    required this.allChildren,
    required this.allStaff,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Centres Overview',
              subtitle: 'Live metrics across Bright Steps locations',
              trailing: TextButton(
                onPressed: () => context.go('/branches'),
                child: const Text('View All'),
              ),
            ),
            const SizedBox(height: 12),
            ...branches.map((branch) {
              final childCount =
                  allChildren.where((c) => c.branchId == branch.id).length;
              final pct = branch.monthlyTarget > 0
                  ? (branch.monthlyRevenue / branch.monthlyTarget).clamp(0.0, 1.0)
                  : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.business, size: 18, color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${branch.name} (${branch.code})',
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                                ),
                                Text(
                                  'Manager: ${branch.managerName} • $childCount children',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          StatusBadge.fromStatus(branch.isActive ? 'Active' : 'Inactive'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Revenue: ${AppFormatters.inr(branch.monthlyRevenue)}',
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Target: ${AppFormatters.inr(branch.monthlyTarget)} (${(pct * 100).round()}%)',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: pct,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(6),
                        color: AppColors.primary,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _RecentActivityPanel extends StatelessWidget {
  final List<dynamic> logs;

  const _RecentActivityPanel({required this.logs});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'System Activity Logs',
              subtitle: 'Latest operational & clinical updates',
            ),
            const SizedBox(height: 12),
            ...logs.take(5).map((log) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.14),
                  child: const Icon(Icons.history, size: 18, color: AppColors.secondary),
                ),
                title: Text(
                  log.action,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  '${log.actorName} (${log.actorRole}) • ${log.branchName} • ${AppFormatters.dateTime(log.timestamp)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
