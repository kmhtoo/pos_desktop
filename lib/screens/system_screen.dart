import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pos_provider.dart';
import '../models/shift.dart';
import '../services/receipt_printer.dart';

class SystemScreen extends StatelessWidget {
  const SystemScreen({super.key});

  String _fmt(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
        title: const Text(
          'System Info',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFF334155)),
        ),
      ),
      body: Consumer<PosProvider>(
        builder: (context, provider, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: wide ? 32 : 16,
                      vertical: wide ? 28 : 20,
                    ),
                    children: [
                      _SystemOverview(provider: provider),
                      const SizedBox(height: 28),
                      if (wide)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _DashboardSectionHeading(
                                    icon: Icons.store_outlined,
                                    title: 'Business day',
                                    description:
                                        'Manage today’s trading session.',
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: _DashboardSectionHeading(
                                    icon: Icons.schedule_outlined,
                                    title: 'Current shift',
                                    description:
                                        'Open, review, or close a cashier shift.',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 300,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: _BusinessDayCard(
                                      key: const ValueKey('business-day-card'),
                                      provider: provider,
                                      fmt: _fmt,
                                      fillActions: true,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: _ShiftCard(
                                      key: const ValueKey('current-shift-card'),
                                      provider: provider,
                                      fmt: _fmt,
                                      fillActions: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _DashboardSection(
                          icon: Icons.store_outlined,
                          title: 'Business day',
                          description: 'Manage today’s trading session.',
                          child: _BusinessDayCard(
                            provider: provider,
                            fmt: _fmt,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _DashboardSection(
                          icon: Icons.schedule_outlined,
                          title: 'Current shift',
                          description:
                              'Open, review, or close a cashier shift.',
                          child: _ShiftCard(provider: provider, fmt: _fmt),
                        ),
                      ],
                      const SizedBox(height: 28),
                      _DashboardSection(
                        icon: Icons.tune,
                        title: 'App settings',
                        description:
                            'Customize checkout behavior and receipt details.',
                        child: _AppSettingsCard(provider: provider),
                      ),
                      const SizedBox(height: 24),
                      _DashboardSection(
                        icon: Icons.print_outlined,
                        title: 'Printers',
                        description:
                            'Discover devices, assign printer roles, and test connections.',
                        child: _PrinterSettingsCard(provider: provider),
                      ),
                      if (provider.todayShifts.any((s) => !s.isOpen)) ...[
                        const SizedBox(height: 24),
                        _DashboardSection(
                          icon: Icons.history,
                          title: 'Completed shifts',
                          description: 'Activity recorded earlier today.',
                          child: Column(
                            children: provider.todayShifts
                                .where((s) => !s.isOpen)
                                .map(
                                  (s) => _PastShiftTile(
                                    shift: s,
                                    receiptCount: provider.shiftReceiptCountFor(
                                      s.id,
                                    ),
                                    totalSales: provider.shiftTotalSalesFor(
                                      s.id,
                                    ),
                                    fmt: _fmt,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _SystemOverview extends StatelessWidget {
  const _SystemOverview({required this.provider});

  final PosProvider provider;

  @override
  Widget build(BuildContext context) {
    final dayOpen = provider.hasActiveBusinessDay;
    final shiftOpen = provider.hasActiveShift;
    final userName = provider.currentUser?.name;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E293B), Color(0xFF172B3B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF14B8A6).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.point_of_sale,
              color: Color(0xFF2DD4BF),
              size: 28,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName == null
                      ? 'Point of sale setup'
                      : 'Welcome, $userName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Manage your business day, shifts, and devices.',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatusPill(
                      label: dayOpen ? 'Day open' : 'Day closed',
                      isActive: dayOpen,
                    ),
                    _StatusPill(
                      label: shiftOpen ? 'Shift open' : 'No active shift',
                      isActive: shiftOpen,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.isActive});

  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? const Color(0xFF34D399) : const Color(0xFF94A3B8);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? Icons.check_circle : Icons.circle_outlined,
            color: color,
            size: 13,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardSection extends StatelessWidget {
  const _DashboardSection({
    required this.icon,
    required this.title,
    required this.description,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DashboardSectionHeading(
          icon: icon,
          title: title,
          description: description,
        ),
        child,
      ],
    );
  }
}

class _DashboardSectionHeading extends StatelessWidget {
  const _DashboardSectionHeading({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2DD4BF), size: 18),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFFE2E8F0),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessDayCard extends StatelessWidget {
  const _BusinessDayCard({
    super.key,
    required this.provider,
    required this.fmt,
    this.fillActions = false,
  });
  final PosProvider provider;
  final String Function(DateTime) fmt;
  final bool fillActions;

  @override
  Widget build(BuildContext context) {
    final bd = provider.currentBusinessDay;
    final isOpen = provider.hasActiveBusinessDay;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOpen ? const Color(0xFF14B8A6) : const Color(0xFF334155),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isOpen
                      ? const Color(0xFF22C55E)
                      : const Color(0xFF475569),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isOpen ? 'OPEN' : 'CLOSED',
                style: TextStyle(
                  color: isOpen
                      ? const Color(0xFF22C55E)
                      : const Color(0xFF64748B),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              if (bd != null)
                Text(
                  bd.id,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (bd == null)
            const Text(
              'No business day open',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
            )
          else ...[
            _InfoRow(
              label: 'Opened',
              value: '${fmt(bd.openedAt)} by ${bd.openedByName}',
            ),
            if (!isOpen && bd.closedAt != null)
              _InfoRow(
                label: 'Closed',
                value: '${fmt(bd.closedAt!)} by ${bd.closedByName ?? '—'}',
              ),
          ],
          if (fillActions) const Spacer(),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: isOpen
                ? OutlinedButton.icon(
                    key: const ValueKey('business-day-action'),
                    onPressed: () => _confirmCloseDay(context, provider),
                    icon: const Icon(Icons.lock_outline, size: 16),
                    label: const Text('Close Business Day'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      side: const BorderSide(color: Color(0xFFEF4444)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: () => _confirmOpenDay(context, provider),
                    icon: const Icon(Icons.lock_open, size: 16),
                    label: const Text('Open Business Day'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF14B8A6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _confirmOpenDay(BuildContext context, PosProvider provider) {
    final user = provider.currentUser;
    if (user == null) return;
    showDialog(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: 'Open Business Day?',
        icon: Icons.store_outlined,
        iconColor: const Color(0xFF14B8A6),
        message:
            'This will start a new business day. Any previous session data will be cleared.',
        confirmLabel: 'Open Day',
        confirmColor: const Color(0xFF14B8A6),
        onConfirm: () => provider.openBusinessDay(user),
      ),
    );
  }

  void _confirmCloseDay(BuildContext context, PosProvider provider) {
    final user = provider.currentUser;
    if (user == null) return;
    if (provider.hasActiveShift) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Close the active shift before closing the business day.',
          ),
          backgroundColor: Color(0xFFEF4444),
          duration: Duration(seconds: 5),
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: 'Close Business Day?',
        icon: Icons.lock_outline,
        iconColor: const Color(0xFFEF4444),
        message:
            'The business day will be closed. No further orders can be taken until a new day is opened.',
        details: [
          _ConfirmDialogDetail(
            label: 'Day',
            value: provider.currentBusinessDay?.id ?? '—',
          ),
          _ConfirmDialogDetail(
            label: 'Shifts Done',
            value: provider.todayShifts
                .where((shift) => !shift.isOpen)
                .length
                .toString(),
          ),
        ],
        warningMessage:
            'Make sure all takings are reviewed before ending the business day.',
        confirmLabel: 'Close Day',
        confirmColor: const Color(0xFFEF4444),
        onConfirm: () => provider.closeBusinessDay(user),
      ),
    );
  }
}

class _ShiftCard extends StatelessWidget {
  const _ShiftCard({
    super.key,
    required this.provider,
    required this.fmt,
    this.fillActions = false,
  });
  final PosProvider provider;
  final String Function(DateTime) fmt;
  final bool fillActions;

  @override
  Widget build(BuildContext context) {
    final shift = provider.currentShift;
    final hasDay = provider.hasActiveBusinessDay;
    final hasShift = provider.hasActiveShift;
    final available = provider.availableShiftTypes;
    final suspendedCount = provider.suspendedOrderCount;

    if (!hasDay) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, color: Color(0xFF64748B), size: 18),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Open a business day first',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasShift ? const Color(0xFF14B8A6) : const Color(0xFF334155),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (shift != null) ...[
            Row(
              children: [
                Text(shift.emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shift.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      hasShift ? 'OPEN' : 'CLOSED',
                      style: TextStyle(
                        color: hasShift
                            ? const Color(0xFF22C55E)
                            : const Color(0xFF64748B),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(
              label: 'Opened',
              value: '${fmt(shift.openedAt)} by ${shift.openedByName}',
            ),
            if (!hasShift && shift.closedAt != null)
              _InfoRow(
                label: 'Closed',
                value:
                    '${fmt(shift.closedAt!)} by ${shift.closedByName ?? '—'}',
              ),
            _InfoRow(
              label: 'Receipts',
              value:
                  '${provider.shiftReceiptCount} · \$${provider.shiftTotalSales.toStringAsFixed(2)}',
            ),
          ],
          if (!hasShift) ...[
            if (fillActions) const Spacer(),
            if (shift != null) const SizedBox(height: 14),
            if (available.isEmpty)
              const Text(
                'All shifts for today have been completed.',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
              )
            else ...[
              if (shift == null)
                const Text(
                  'No active shift',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              const SizedBox(height: 10),
              const Text(
                'Open a new shift:',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: available.map((type) {
                  return ElevatedButton.icon(
                    onPressed: () => _confirmOpenShift(context, provider, type),
                    icon: Text(
                      type.emoji,
                      style: const TextStyle(fontSize: 14),
                    ),
                    label: Text(type.label),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF14B8A6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
          if (hasShift) ...[
            if (fillActions) const Spacer(),
            if (suspendedCount > 0) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  '$suspendedCount saved order${suspendedCount == 1 ? '' : 's'} must be resumed or deleted before closing this shift.',
                  style: const TextStyle(
                    color: Color(0xFFFCD34D),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey('current-shift-action'),
                onPressed: suspendedCount > 0
                    ? () => _showSuspendedOrdersBlockMessage(
                        context,
                        suspendedCount,
                      )
                    : () => _confirmCloseShift(context, provider, shift!),
                icon: const Icon(Icons.stop_circle_outlined, size: 16),
                label: Text(
                  suspendedCount > 0
                      ? 'Clear Saved Orders First'
                      : 'Close Shift',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                  side: const BorderSide(color: Color(0xFFEF4444)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _confirmOpenShift(
    BuildContext context,
    PosProvider provider,
    ShiftType type,
  ) {
    final user = provider.currentUser;
    if (user == null) return;
    showDialog(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: 'Open ${type.label} Shift?',
        icon: Icons.schedule,
        iconColor: const Color(0xFF14B8A6),
        message:
            'Start the ${type.label} shift. Orders can be taken once the shift is open.',
        confirmLabel: 'Open Shift',
        confirmColor: const Color(0xFF14B8A6),
        onConfirm: () => provider.openShift(type, user),
      ),
    );
  }

  void _confirmCloseShift(
    BuildContext context,
    PosProvider provider,
    Shift shift,
  ) {
    final user = provider.currentUser;
    if (user == null) return;
    if (provider.suspendedOrderCount > 0) {
      _showSuspendedOrdersBlockMessage(context, provider.suspendedOrderCount);
      return;
    }
    final count = provider.shiftReceiptCount;
    final total = provider.shiftTotalSales;
    showDialog(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: 'Close ${provider.currentShift!.name} Shift?',
        icon: Icons.stop_circle_outlined,
        iconColor: const Color(0xFFEF4444),
        message: 'No orders can be taken after closing this shift.',
        details: [
          _ConfirmDialogDetail(label: 'Shift', value: shift.name),
          _ConfirmDialogDetail(label: 'Receipts', value: count.toString()),
          _ConfirmDialogDetail(
            label: 'Sales',
            value: '\$${total.toStringAsFixed(2)}',
          ),
        ],
        warningMessage:
            'Check the final totals carefully before you close the shift.',
        confirmLabel: 'Close Shift',
        confirmColor: const Color(0xFFEF4444),
        onConfirm: () => provider.closeShift(user),
      ),
    );
  }

  void _showSuspendedOrdersBlockMessage(BuildContext context, int count) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFF59E0B),
        duration: const Duration(seconds: 5),
        content: Text(
          'This shift still has $count saved order${count == 1 ? '' : 's'}. Clear them one by one in Current Order > Saved first.',
        ),
      ),
    );
  }
}

class _PastShiftTile extends StatelessWidget {
  const _PastShiftTile({
    required this.shift,
    required this.receiptCount,
    required this.totalSales,
    required this.fmt,
  });

  final Shift shift;
  final int receiptCount;
  final double totalSales;
  final String Function(DateTime) fmt;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          Text(shift.emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                shift.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Text(
                '${fmt(shift.openedAt)} – ${shift.closedAt != null ? fmt(shift.closedAt!) : '—'}',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${totalSales.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Color(0xFF14B8A6),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                '$receiptCount receipt${receiptCount != 1 ? 's' : ''}',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppSettingsCard extends StatelessWidget {
  const _AppSettingsCard({required this.provider});

  final PosProvider provider;

  String _cashDenominationLabel(double amount) {
    if (amount < 1) return '${(amount * 100).round()}¢';
    if (amount == amount.truncateToDouble()) return '\$${amount.toInt()}';
    return '\$${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          _SettingToggleTile(
            icon: Icons.animation_outlined,
            label: 'Page Transition Animation',
            description: 'Enable or disable page change animation.',
            value: provider.useAnimatedPageTransitions,
            onChanged: provider.setUseAnimatedPageTransitions,
          ),
          const Divider(color: Color(0xFF334155), height: 20),
          _ReceiptTemplateEditor(provider: provider),
          const Divider(color: Color(0xFF334155), height: 20),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Cash Denomination Settings',
              style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ...PosProvider.supportedCashDenominations.asMap().entries.map((
            entry,
          ) {
            final denomination = entry.value;
            return Padding(
              padding: EdgeInsets.only(
                bottom:
                    entry.key ==
                        PosProvider.supportedCashDenominations.length - 1
                    ? 0
                    : 8,
              ),
              child: _CashDenominationSettingTile(
                label: _cashDenominationLabel(denomination),
                isVisible: provider.isCashDenominationVisible(denomination),
                isEnabled: provider.isCashDenominationEnabled(denomination),
                onVisibleChanged: (value) =>
                    provider.setCashDenominationVisibility(denomination, value),
                onEnabledChanged: (value) =>
                    provider.setCashDenominationEnabled(denomination, value),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ReceiptTemplateEditor extends StatefulWidget {
  const _ReceiptTemplateEditor({required this.provider});

  final PosProvider provider;

  @override
  State<_ReceiptTemplateEditor> createState() => _ReceiptTemplateEditorState();
}

class _ReceiptTemplateEditorState extends State<_ReceiptTemplateEditor> {
  late final TextEditingController _nameController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _footerController;
  late final TextEditingController _footerNoteController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.provider.receiptBusinessName,
    );
    _subtitleController = TextEditingController(
      text: widget.provider.receiptSubtitle,
    );
    _addressController = TextEditingController(
      text: widget.provider.receiptBusinessAddress,
    );
    _phoneController = TextEditingController(
      text: widget.provider.receiptBusinessPhone,
    );
    _footerController = TextEditingController(
      text: widget.provider.receiptFooterMessage,
    );
    _footerNoteController = TextEditingController(
      text: widget.provider.receiptFooterNote,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subtitleController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _footerController.dispose();
    _footerNoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Receipt Template',
            style: TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _ReceiptTemplateField(
            label: 'Business Name',
            controller: _nameController,
          ),
          _ReceiptTemplateField(
            label: 'Subtitle',
            controller: _subtitleController,
          ),
          _ReceiptTemplateField(
            label: 'Address',
            controller: _addressController,
          ),
          _ReceiptTemplateField(label: 'Phone', controller: _phoneController),
          _ReceiptTemplateField(
            label: 'Footer Message',
            controller: _footerController,
          ),
          _ReceiptTemplateField(
            label: 'Footer Note',
            controller: _footerNoteController,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveTemplate,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF14B8A6),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              icon: const Icon(Icons.save_outlined, size: 16),
              label: const Text('Apply Receipt Template'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveTemplate() async {
    await widget.provider.saveReceiptTemplateSettings(
      ReceiptTemplateSettings(
        businessName: _nameController.text,
        receiptSubtitle: _subtitleController.text,
        businessAddress: _addressController.text,
        businessPhone: _phoneController.text,
        footerMessage: _footerController.text,
        footerNote: _footerNoteController.text,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Receipt template updated.'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

class _ReceiptTemplateField extends StatelessWidget {
  const _ReceiptTemplateField({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 12),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
          isDense: true,
          filled: true,
          fillColor: const Color(0xFF1E293B),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF334155)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF334155)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF14B8A6)),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
        ),
      ),
    );
  }
}

class _CashDenominationSettingTile extends StatelessWidget {
  const _CashDenominationSettingTile({
    required this.label,
    required this.isVisible,
    required this.isEnabled,
    required this.onVisibleChanged,
    required this.onEnabledChanged,
  });

  final String label;
  final bool isVisible;
  final bool isEnabled;
  final ValueChanged<bool> onVisibleChanged;
  final ValueChanged<bool> onEnabledChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text(
                'Show',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
              ),
              const SizedBox(width: 6),
              Switch(
                value: isVisible,
                activeThumbColor: const Color(0xFF14B8A6),
                activeTrackColor: const Color(
                  0xFF14B8A6,
                ).withValues(alpha: 0.4),
                onChanged: onVisibleChanged,
              ),
              const SizedBox(width: 12),
              const Text(
                'Enable',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
              ),
              const SizedBox(width: 6),
              Switch(
                value: isEnabled,
                activeThumbColor: const Color(0xFF14B8A6),
                activeTrackColor: const Color(
                  0xFF14B8A6,
                ).withValues(alpha: 0.4),
                onChanged: onEnabledChanged,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrinterSettingsCard extends StatelessWidget {
  const _PrinterSettingsCard({required this.provider});

  final PosProvider provider;

  String _roleLabel(PrinterRole role) {
    return switch (role) {
      PrinterRole.receipt => 'Receipt',
      PrinterRole.kitchen => 'Kitchen',
      PrinterRole.barcode => 'Barcode',
      PrinterRole.label => 'Label',
    };
  }

  String _typeLabel(PrinterConnectionType type) {
    return switch (type) {
      PrinterConnectionType.bluetooth => 'Bluetooth',
      PrinterConnectionType.tcpIp => 'TCP/IP',
      PrinterConnectionType.usb => 'USB',
    };
  }

  String _deviceLabel(PrinterDevice device) {
    if (device.connectionType == PrinterConnectionType.tcpIp &&
        device.port != null) {
      return '${device.name} • ${device.address}:${device.port}';
    }
    return '${device.name} • ${device.address}';
  }

  String _friendlyPrinterError(Object error, {required bool isConnectionTest}) {
    final message = error.toString().toLowerCase();
    if (message.contains('out of paper') ||
        message.contains('paper is near end')) {
      return isConnectionTest
          ? 'Printer is connected but not ready.\n'
                'Cause: paper roll issue detected.\n'
                'Try: load a new paper roll and close the cover firmly.\n'
                'Tell technician: paper sensor reported not ready.'
          : 'Could not send the test receipt.\n'
                'Cause: paper roll issue detected.\n'
                'Try: load a new paper roll and close the cover firmly.\n'
                'Tell technician: paper sensor reported not ready.';
    }
    if (message.contains('cutter') || message.contains('hardware error')) {
      return isConnectionTest
          ? 'Printer is connected but not ready.\n'
                'Cause: printer hardware error detected.\n'
                'Try: power cycle the printer and check cutter/cover status.\n'
                'Tell technician: printer reported hardware error.'
          : 'Could not send the test receipt.\n'
                'Cause: printer hardware error detected.\n'
                'Try: power cycle the printer and check cutter/cover status.\n'
                'Tell technician: printer reported hardware error.';
    }
    if (message.contains('operation not permitted') ||
        message.contains('not permitted')) {
      return 'Could not reach the printer.\n'
          'Cause: this device has not allowed printer access yet.\n'
          'Try: allow Local Network access for this app, then try again.\n'
          'Tell technician: local network permission blocked.';
    }
    if (message.contains('timed out') || message.contains('timeout')) {
      return isConnectionTest
          ? 'Could not reach the printer.\n'
                'Cause: the printer is taking too long to answer.\n'
                'Try: check printer power, paper, and Wi-Fi, then try again.\n'
                'Tell technician: printer not responding.'
          : 'Could not send the test receipt.\n'
                'Cause: the printer is taking too long to answer.\n'
                'Try: check printer power, paper, and Wi-Fi, then try again.\n'
                'Tell technician: printer not responding.';
    }
    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('connect')) {
      return isConnectionTest
          ? 'Could not reach the printer.\n'
                'Cause: the app cannot find the printer on the network.\n'
                'Try: make sure the printer is on, on the same Wi-Fi, and using the correct IP address.\n'
                'Tell technician: printer connection failed.'
          : 'Could not send the test receipt.\n'
                'Cause: the app cannot find the printer on the network.\n'
                'Try: make sure the printer is on, on the same Wi-Fi, and using the correct IP address.\n'
                'Tell technician: printer connection failed.';
    }
    return isConnectionTest
        ? 'Could not check the printer right now.\n'
              'Cause: the printer did not answer as expected.\n'
              'Try: wait a moment and try again.\n'
              'Tell technician: printer check failed.'
        : 'Could not print the test receipt right now.\n'
              'Cause: the printer did not answer as expected.\n'
              'Try: wait a moment and try again.\n'
              'Tell technician: test receipt failed.';
  }

  @override
  Widget build(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Printer Discovery & Assignment',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: provider.isDiscoveringPrinters
                    ? null
                    : () => provider.discoverPrinters(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0EA5E9),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  textStyle: const TextStyle(fontSize: 11),
                ),
                icon: provider.isDiscoveringPrinters
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.wifi_find, size: 14),
                label: const Text('Discover'),
              ),
            ],
          ),
          if (!provider.hasPrinterManager) ...[
            const SizedBox(height: 8),
            const Text(
              'Printer manager is not configured for this environment.',
              style: TextStyle(color: Color(0xFFEF4444), fontSize: 11),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            provider.discoveredPrinters.isEmpty
                ? 'No printers discovered yet.'
                : '${provider.discoveredPrinters.length} printer(s) discovered',
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap Test Connection to allow local network access for printer setup.',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 10),
          ),
          if (provider.hasPrinterManager) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Receipt Health Check Before Settle',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'When off, settlement skips pre-print status check for faster checkout.',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: provider.receiptPrinterHealthCheckEnabled,
                    activeThumbColor: const Color(0xFF14B8A6),
                    activeTrackColor: const Color(
                      0xFF14B8A6,
                    ).withValues(alpha: 0.4),
                    onChanged: (enabled) async {
                      try {
                        await provider.setReceiptPrinterHealthCheckEnabled(
                          enabled,
                        );
                      } catch (error) {
                        messenger.showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFFB91C1C),
                            content: Text(
                              'Could not save printer health-check setting: '
                              '$error',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          ...provider.printerRoles.map((role) {
            final assigned = provider.assignedPrinterForRole(role);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _roleLabel(role),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        if (assigned != null)
                          Text(
                            _typeLabel(assigned.connectionType),
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String?>(
                      initialValue:
                          assigned != null &&
                              provider.discoveredPrinters.any(
                                (p) => p.id == assigned.id,
                              )
                          ? assigned.id
                          : null,
                      dropdownColor: const Color(0xFF1E293B),
                      isExpanded: true,
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFF1E293B),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFF334155),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFF334155),
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Unassigned'),
                        ),
                        ...provider.discoveredPrinters.map(
                          (device) => DropdownMenuItem<String?>(
                            value: device.id,
                            child: Text(
                              _deviceLabel(device),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        if (assigned != null &&
                            !provider.discoveredPrinters.any(
                              (p) => p.id == assigned.id,
                            ))
                          DropdownMenuItem<String?>(
                            value: assigned.id,
                            child: Text(
                              '${_deviceLabel(assigned)} (auto-assigned)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: provider.hasPrinterManager
                          ? (value) {
                              if (value == null) {
                                provider.unassignPrinterRole(role);
                                return;
                              }
                              PrinterDevice? device;
                              for (final printer
                                  in provider.discoveredPrinters) {
                                if (printer.id == value) {
                                  device = printer;
                                  break;
                                }
                              }
                              if (device == null) return;
                              provider.assignPrinterRole(role, device);
                            }
                          : null,
                    ),
                    const SizedBox(height: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          assigned == null
                              ? 'No printer assigned'
                              : _deviceLabel(assigned),
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed:
                                  assigned == null ||
                                      !provider.hasPrinterManager
                                  ? null
                                  : () {
                                      provider
                                          .testPrinter(role)
                                          .then((_) {
                                            messenger.showSnackBar(
                                              SnackBar(
                                                duration: const Duration(
                                                  seconds: 4,
                                                ),
                                                content: Text(
                                                  'Test receipt sent to ${_roleLabel(role)} printer.',
                                                ),
                                              ),
                                            );
                                          })
                                          .catchError((error) {
                                            messenger.showSnackBar(
                                              SnackBar(
                                                backgroundColor: const Color(
                                                  0xFFB91C1C,
                                                ),
                                                duration: const Duration(
                                                  seconds: 5,
                                                ),
                                                content: Text(
                                                  _friendlyPrinterError(
                                                    error,
                                                    isConnectionTest: false,
                                                  ),
                                                ),
                                              ),
                                            );
                                          });
                                    },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF14B8A6),
                                side: const BorderSide(
                                  color: Color(0xFF14B8A6),
                                ),
                                textStyle: const TextStyle(fontSize: 11),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                              ),
                              child: const Text('Test Epson Print'),
                            ),
                            OutlinedButton(
                              onPressed:
                                  assigned == null ||
                                      !provider.hasPrinterManager
                                  ? null
                                  : () {
                                      provider
                                          .testPrinterConnection(role)
                                          .then((_) {
                                            messenger.showSnackBar(
                                              SnackBar(
                                                backgroundColor: const Color(
                                                  0xFF065F46,
                                                ),
                                                duration: const Duration(
                                                  seconds: 4,
                                                ),
                                                content: Text(
                                                  '${_roleLabel(role)} printer is ready.',
                                                ),
                                              ),
                                            );
                                          })
                                          .catchError((error) {
                                            messenger.showSnackBar(
                                              SnackBar(
                                                backgroundColor: const Color(
                                                  0xFFB91C1C,
                                                ),
                                                duration: const Duration(
                                                  seconds: 5,
                                                ),
                                                content: Text(
                                                  _friendlyPrinterError(
                                                    error,
                                                    isConnectionTest: true,
                                                  ),
                                                ),
                                              ),
                                            );
                                          });
                                    },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF38BDF8),
                                side: const BorderSide(
                                  color: Color(0xFF38BDF8),
                                ),
                                textStyle: const TextStyle(fontSize: 11),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                              ),
                              child: const Text('Test Connection'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SettingToggleTile extends StatelessWidget {
  const _SettingToggleTile({
    required this.icon,
    required this.label,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFF334155),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF94A3B8), size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: const Color(0xFF14B8A6),
          activeTrackColor: const Color(0xFF14B8A6).withValues(alpha: 0.4),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            '$label:',
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.message,
    required this.confirmLabel,
    required this.confirmColor,
    required this.onConfirm,
    this.details = const [],
    this.warningMessage,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final String message;
  final String confirmLabel;
  final Color confirmColor;
  final VoidCallback onConfirm;
  final List<_ConfirmDialogDetail> details;
  final String? warningMessage;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF334155)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: iconColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Icon(icon, color: iconColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: iconColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            confirmLabel,
                            style: TextStyle(
                              color: iconColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: details
                      .map(
                        (detail) => _ConfirmDialogMetric(
                          detail: detail,
                          accentColor: iconColor,
                        ),
                      )
                      .toList(),
                ),
              ],
              if (warningMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: iconColor.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: iconColor,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          warningMessage!,
                          style: TextStyle(
                            color: iconColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF94A3B8),
                        side: const BorderSide(color: Color(0xFF334155)),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: confirmColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmDialogDetail {
  const _ConfirmDialogDetail({required this.label, required this.value});

  final String label;
  final String value;
}

class _ConfirmDialogMetric extends StatelessWidget {
  const _ConfirmDialogMetric({required this.detail, required this.accentColor});

  final _ConfirmDialogDetail detail;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 106,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              detail.label,
              style: TextStyle(
                color: accentColor.withValues(alpha: 0.85),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              detail.value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
