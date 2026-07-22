import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/booking.dart';
import '../../models/user_profile.dart';
import '../../models/discount.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../services/admin_service.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _currentIndex = 0;
  final _discountsKey = GlobalKey<DiscountsTabState>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final exit = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Exit App?'),
            content: const Text('Are you sure you want to close the app?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('No'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Yes, Exit'),
              ),
            ],
          ),
        );
        if (exit == true && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Panel'),
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Logout?'),
                    content: const Text('Are you sure you want to log out?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;
                await AuthService.signOut();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: [
            const _BookingsTab(),
            const _UsersTab(),
            _DiscountsTab(key: _discountsKey),
          ],
        ),
        floatingActionButton: _currentIndex == 2
            ? FloatingActionButton(
                onPressed: () => _discountsKey.currentState?.showCreateDialog(),
                child: const Icon(Icons.add),
              )
            : null,
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFD6EAF8),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            height: 65,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.book_online_outlined),
                selectedIcon: Icon(Icons.book_online, color: Color(0xFF1A5276)),
                label: 'Bookings',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people, color: Color(0xFF1A5276)),
                label: 'Users',
              ),
              NavigationDestination(
                icon: Icon(Icons.local_offer_outlined),
                selectedIcon: Icon(Icons.local_offer, color: Color(0xFF1A5276)),
                label: 'Discounts',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingsTab extends StatefulWidget {
  const _BookingsTab();

  @override
  State<_BookingsTab> createState() => _BookingsTabState();
}

class _BookingsTabState extends State<_BookingsTab> {
  List<Booking> _bookings = [];
  bool _loading = true;
  String _statusFilter = 'all';
  String _locationFilter = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final b = await BookingService.getAllBookings();
      setState(() { _bookings = b; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  List<Booking> get _filtered {
    return _bookings.where((b) {
      final statusOk = _statusFilter == 'all' || b.status == _statusFilter;
      final locationOk = _locationFilter == 'all' || b.room?.location == _locationFilter;
      return statusOk && locationOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _load,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    children: [
                      _Stat('Total', _bookings.length, Colors.blueGrey, Icons.list_alt),
                      const SizedBox(width: 8),
                      _Stat('Pending', _bookings.where((b) => b.status == 'pending').length, Colors.orange, Icons.hourglass_top),
                      const SizedBox(width: 8),
                      _Stat('Confirmed', _bookings.where((b) => b.status == 'confirmed').length, Colors.green, Icons.check_circle),
                      const SizedBox(width: 8),
                      _Stat('Cancelled', _bookings.where((b) => b.status == 'cancelled' || b.status == 'rejected').length, Colors.red, Icons.cancel),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      for (final e in [('all', 'All'), ('pending', 'Pending'), ('confirmed', 'Confirmed'), ('cancelled', 'Cancelled'), ('rejected', 'Rejected')])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(e.$2),
                            selected: _statusFilter == e.$1,
                            onSelected: (_) => setState(() => _statusFilter = e.$1),
                            selectedColor: const Color(0xFF1A5276),
                            labelStyle: TextStyle(color: _statusFilter == e.$1 ? Colors.white : Colors.black87),
                            checkmarkColor: Colors.white,
                          ),
                        ),
                      const SizedBox(width: 8),
                      Container(width: 1, height: 24, color: Colors.grey.shade300),
                      const SizedBox(width: 8),
                      for (final e in [('all', 'Both'), ('kaghan', 'Kaghan'), ('shogran', 'Shogran')])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(e.$2),
                            selected: _locationFilter == e.$1,
                            onSelected: (_) => setState(() => _locationFilter = e.$1),
                            selectedColor: Colors.teal,
                            labelStyle: TextStyle(color: _locationFilter == e.$1 ? Colors.white : Colors.black87),
                            checkmarkColor: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: _filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox, size: 48, color: Colors.grey.shade300),
                              const SizedBox(height: 10),
                              const Text('No bookings found', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          itemCount: _filtered.length,
                          itemBuilder: (context, i) {
                            final b = _filtered[i];
                            return _BookingCard(
                              booking: b,
                              onTap: () async {
                                await context.push('/admin/booking', extra: b);
                                _load();
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;
  const _Stat(this.label, this.count, this.color, this.icon);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.15)),
          ),
          child: Column(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(height: 4),
              Text('$count', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
              Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
            ],
          ),
        ),
      );
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;
  const _BookingCard({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (Color sc, String sl) = switch (booking.status) {
      'confirmed' => (Colors.green, 'Confirmed'),
      'cancelled' => (Colors.red, 'Cancelled'),
      'rejected' => (Colors.red, 'Rejected'),
      _ => (Colors.orange, 'Pending'),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.room?.name ?? 'Room', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    if (booking.userProfile != null) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(Icons.person_outline, size: 13, color: Colors.grey.shade500),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '${booking.userProfile!.fullName} · ${booking.userProfile!.email}',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      booking.room != null
                          ? '${booking.room!.locationLabel} · ${booking.room!.categoryLabel}'
                          : '',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          '${_d(booking.checkIn)} → ${_d(booking.checkOut)}  (${booking.nights}n)',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: sc.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sc.withValues(alpha: 0.3)),
                    ),
                    child: Text(sl, style: TextStyle(fontSize: 11, color: sc, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Rs ${booking.totalPrice.toInt()}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A5276), fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _d(DateTime d) => '${d.day}/${d.month}/${d.year % 100}';
}

class _UsersTab extends StatefulWidget {
  const _UsersTab();

  @override
  State<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<_UsersTab> {
  List<UserProfile> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final u = await AdminService.getAllProfiles();
      setState(() { _users = u; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _editRole(UserProfile user) async {
    String selectedRole = user.role;
    String? selectedBranch = user.branch;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text('Edit: ${user.fullName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Role', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              for (final role in ['user', 'manager', 'admin'])
                RadioListTile<String>(
                  title: Text(role[0].toUpperCase() + role.substring(1)),
                  value: role,
                  groupValue: selectedRole,
                  onChanged: (v) => setDlgState(() {
                    selectedRole = v!;
                    if (v != 'manager') selectedBranch = null;
                  }),
                  dense: true,
                  activeColor: const Color(0xFF1A5276),
                ),
              if (selectedRole == 'manager') ...[
                const Divider(),
                const Text('Branch', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final branch in ['kaghan', 'shogran'])
                  RadioListTile<String>(
                    title: Text(branch[0].toUpperCase() + branch.substring(1)),
                    value: branch,
                    groupValue: selectedBranch,
                    onChanged: (v) => setDlgState(() => selectedBranch = v),
                    dense: true,
                    activeColor: const Color(0xFF1A5276),
                  ),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (selectedRole == 'manager' && selectedBranch == null) return;
                Navigator.pop(ctx);
                await AdminService.updateUserRole(
                  userId: user.id,
                  role: selectedRole,
                  branch: selectedBranch,
                );
                _load();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _users.length,
              itemBuilder: (context, i) {
                final user = _users[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: const Color(0xFFEBF5FB),
                          child: Text(
                            user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
                            style: const TextStyle(
                              color: Color(0xFF1A5276),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              const SizedBox(height: 2),
                              Text(user.email, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _RoleBadge(user.role),
                                  if (user.branch != null) ...[
                                    const SizedBox(width: 6),
                                    _RoleBadge(user.branch!, color: Colors.teal),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF5FB),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.edit, color: Color(0xFF1A5276), size: 18),
                          ),
                          onPressed: () => _editRole(user),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
  }
}

class _RoleBadge extends StatelessWidget {
  final String label;
  final Color? color;
  const _RoleBadge(this.label, {this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? (label == 'admin' ? Colors.red : label == 'manager' ? Colors.purple : Colors.blueGrey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.withValues(alpha: 0.3)),
      ),
      child: Text(
        label[0].toUpperCase() + label.substring(1),
        style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _DiscountsTab extends StatefulWidget {
  const _DiscountsTab({super.key});

  @override
  DiscountsTabState createState() => DiscountsTabState();
}

class DiscountsTabState extends State<_DiscountsTab> {
  List<Discount> _discounts = [];
  bool _loading = true;
  final _dateFmt = DateFormat('MMM d, y');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final d = await AdminService.getAllDiscounts();
      setState(() { _discounts = d; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _showCreateDialog() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final pctCtrl = TextEditingController();
    DateTime? validFrom;
    DateTime? validUntil;
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('New Discount'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: 'Description (optional)'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: pctCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Discount %', suffixText: '%'),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 1 || n > 100) return '1–100 only';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final d = await showDatePicker(
                              context: ctx,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 730)),
                            );
                            if (d != null) setDlgState(() => validFrom = d);
                          },
                          child: Text(
                            validFrom == null ? 'From date' : _dateFmt.format(validFrom!),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final d = await showDatePicker(
                              context: ctx,
                              initialDate: validFrom ?? DateTime.now(),
                              firstDate: validFrom ?? DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 730)),
                            );
                            if (d != null) setDlgState(() => validUntil = d);
                          },
                          child: Text(
                            validUntil == null ? 'Until date' : _dateFmt.format(validUntil!),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                if (validFrom == null || validUntil == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select both dates')),
                  );
                  return;
                }
                Navigator.pop(ctx);
                await AdminService.createDiscount(
                  title: titleCtrl.text.trim(),
                  description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
                  discountPercentage: int.parse(pctCtrl.text),
                  validFrom: validFrom!,
                  validUntil: validUntil!,
                );
                _load();
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(Discount d) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Discount?'),
        content: Text('Delete "${d.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await AdminService.deleteDiscount(d.id);
    _load();
  }

  void showCreateDialog() => _showCreateDialog();

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _load,
            child: _discounts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.local_offer, size: 48, color: Colors.grey.shade300),
                          const SizedBox(height: 12),
                          const Text(
                            'No discounts yet.\nTap + to add one.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                      itemCount: _discounts.length,
                      itemBuilder: (context, i) {
                        final d = _discounts[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    gradient: d.isActive
                                        ? const LinearGradient(
                                            colors: [Color(0xFF1A5276), Color(0xFF2980B9)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          )
                                        : null,
                                    color: d.isActive ? null : Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${d.discountPercentage}%',
                                        style: TextStyle(
                                          color: d.isActive ? Colors.white : Colors.grey,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        'OFF',
                                        style: TextStyle(
                                          color: d.isActive ? Colors.white70 : Colors.grey,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(d.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                      if (d.description != null)
                                        Text(d.description!, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${_dateFmt.format(d.validFrom)} – ${_dateFmt.format(d.validUntil)}',
                                        style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    Switch(
                                      value: d.isActive,
                                      onChanged: (v) async {
                                        await AdminService.toggleDiscount(d.id, v);
                                        _load();
                                      },
                                      activeColor: const Color(0xFF1A5276),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                      onPressed: () => _delete(d),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            );
  }
}
