import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // 👈 1. Added url_launcher plugin

class EventDetailsPage extends StatelessWidget {
  // 2. Updated data type to dynamic to accept varied data types from your database
  final Map<String, dynamic> eventData;

  const EventDetailsPage({super.key, required this.eventData});

  // 3. Dynamic External Redirection Process
  Future<void> _redirectToVendor(BuildContext context, String urlString) async {
    if (urlString.isEmpty) return;

    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch URL';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text('Could not open ticket portal: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // 4. Safely pull column fields with clean fallback structures
    final String title = eventData['title'] ?? 'Untitled Show';
    final String type = eventData['type'] ?? 'Theatre';
    final String date = eventData['date'] ?? 'Dates Pending';
    final String venue = eventData['venue'] ?? 'Venue Location TBD';
    final String image = eventData['image'] ?? '';
    final String description =
        eventData['description'] ?? 'No production description provided.';
    final String price = eventData['price'] ?? 'Ticket Price TBD';
    final String vendorName = eventData['vendor_name'] ?? 'Buy Tickets';
    final String vendorUrl = eventData['vendor_url'] ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // MAIN SCROLLABLE CONTENT
          SingleChildScrollView(
            padding: const EdgeInsets.only(
              bottom: 120,
            ), // Room cushion padding for sticky bottom footer
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. HERO EVENT BANNER
                Stack(
                  children: [
                    image.isNotEmpty
                        ? Image.network(
                            image,
                            height: 350,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            height: 350,
                            width: double.infinity,
                            color: Colors.deepPurple[200],
                            child: const Icon(
                              Icons.theater_comedy,
                              size: 80,
                              color: Colors.white,
                            ),
                          ),
                    // Gradient overlay to make back button pop
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.4),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // 2. EVENT TITLE & TYPE TAG
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          type.toUpperCase(),
                          style: TextStyle(
                            color: Colors.deepPurple[800],
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 12),

                      // 3. DYNAMIC DATE INFO ROW
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.grey[100],
                            child: const Icon(
                              Icons.calendar_today,
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                date, // 👈 Hooked to dynamic live calendar date variable string
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Doors open at 7:00 PM',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 4. DYNAMIC VENUE INFO ROW
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.grey[100],
                            child: const Icon(
                              Icons.location_on_outlined,
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                venue, // 👈 Hooked to dynamic platform performance location venue inputs
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // 5. ABOUT/DESCRIPTION SECTION
                      const Text(
                        'About the Event',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        description, // 👈 Hooked to dynamic structural show information details
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey[700],
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 6. FLOATING BACK BUTTON
          Positioned(
            top: 44,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.9),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // 7. FIXED BOTTOM RESERVATION BAR
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Price Range',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        Text(
                          price, // 👈 Hooked to dynamic ticket matrix range fields (e.g. ₱500 - ₱2500)
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        // 5. Click action dynamically redirects external systems or remains null if empty
                        onPressed: vendorUrl.isNotEmpty
                            ? () => _redirectToVendor(context, vendorUrl)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          vendorUrl.isNotEmpty
                              ? 'Book via $vendorName'
                              : 'Tickets Unavailable', // 👈 Reads text strings dynamically (Ticket2Me)
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
