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

  // Form Field Controllers
  final _titleController = TextEditingController();
  final _dateController = TextEditingController();
  final _imageController = TextEditingController();
  final _venueController = TextEditingController();
  String _selectedType = 'Concert';

  // State Trackers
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
    super.dispose();
  }

  // 1. Fetch Current User Permissions & Events List
  Future<void> _loadAdminProfileAndData() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      // Get role clearance status
      final profile = await _supabase
          .from('profiles')
          .select('full_name, role')
          .eq('id', user.id)
          .single();

      setState(() {
        _userName = profile['full_name'] ?? 'Admin Workspace';
        _userRole = profile['role'] ?? 'user';
      });

      _fetchEvents();
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }
  }

  // 2. Query Events Data (Superadmin reads all, Admin reads filtered data)
  Future<void> _fetchEvents() async {
    try {
      PostgrestFilterBuilder query = _supabase.from('GalaPh').select('*');

      // Feature: If you are just a standard venue admin, you only see your own listings
      if (_userRole == 'admin') {
        query = query.eq('created_by', _supabase.auth.currentUser!.id);
      }

      final data = await query.order('created_at', ascending: false);
      setState(() {
        _eventsList = List<Map<String, dynamic>>.from(data);
      });
    } catch (e) {
      debugPrint('Error fetching events: $e');
    }
  }

  // 3. Insert new row data to Supabase
  Future<void> _addNewEvent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = _supabase.auth.currentUser;

      await _supabase.from('GalaPh').insert({
        'title': _titleController.text.trim(),
        'type': _selectedType,
        'date_string': _dateController.text.trim().isEmpty
            ? 'Dates TBD'
            : _dateController.text.trim(),
        'image_url': _imageController.text.trim().isEmpty
            ? 'https://images.unsplash.com/photo-1501281668745-f7f57925c3b4?q=80&w=600&auto=format&fit=crop'
            : _imageController.text.trim(),
        'venue': _venueController.text.trim(),
        'created_by': user?.id, // Track who published it
      });

      _titleController.clear();
      _dateController.clear();
      _imageController.clear();
      _venueController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Event successfully published live!'),
        ),
      );

      _fetchEvents(); // Refresh data list instantly
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text('Publish error: $error'),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // 4. Delete row completely from Postgres Database
  Future<void> _deleteEvent(String id) async {
    try {
      await _supabase.from('GalaPh').delete().eq('id', id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event removed successfully.')),
      );
      _fetchEvents(); // Refresh data stream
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
          // SIDE NAV BAR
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
                    Icons.analytics_outlined,
                    color: Colors.white70,
                  ),
                  title: Text(
                    'Welcome, $_userName',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ),
                const Divider(color: Colors.white24),
                ListTile(
                  leading: const Icon(Icons.dashboard, color: Colors.white),
                  title: const Text(
                    'Event Manager Workspace',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  tileColor: Colors.white.withOpacity(0.05),
                  onTap: () {},
                ),
                const Spacer(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.redAccent),
                  title: const Text(
                    'Sign Out Platform',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                  onTap: () async {
                    await _supabase.auth.signOut();
                    if (mounted) Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // MAIN WORKSPACE DESK AREA
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ACTIVE INVENTORY GRID COMPONENT (LEFT)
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
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Active Event Listings',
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
                            const SizedBox(height: 20),
                            _eventsList.isEmpty
                                ? const Expanded(
                                    child: Center(
                                      child: Text(
                                        'No events published yet. Configure your first listing!',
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
                                        return ListTile(
                                          leading: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            child: Image.network(
                                              event['image_url'],
                                              width: 50,
                                              height: 50,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          title: Text(
                                            event['title'],
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          subtitle: Text(
                                            '${event['type']} • ${event['venue']} • ${event['date_string']}',
                                          ),
                                          trailing: IconButton(
                                            icon: const Icon(
                                              Icons.delete_sweep_outlined,
                                              color: Colors.redAccent,
                                            ),
                                            onPressed: () => _deleteEvent(
                                              event['id'].toString(),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 32),

                  // INPUT PUBLICATION FORM BLOCK (RIGHT)
                  Expanded(
                    flex: 2,
                    child: Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey[200]!),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Form(
                          key: _formKey,
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Publish New Event Listing',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                TextFormField(
                                  controller: _titleController,
                                  decoration: const InputDecoration(
                                    labelText: 'Event Title Name',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (val) => val!.trim().isEmpty
                                      ? 'Title string metric required'
                                      : null,
                                ),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  value: _selectedType,
                                  decoration: const InputDecoration(
                                    labelText: 'Entertainment Category',
                                    border: OutlineInputBorder(),
                                  ),
                                  items:
                                      ['Gig', 'Concert', 'Theatre', 'Musical']
                                          .map(
                                            (t) => DropdownMenuItem(
                                              value: t,
                                              child: Text(t),
                                            ),
                                          )
                                          .toList(),
                                  onChanged: (val) =>
                                      setState(() => _selectedType = val!),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _venueController,
                                  decoration: const InputDecoration(
                                    labelText: 'Target Performance Venue',
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (val) => val!.trim().isEmpty
                                      ? 'Venue destination identifier required'
                                      : null,
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _dateController,
                                  decoration: const InputDecoration(
                                    labelText:
                                        'Date String Label (e.g., Oct 06, 2026)',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _imageController,
                                  decoration: const InputDecoration(
                                    labelText: 'Banner Asset Network Link URL',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 32),
                                ElevatedButton(
                                  onPressed: _isLoading ? null : _addNewEvent,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepPurple,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 22,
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
                                          'Publish Live Broadcast to Mobile App',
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
