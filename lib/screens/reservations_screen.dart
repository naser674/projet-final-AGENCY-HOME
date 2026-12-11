import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/properties_data.dart';
import 'details_screen.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  final prefs = SharedPreferencesAsync();

  List<Map<String, String>> reservations = [];

  bool isLoading = true;
  bool isCancelling = false;
  bool hasError = false;

  String selectedFilter = 'À venir';

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  DateTime? reservationDate(Map<String, String> reservation) {
    return DateTime.tryParse(
      "${reservation['date']}T${reservation['time']}:00",
    );
  }

  bool isUpcoming(Map<String, String> reservation) {
    final date = reservationDate(reservation);

    return date != null && date.isAfter(DateTime.now());
  }

  String formatDate(String date) {
    final parts = date.split('-');

    if (parts.length != 3) return date;

    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }

  Future<void> loadReservations() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final List<Map<String, String>> loaded = [];

      for (final property in PropertiesData.properties) {
        final id = property['id']!;

        final storageKey = 'agency_home_bookings_$id';

        final bookings = await prefs.getStringList(storageKey) ?? [];

        for (final booking in bookings) {
          final parts = booking.split('_');

          if (parts.length != 2) continue;

          final date = DateTime.tryParse('${parts[0]}T${parts[1]}:00');

          if (date == null) continue;

          loaded.add({
            ...property,
            'bookingKey': booking,
            'storageKey': storageKey,
            'date': parts[0],
            'time': parts[1],
          });
        }
      }

      loaded.sort((a, b) {
        return reservationDate(a)!.compareTo(reservationDate(b)!);
      });

      if (!mounted) return;

      setState(() {
        reservations = loaded;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasError = true;
      });
    }
  }

  Future<void> cancelReservation(Map<String, String> reservation) async {
    if (isCancelling) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: beige,

        title: const Text('Annuler la visite ?'),

        content: Text(
          "Bien : ${reservation['name']}\n\n"
          "Date : ${formatDate(reservation['date']!)}\n"
          "Heure : ${reservation['time']}\n\n"
          'Ce créneau redeviendra disponible.',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Conserver'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text(
              'Annuler la visite',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || isCancelling) {
      return;
    }

    setState(() {
      isCancelling = true;
    });

    try {
      final storageKey = reservation['storageKey']!;

      final bookings = await prefs.getStringList(storageKey) ?? [];

      bookings.remove(reservation['bookingKey']);

      await prefs.setStringList(storageKey, bookings);

      if (!mounted) return;

      await loadReservations();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: green,

          content: Text('Visite annulée. Le créneau est libéré.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’annuler cette réservation.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isCancelling = false;
        });
      }
    }
  }

  Future<void> openDetails(Map<String, String> reservation) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsScreen(property: reservation),
      ),
    );

    if (mounted) {
      await loadReservations();
    }
  }

  List<Map<String, String>> get filteredReservations {
    if (selectedFilter == 'Toutes') {
      return reservations;
    }

    return reservations.where((reservation) {
      return selectedFilter == 'À venir'
          ? isUpcoming(reservation)
          : !isUpcoming(reservation);
    }).toList();
  }

  Widget filterButton(String title) {
    final selected = selectedFilter == title;

    return ChoiceChip(
      label: Text(title),

      selected: selected,
      selectedColor: green,
      backgroundColor: Colors.white,
      checkmarkColor: gold,

      labelStyle: TextStyle(
        color: selected ? gold : green,
        fontWeight: FontWeight.bold,
      ),

      padding: const EdgeInsets.all(12),

      onSelected: (value) {
        setState(() {
          selectedFilter = title;
        });
      },
    );
  }

  Widget informationRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),

      child: Row(
        children: [
          Icon(icon, color: green),

          const SizedBox(width: 12),

          Text(
            '$label : ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),

          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget reservationCard(Map<String, String> reservation) {
    final upcoming = isUpcoming(reservation);

    return Card(
      color: Colors.white,
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 25),
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Stack(
            children: [
              Image.asset(
                reservation['image']!,
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,

                errorBuilder: (context, error, stack) {
                  return Container(
                    height: 240,
                    color: beige,

                    child: const Center(
                      child: Icon(
                        Icons.home_work_outlined,
                        color: green,
                        size: 80,
                      ),
                    ),
                  );
                },
              ),

              Positioned(
                top: 15,
                left: 15,

                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 10,
                  ),

                  decoration: BoxDecoration(
                    color: upcoming ? green : Colors.grey,

                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    upcoming ? 'CONFIRMÉE' : 'PASSÉE',

                    style: TextStyle(
                      color: upcoming ? gold : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(22),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  reservation['name'] ?? '',

                  style: const TextStyle(
                    color: green,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: green),

                    const SizedBox(width: 5),

                    Expanded(child: Text(reservation['city'] ?? '')),
                  ],
                ),

                const SizedBox(height: 15),

                Text(
                  reservation['price'] ?? '',

                  style: const TextStyle(
                    color: green,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Divider(height: 30),

                informationRow(
                  Icons.calendar_month,
                  'Date',
                  formatDate(reservation['date']!),
                ),

                informationRow(
                  Icons.access_time,
                  'Heure',
                  reservation['time']!,
                ),

                informationRow(Icons.timelapse, 'Durée', '30 minutes'),

                informationRow(Icons.tag, 'Référence', reservation['id'] ?? ''),

                informationRow(Icons.person_outline, 'Agence', 'Agency Home'),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton.icon(
                    onPressed: () {
                      openDetails(reservation);
                    },

                    icon: const Icon(Icons.visibility_outlined),

                    label: const Text('Voir la propriété'),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: gold,
                      padding: const EdgeInsets.all(18),
                    ),
                  ),
                ),

                if (upcoming) ...[
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,

                    child: OutlinedButton.icon(
                      onPressed: isCancelling
                          ? null
                          : () {
                              cancelReservation(reservation);
                            },

                      icon: const Icon(Icons.event_busy),

                      label: const Text('Annuler la réservation'),

                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.all(18),

                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyReservations() {
    return Padding(
      padding: const EdgeInsets.all(35),

      child: Column(
        children: [
          const Icon(Icons.calendar_month_outlined, color: gold, size: 100),

          const SizedBox(height: 25),

          const Text(
            'Aucune réservation',
            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: green,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            selectedFilter == 'Passées'
                ? 'Vous n’avez aucune visite passée.'
                : 'Retrouvez ici vos prochaines visites immobilières.',

            textAlign: TextAlign.center,

            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),

          const SizedBox(height: 25),

          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),

            icon: const Icon(Icons.search),

            label: const Text('Découvrir les propriétés'),

            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: gold,
              padding: const EdgeInsets.all(18),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final upcomingCount = reservations.where(isUpcoming).length;

    final pastCount = reservations.length - upcomingCount;

    final filtered = filteredReservations;

    return Scaffold(
      backgroundColor: beige,

      appBar: AppBar(
        title: const Text('Mes réservations'),
        backgroundColor: green,
        foregroundColor: gold,

        actions: [
          IconButton(
            tooltip: 'Actualiser',

            onPressed: isLoading || isCancelling ? null : loadReservations,

            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: green))
          : hasError
          ? Center(
              child: ElevatedButton.icon(
                onPressed: loadReservations,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),

                child: ListView(
                  padding: const EdgeInsets.all(24),

                  children: [
                    const Text(
                      'Vos visites immobilières',

                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: green,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text('Consultez et gérez vos réservations.'),

                    const SizedBox(height: 25),

                    Row(
                      children: [
                        Expanded(
                          child: summaryCard(
                            'À venir',
                            upcomingCount,
                            Icons.event_available,
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: summaryCard(
                            'Passées',
                            pastCount,
                            Icons.history,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    Wrap(
                      spacing: 12,
                      runSpacing: 10,

                      children: [
                        filterButton('À venir'),
                        filterButton('Passées'),
                        filterButton('Toutes'),
                      ],
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'Réservations de démonstration '
                      'enregistrées sur cet appareil.',

                      style: TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 20),

                    if (filtered.isEmpty)
                      emptyReservations()
                    else
                      ...filtered.map(reservationCard),
                  ],
                ),
              ),
            ),
    );
  }

  Widget summaryCard(String title, int count, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: green,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        children: [
          Icon(icon, color: gold, size: 35),

          const SizedBox(height: 12),

          Text(
            '$count',

            style: const TextStyle(
              color: gold,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            title,

            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
