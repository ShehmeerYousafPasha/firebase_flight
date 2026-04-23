import 'package:firebase_app/Screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'flight_model.dart';
import 'flight_detail_screen.dart';
import 'my_bookings_screen.dart';

class FlightHomeScreen extends StatefulWidget {
  const FlightHomeScreen({super.key});

  @override
  State<FlightHomeScreen> createState() => _FlightHomeScreenState();
}

class _FlightHomeScreenState extends State<FlightHomeScreen> {
  final TextEditingController _fromController = TextEditingController(text: "DXB");
  final TextEditingController _toController = TextEditingController(text: "LHR");
  DateTime _selectedDate = DateTime.now();
  List<Flight> _filteredFlights = [];

  @override
  void initState() {
    super.initState();
    _filteredFlights = dummyFlights;
  }

  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear(); // Clear all shared preferences

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error logging out: $e")),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2025),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.indigo,
              onPrimary: Colors.white,
              onSurface: Colors.indigo,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _swapDestinations() {
    setState(() {
      String temp = _fromController.text;
      _fromController.text = _toController.text;
      _toController.text = temp;
    });
  }

  void _searchFlights() {
    setState(() {
      String fromQuery = _fromController.text.toLowerCase();
      String toQuery = _toController.text.toLowerCase();
      
      _filteredFlights = dummyFlights.where((flight) {
        final matchesFrom = flight.from.toLowerCase().contains(fromQuery) || 
                            flight.fromCity.toLowerCase().contains(fromQuery);
        final matchesTo = flight.to.toLowerCase().contains(toQuery) || 
                          flight.toCity.toLowerCase().contains(toQuery);
        return matchesFrom && matchesTo;
      }).toList();

      if (_filteredFlights.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No flights found for this route."),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.indigo,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260.0,
            pinned: true,
            backgroundColor: Colors.indigo,
            elevation: 0,
            automaticallyImplyLeading: true,
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MyBookingsScreen()),
                  );
                },
                icon: const Icon(Icons.confirmation_number_outlined, color: Colors.white),
                tooltip: "My Bookings",
              ),
              IconButton(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                tooltip: "Logout",
              ),
            ],
            flexibleSpace: LayoutBuilder(
              builder: (context, constraints) {
                final maxHeight = 260.0;
                final minHeight = kToolbarHeight;
                final currentHeight = constraints.biggest.height;

                double t = ((currentHeight - minHeight) / (maxHeight - minHeight))
                    .clamp(0.0, 1.0);

                final smoothT = Curves.easeInOut.transform(t);

                double iconSize = 80 + (120 * smoothT);
                double right = -30 + (40 * smoothT);
                double bottom = -20 + (40 * smoothT);

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.indigo, Colors.indigoAccent],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: bottom,
                      right: right,
                      child: Opacity(
                        opacity: 0.15 * smoothT,
                        child: Transform.rotate(
                          angle: -0.5,
                          child: Icon(
                            Icons.flight_takeoff,
                            color: Colors.white,
                            size: iconSize,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      bottom: 20,
                      child: IgnorePointer(
                        ignoring: smoothT < 0.5,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: smoothT > 0.5 ? 1 : 0,
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Where to fly?",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                "Discover your next adventure",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      top: MediaQuery.of(context).padding.top + 12,
                      child: IgnorePointer(
                        ignoring: smoothT > 0.5,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: smoothT < 0.5 ? 1 : 0,
                          child: const Text(
                            "Flights",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -50),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        Column(
                          children: [
                            const SizedBox(height: 40,),
                            _buildSearchInput(
                              label: "From",
                              controller: _fromController,
                              icon: Icons.flight_takeoff_rounded,
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 2),
                              child: Divider(),
                            ),
                            _buildSearchInput(
                              label: "To",
                              controller: _toController,
                              icon: Icons.flight_land_rounded,
                            ),
                          ],
                        ),
                        Positioned(
                          right: 0,
                          child: InkWell(
                            onTap: _swapDestinations,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.indigo.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.swap_vert, color: Colors.indigo),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 2),
                      child: Divider(),
                    ),
                    InkWell(
                      onTap: () => _selectDate(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, color: Colors.indigo, size: 22),
                            const SizedBox(width: 15),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Date", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text(
                                  DateFormat('dd MMM, yyyy').format(_selectedDate),
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _searchFlights,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Search Flights",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _filteredFlights.length == dummyFlights.length ? "Best Deals" : "Search Results",
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  if (_filteredFlights.length != dummyFlights.length)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _filteredFlights = dummyFlights;
                          _fromController.text = "DXB";
                          _toController.text = "LHR";
                        });
                      },
                      child: const Text("Clear", style: TextStyle(color: Colors.indigo)),
                    )
                  else
                    TextButton(
                      onPressed: () {
                         Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const MyBookingsScreen()),
                        );
                      },
                      child: const Text("My Bookings", style: TextStyle(color: Colors.indigo)),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final flight = _filteredFlights[index];
                  return _buildFlightCard(context, flight);
                },
                childCount: _filteredFlights.length,
              ),
            ),
          ),
          if (_filteredFlights.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(40.0),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.search_off_rounded, size: 60, color: Colors.grey),
                      SizedBox(height: 16),
                      Text("No flights found", style: TextStyle(color: Colors.grey, fontSize: 18)),
                    ],
                  ),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  Widget _buildSearchInput({required String label, required TextEditingController controller, required IconData icon}) {
    return Row(
      children: [
        Icon(icon, color: Colors.indigo, size: 22),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              TextField(
                controller: controller,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFlightCard(BuildContext context, Flight flight) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FlightDetailScreen(flight: flight),
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.indigo.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.airplanemode_active, color: Colors.indigo, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(flight.airline, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(flight.flightNumber, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      "\$${flight.price}",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildRouteNode(flight.from, flight.fromCity, flight.departureTime),
                    Expanded(
                      child: Column(
                        children: [
                          Text(flight.duration, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Divider(color: Colors.indigo, thickness: 1),
                          ),
                          const Icon(Icons.airplanemode_active, color: Colors.indigo, size: 16),
                        ],
                      ),
                    ),
                    _buildRouteNode(flight.to, flight.toCity, flight.arrivalTime),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRouteNode(String code, String city, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(code, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(city, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(time, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
      ],
    );
  }
}
