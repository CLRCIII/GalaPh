import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final _formKey = GlobalKey<FormState>();
  final SupabaseClient _supabase = Supabase.instance.client;

  // Existing Form Field Controllers
  final _titleController = TextEditingController();
  final _dateController = TextEditingController();
  final _imageController = TextEditingController();
  final _venueController = TextEditingController();
  String _selectedType = 'Theatre';

  // New Form Field Controllers
  final _descriptionController = TextEditingController();
  final _priceRangeController = TextEditingController();
  final _vendorNameController = TextEditingController();
  final _vendorUrlController = TextEditingController();

  // Showbuyer Temporary Form Fields
  final _buyerNameController = TextEditingController();
  final _buyerPhoneController = TextEditingController();
  final _buyerDateController = TextEditingController();
  List<Map<String, String>> _temporaryShowbuyers = [];

  bool _isLoading = false;
  String _userRole = 'user';
  String _userName = 'Admin';
  List<Map<String, dynamic>> _eventsList = [];

  @override
  void initState() {
    super.initState();
    _loadAdminProfileAndData();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _imageController.dispose();
    _venueController.dispose();
    _descriptionController.dispose();
    _priceRangeController.dispose();
    _vendorNameController.dispose();
    _vendorUrlController.dispose();
    _buyerNameController.dispose();
    _buyerPhoneController.dispose();
    _buyerDateController.dispose();
    super.dispose();
  }

  Future<void> _loadAdminProfileAndData() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final profile = await _supabase
          .from('profiles')
          .select('full_name, role')
          .eq('id', user.id)
          .single();

      if (!mounted) return;
      setState(() {
        _userName = profile['full_name'] ?? 'Admin Workspace';
        _userRole = profile['role'] ?? 'user';
      });

      await _fetchEvents();
    } catch (e) {
      debugPrint('Profile load error: $e');
    }
  }

  Future<void> _fetchEvents() async {
    try {
      final user = _supabase.auth.currentUser;
      final query = _supabase.from('GalaPh').select('*');

      final data = _userRole == 'admin' && user != null
          ? await query
                .eq('created_by', user.id)
                .order('created_at', ascending: false)
          : await query.order('created_at', ascending: false);

      if (!mounted) return;
      setState(() {
        _eventsList = List<Map<String, dynamic>>.from(data);
      });
    } catch (e) {
      debugPrint('Fetch error: $e');
    }
  }

  void _addShowbuyerToTempList() {
    if (_buyerNameController.text.trim().isEmpty ||
        _buyerPhoneController.text.trim().isEmpty) {
      return;
    }

    setState(() {
      _temporaryShowbuyers.add({
        'name': _buyerNameController.text.trim(),
        'phone': _buyerPhoneController.text.trim(),
        'buy_date': _buyerDateController.text.trim().isEmpty
            ? 'Today'
            : _buyerDateController.text.trim(),
      });
      _buyerNameController.clear();
      _buyerPhoneController.clear();
      _buyerDateController.clear();
    });
  }

  Future<void> _addNewEvent() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final user = _supabase.auth.currentUser;

      await _supabase.from('GalaPh').insert({
        'title': _titleController.text.trim(),
        'type': _selectedType,
        'date_string': _dateController.text.trim(),
        'venue': _venueController.text.trim(),
        'image_url': _imageController.text.trim().isEmpty
            ? 'https://images.unsplash.com/photo-1507676184212-d03ab07a01bf?q=80&w=600'
            : _imageController.text.trim(),
        'description': _descriptionController.text.trim(),
        'ticket_price_range': _priceRangeController.text.trim(),
        'ticket_vendor_name': _vendorNameController.text.trim().isEmpty
            ? 'TicketLink'
            : _vendorNameController.text.trim(),
        'ticket_vendor_url': _vendorUrlController.text.trim(),
        'showbuyers_json':
            _temporaryShowbuyers, // Upload parsed user listing array maps
        'created_by': user?.id,
      });

      _titleController.clear();
      _dateController.clear();
      _imageController.clear();
      _venueController.clear();
      _descriptionController.clear();
      _priceRangeController.clear();
      _vendorNameController.clear();
      _vendorUrlController.clear();

      if (!mounted) return;
      setState(() => _temporaryShowbuyers = []);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Production Theatre Event successfully posted live!'),
        ),
      );

      await _fetchEvents();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text('Error: $error'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteEvent(String id) async {
    try {
      await _supabase.from('GalaPh').delete().eq('id', id);
      await _fetchEvents();
    } catch (e) {
      debugPrint('Delete failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Row(
        children: [
          // SIDEBAR PLATFORM NAV
          Container(
            width: 260,
            color: Colors.deepPurple[900],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'GIGS HUB',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _userRole.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.account_circle_outlined,
                    color: Colors.white70,
                  ),
                  title: Text(
                    'Logged: $_userName',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ),
                const Divider(color: Colors.white24),
                ListTile(
                  leading: const Icon(Icons.dashboard, color: Colors.white),
                  title: const Text(
                    'Event Workspace',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  tileColor: Colors.white.withValues(alpha: 0.05),
                ),
                const Spacer(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.redAccent),
                  title: const Text('Sign Out'),
                  onTap: () async {
                    await _supabase.auth.signOut();
                    if (mounted) Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // MAIN DESK VIEWPORT AREA
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ACTIVE DATA GRID & LIST PREVIEW (LEFT)
                  Expanded(
                    flex: 4,
                    child: Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey[200]!),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Live Production Inventory',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.refresh),
                                  onPressed: _fetchEvents,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _eventsList.isEmpty
                                ? const Expanded(
                                    child: Center(
                                      child: Text(
                                        'No events found inside GalaPh table database.',
                                      ),
                                    ),
                                  )
                                : Expanded(
                                    child: ListView.separated(
                                      itemCount: _eventsList.length,
                                      separatorBuilder: (_, __) =>
                                          const Divider(),
                                      itemBuilder: (context, index) {
                                        final event = _eventsList[index];
                                        final buyers = List<dynamic>.from(
                                          event['showbuyers_json'] ?? [],
                                        );
                                        final imageUrl =
                                            event['image_url']?.toString() ??
                                            '';
                                        final title =
                                            event['title']?.toString() ??
                                            'Untitled';
                                        final type =
                                            event['type']?.toString() ??
                                            'Event';
                                        final price =
                                            event['ticket_price_range']
                                                ?.toString() ??
                                            'TBD';
                                        final date =
                                            event['date_string']?.toString() ??
                                            'Dates TBD';
                                        final description =
                                            event['description']?.toString() ??
                                            'None';
                                        final vendorName =
                                            event['ticket_vendor_name']
                                                ?.toString() ??
                                            'Ticket vendor';
                                        final vendorUrl =
                                            event['ticket_vendor_url']
                                                ?.toString() ??
                                            'None';
                                        return ExpansionTile(
                                          leading: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            child: Image.network(
                                              imageUrl,
                                              width: 45,
                                              height: 45,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  const Icon(Icons.image),
                                            ),
                                          ),
                                          title: Text(
                                            title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          subtitle: Text(
                                            '$type - Price: $price\nShows: $date',
                                          ),
                                          trailing: IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.redAccent,
                                            ),
                                            onPressed: () => _deleteEvent(
                                              event['id'].toString(),
                                            ),
                                          ),
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16.0,
                                                    vertical: 8.0,
                                                  ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Description: $description',
                                                    style: const TextStyle(
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'Outbound Link: [$vendorName] -> $vendorUrl',
                                                    style: const TextStyle(
                                                      color: Colors.blueGrey,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    'Registered Showbuyers (${buyers.length}):',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                  ...buyers
                                                      .map(
                                                        (b) => Text(
                                                          '• ${b['name']} (${b['phone']}) - Intended Date: ${b['buy_date']}',
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 12,
                                                                color: Colors
                                                                    .black54,
                                                              ),
                                                        ),
                                                      )
                                                      .toList(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),

                  // INPUT PUBLICATION DATA PANELS (RIGHT)
                  Expanded(
                    flex: 3,
                    child: Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey[200]!),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Form(
                          key: _formKey,
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Configure Live Show Profile',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _titleController,
                                  decoration: const InputDecoration(
                                    labelText: 'Show Title Name',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (val) => val!.trim().isEmpty
                                      ? 'Required field'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        value: _selectedType,
                                        decoration: const InputDecoration(
                                          labelText: 'Category',
                                          border: OutlineInputBorder(),
                                        ),
                                        items:
                                            [
                                                  'Theatre',
                                                  'Musical',
                                                  'Gig',
                                                  'Concert',
                                                ]
                                                .map(
                                                  (t) => DropdownMenuItem(
                                                    value: t,
                                                    child: Text(t),
                                                  ),
                                                )
                                                .toList(),
                                        onChanged: (val) => setState(
                                          () => _selectedType = val!,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _priceRangeController,
                                        decoration: const InputDecoration(
                                          labelText:
                                              'Price (e.g. ₱500 - ₱2500)',
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _venueController,
                                  decoration: const InputDecoration(
                                    labelText: 'Target Performance Venue',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (val) => val!.trim().isEmpty
                                      ? 'Required field'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _dateController,
                                  decoration: const InputDecoration(
                                    labelText:
                                        'Performance Show Dates (e.g. June 24-26, 2026)',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (val) => val!.trim().isEmpty
                                      ? 'Required field'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _descriptionController,
                                  maxLines: 2,
                                  decoration: const InputDecoration(
                                    labelText:
                                        'Full Program Descriptions/Schedules',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _imageController,
                                  decoration: const InputDecoration(
                                    labelText: 'Banner Image Asset URL Link',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // GATEWAY REDIRECT BUTTON CONFIG
                                const Text(
                                  'Dynamic Button Configuration',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Colors.deepPurple,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _vendorNameController,
                                        decoration: const InputDecoration(
                                          hintText:
                                              'Button Name (e.g. Ticket2Me)',
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _vendorUrlController,
                                        decoration: const InputDecoration(
                                          hintText: 'Destination Link URL',
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // CUSTOMER TICKET CLIENT ATTACHMENTS (SHOWBUYERS)
                                const Text(
                                  'Add Internal Showbuyers Tracker',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Colors.teal,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _buyerNameController,
                                  decoration: InputDecoration(
                                    hintText: "Buyer Full Name",
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _buyerPhoneController,
                                        decoration: InputDecoration(
                                          hintText: "Phone String",
                                          isDense: true,
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _buyerDateController,
                                        decoration: InputDecoration(
                                          hintText: "Date Attending",
                                          isDense: true,
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: _addShowbuyerToTempList,
                                  icon: const Icon(
                                    Icons.person_add_alt_1,
                                    size: 16,
                                  ),
                                  label: Text(
                                    'Attach Buyer (${_temporaryShowbuyers.length} loaded)',
                                  ),
                                ),
                                const SizedBox(height: 24),

                                ElevatedButton(
                                  onPressed: _isLoading ? null : _addNewEvent,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepPurple[700],
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 20,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text(
                                          'Publish Production Live to Mobile',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
