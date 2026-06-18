import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/event_provider.dart';
import '../models/event.dart';

// Admin Panel Screen: Add, Edit, Delete events + analytics overview
class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminPanelBody();
  }
}

class AdminPanelBody extends StatelessWidget {
  const AdminPanelBody({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final eventProv = Provider.of<EventProvider>(context);
    final allEvents = eventProv.allEvents;

    // --- Analytics ---
    final totalEvents = allEvents.length;
    final totalTicketsSold = allEvents.fold<int>(0, (sum, e) => sum + e.bookedSlots);
    final totalRevenue = allEvents.fold<double>(
      0,
      (sum, e) => sum + (e.price * e.bookedSlots),
    );
    final soldOutCount = allEvents.where((e) => e.isSoldOut).length;

    return Scaffold(
      body: eventProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // -------- ANALYTICS ROW --------
                  Text(
                    'Overview',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.6,
                    children: [
                      _AnalyticsCard(
                        icon: Icons.event_rounded,
                        label: 'Total Events',
                        value: '$totalEvents',
                        color: theme.colorScheme.primary,
                      ),
                      _AnalyticsCard(
                        icon: Icons.local_activity_rounded,
                        label: 'Tickets Sold',
                        value: '$totalTicketsSold',
                        color: Colors.deepPurple,
                      ),
                      _AnalyticsCard(
                        icon: Icons.attach_money_rounded,
                        label: 'Revenue',
                        value: '\$${totalRevenue.toStringAsFixed(0)}',
                        color: Colors.green.shade600,
                      ),
                      _AnalyticsCard(
                        icon: Icons.block_rounded,
                        label: 'Sold Out',
                        value: '$soldOutCount',
                        color: Colors.redAccent,
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // -------- EVENTS LIST --------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Manage Events',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _openEventForm(context, null),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Event'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          textStyle: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  allEvents.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(40.0),
                            child: Text('No events yet. Tap "Add Event" to create one.'),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: allEvents.length,
                          itemBuilder: (context, idx) {
                            return _AdminEventTile(
                              event: allEvents[idx],
                              onEdit: () => _openEventForm(context, allEvents[idx]),
                              onDelete: () => _confirmDelete(context, allEvents[idx]),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }

  // Open add/edit form
  void _openEventForm(BuildContext context, Event? event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EventFormSheet(existingEvent: event),
    );
  }

  // Confirm before deleting
  void _confirmDelete(BuildContext context, Event event) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Event?'),
        content: Text('Are you sure you want to delete "${event.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Provider.of<EventProvider>(ctx, listen: false).deleteEvent(event.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('"${event.title}" deleted.'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ===================================================
// Analytics card widget
// ===================================================
class _AnalyticsCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _AnalyticsCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ===================================================
// Single event tile in admin list
// ===================================================
class _AdminEventTile extends StatelessWidget {
  final Event event;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AdminEventTile({
    required this.event,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final occupancy = event.totalSlots > 0
        ? event.bookedSlots / event.totalSlots
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                event.imageUrl,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image_rounded, size: 56),
              ),
            ),
            title: Text(
              event.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  '${event.category} • \$${event.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${event.bookedSlots}/${event.totalSlots} booked',
                  style: TextStyle(
                    color: event.isSoldOut ? Colors.redAccent : theme.textTheme.bodySmall?.color,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Edit button
                IconButton(
                  icon: Icon(Icons.edit_rounded, color: theme.colorScheme.primary),
                  onPressed: onEdit,
                  tooltip: 'Edit',
                ),
                // Delete button
                IconButton(
                  icon: const Icon(Icons.delete_rounded, color: Colors.redAccent),
                  onPressed: onDelete,
                  tooltip: 'Delete',
                ),
              ],
            ),
          ),

          // Occupancy progress bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Occupancy',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      '${(occupancy * 100).toStringAsFixed(0)}%',
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: occupancy.clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      occupancy >= 1.0 ? Colors.redAccent : theme.colorScheme.primary,
                    ),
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

// ===================================================
// Add / Edit Event Form (Bottom Sheet)
// ===================================================
class _EventFormSheet extends StatefulWidget {
  final Event? existingEvent; // null = add mode, non-null = edit mode

  const _EventFormSheet({this.existingEvent});

  @override
  State<_EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends State<_EventFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _imageCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _slotsCtrl;

  String _selectedCategory = 'Tech';
  bool _isFeatured = false;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  bool _isSaving = false;

  final List<String> _categories = ['Music', 'Tech', 'Food', 'Sports'];

  @override
  void initState() {
    super.initState();
    final ev = widget.existingEvent;
    _titleCtrl = TextEditingController(text: ev?.title ?? '');
    _descCtrl = TextEditingController(text: ev?.description ?? '');
    _imageCtrl = TextEditingController(text: ev?.imageUrl ?? '');
    _locationCtrl = TextEditingController(text: ev?.location ?? '');
    _priceCtrl = TextEditingController(text: ev?.price.toString() ?? '');
    _slotsCtrl = TextEditingController(text: ev?.totalSlots.toString() ?? '');
    if (ev != null) {
      _selectedCategory = ev.category;
      _isFeatured = ev.isFeatured;
      _selectedDate = ev.date;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _imageCtrl.dispose();
    _locationCtrl.dispose();
    _priceCtrl.dispose();
    _slotsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final eventProv = Provider.of<EventProvider>(context, listen: false);

    final data = {
      'title': _titleCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'imageUrl': _imageCtrl.text.trim(),
      'location': _locationCtrl.text.trim(),
      'price': double.tryParse(_priceCtrl.text.trim()) ?? 0.0,
      'totalSlots': int.tryParse(_slotsCtrl.text.trim()) ?? 50,
      'category': _selectedCategory,
      'isFeatured': _isFeatured,
      'date': _selectedDate,
    };

    if (widget.existingEvent == null) {
      await eventProv.addEvent(data);
    } else {
      await eventProv.updateEvent(widget.existingEvent!.id, data);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.existingEvent == null ? 'Event added!' : 'Event updated!'),
          backgroundColor: Colors.green.shade600,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.existingEvent != null;

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: theme.dividerColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              // Title
              Text(
                isEdit ? 'Edit Event' : 'Add New Event',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 20),

              // Fields
              _buildField('Event Title', _titleCtrl, 'e.g. Tech Summit 2026'),
              _buildField('Description', _descCtrl, 'Brief event description', maxLines: 3),
              _buildField('Image URL', _imageCtrl, 'https://...'),
              _buildField('Location', _locationCtrl, 'e.g. Convention Center, NY'),
              _buildField('Price (\$)', _priceCtrl, '0.0', isNumber: true),
              _buildField('Total Slots', _slotsCtrl, '50', isNumber: true),

              const SizedBox(height: 14),

              // Category Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: _inputDecoration('Category'),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),

              const SizedBox(height: 14),

              // Date Picker
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: _inputDecoration('Event Date'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      Icon(Icons.calendar_today_rounded,
                          size: 18, color: theme.colorScheme.primary),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Featured Toggle
              SwitchListTile(
                title: const Text('Featured Event?', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Shown in the horizontal banner'),
                value: _isFeatured,
                onChanged: (val) => setState(() => _isFeatured = val),
                activeThumbColor: theme.colorScheme.primary,
                contentPadding: EdgeInsets.zero,
              ),

              const SizedBox(height: 20),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          isEdit ? 'Update Event' : 'Add Event',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController ctrl,
    String hint, {
    int maxLines = 1,
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: _inputDecoration(label).copyWith(hintText: hint),
        validator: (val) {
          if (val == null || val.trim().isEmpty) return '$label is required';
          if (isNumber && double.tryParse(val.trim()) == null) return 'Enter a valid number';
          return null;
        },
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}
