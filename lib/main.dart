import 'package:flutter/material.dart';

void main() => runApp(const LostAndFoundApp());

class LostAndFoundApp extends StatelessWidget {
  const LostAndFoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lost & Found',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const LostAndFoundScreen(),
    );
  }
}

// DATA MODEL

enum ListingType { lost, found }

class ListingItem {
  final String id;
  ListingType type;
  String description;
  String location;
  String contactInfo; // optional — how to reach the poster

  ListingItem({
    required this.id,
    required this.type,
    required this.description,
    required this.location,
    this.contactInfo = '',
  });
}

// MAIN SCREEN

class LostAndFoundScreen extends StatefulWidget {
  const LostAndFoundScreen({super.key});

  @override
  State<LostAndFoundScreen> createState() => _LostAndFoundScreenState();
}

class _LostAndFoundScreenState extends State<LostAndFoundScreen> {
  final List<ListingItem> _listings = [];
  int _nextId = 1;

  // ---- CREATE ----
  void _createListing() async {
    final result = await _showListingFormDialog();
    if (result == null) return; // user cancelled
    setState(() {
      _listings.add(
        ListingItem(
          id: 'item_${_nextId++}',
          type: result.type,
          description: result.description,
          location: result.location,
          contactInfo: result.contactInfo,
        ),
      );
    });
  }

  void _editListing(ListingItem item) async {
    final result = await _showListingFormDialog(existing: item);
    if (result == null) return;
    setState(() {
      item.type = result.type;
      item.description = result.description;
      item.location = result.location;
      item.contactInfo = result.contactInfo;
    });
  }

  // ---- DELETE ----
  void _deleteListing(ListingItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove this listing?'),
        content: Text(
          'This will permanently remove "${item.description}" from the '
          'board. Use this once the item has been claimed or returned.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            style: FilledButton.styleFrom(
              foregroundColor: Colors.red.shade900,
              backgroundColor: Colors.red.shade100,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _listings.removeWhere((l) => l.id == item.id);
      });
    }
  }

  // ---- Shared Create/Update form ----
  // Returns a _ListingFormResult on confirm, or null on cancel. Using one
  // dialog for both create and edit means the Form/validator logic is
  // written and tested exactly once.
  Future<_ListingFormResult?> _showListingFormDialog({ListingItem? existing}) {
    return showDialog<_ListingFormResult>(
      context: context,
      builder: (ctx) => _ListingFormDialog(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lost & Found Board')),
      // ---- READ ----
      // The list view simply reflects the current state of _listings.
      // Because every CRUD method above wraps its mutation in setState(),
      // this build() re-runs automatically after any create/edit/delete —
      // there's no separate "refresh" step needed.
      body: _listings.isEmpty
          ? const _EmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _listings.length,
              itemBuilder: (context, index) {
                final item = _listings[index];
                return _ListingCard(
                  item: item,
                  onEdit: () => _editListing(item),
                  onDelete: () => _deleteListing(item),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createListing,
        icon: const Icon(Icons.add),
        label: const Text('New Listing'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No listings yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "New Listing" to post a lost or found item.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  final ListingItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ListingCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isLost = item.type == ListingType.lost;
    final color = isLost ? Colors.red : Colors.green;
    final label = isLost ? 'LOST' : 'FOUND';
    final icon = isLost ? Icons.help_outline : Icons.check_circle_outline;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.shade100,
              foregroundColor: color.shade800,
              child: Icon(icon, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: color.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.place, size: 14, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.location,
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ),
                    ],
                  ),
                  if (item.contactInfo.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.contact_mail,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.contactInfo,
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: 'Remove',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Shared Create/Update form dialog.
class _ListingFormResult {
  final ListingType type;
  final String description;
  final String location;
  final String contactInfo;

  _ListingFormResult({
    required this.type,
    required this.description,
    required this.location,
    required this.contactInfo,
  });
}

class _ListingFormDialog extends StatefulWidget {
  final ListingItem? existing;

  const _ListingFormDialog({this.existing});

  @override
  State<_ListingFormDialog> createState() => _ListingFormDialogState();
}

class _ListingFormDialogState extends State<_ListingFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late ListingType _type;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late final TextEditingController _contactController;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _type = existing?.type ?? ListingType.lost;
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _locationController = TextEditingController(text: existing?.location ?? '');
    _contactController = TextEditingController(
      text: existing?.contactInfo ?? '',
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _locationController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      _ListingFormResult(
        type: _type,
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        contactInfo: _contactController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Listing' : 'New Listing'),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Lost / Found selector — a segmented button guarantees a
                // value is always selected, so this field can never be
                // submitted blank.
                SegmentedButton<ListingType>(
                  segments: const [
                    ButtonSegment(
                      value: ListingType.lost,
                      label: Text('Lost'),
                      icon: Icon(Icons.help_outline),
                    ),
                    ButtonSegment(
                      value: ListingType.found,
                      label: Text('Found'),
                      icon: Icon(Icons.check_circle_outline),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: (selection) {
                    setState(() => _type = selection.first);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Item description',
                    hintText: 'e.g. Black umbrella, blue backpack',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please describe the item';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'e.g. Library, 2nd floor',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter where it was lost/found';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _contactController,
                  decoration: const InputDecoration(
                    labelText: 'Contact info (optional)',
                    hintText: 'e.g. email or phone number',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Save Changes' : 'Add Listing'),
        ),
      ],
    );
  }
}
