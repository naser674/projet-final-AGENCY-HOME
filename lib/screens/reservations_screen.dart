import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/properties_data.dart';
import '../services/property_service.dart';
import 'details_screen.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  bool get ahDark => Theme.of(context).brightness == Brightness.dark;

  Color get ahBg => ahDark ? const Color(0xFF121C18) : beige;

  Color get ahText => ahDark ? gold : green;

  Color get ahSurface => ahDark ? const Color(0xFF20332A) : Colors.white;

  Color get ahMuted => ahDark ? Colors.white70 : Colors.grey.shade700;

  Color ahStatus(Color color) =>
      ahDark ? Color.lerp(color, Colors.white, 0.55)! : color;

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

  String propertyStatus(Map<String, String> reservation) {
    final property = PropertyService.getProperty(reservation['id'] ?? '');

    if (property == null) return 'Supprimé';

    return property['status'] ?? 'Disponible';
  }

  bool needsAttention(Map<String, String> reservation) {
    return isUpcoming(reservation) &&
        propertyStatus(reservation) != 'Disponible';
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Vendu':
      case 'Supprimé':
        return Colors.red.shade800;
      case 'Déjà loué':
        return Colors.blue.shade800;
      case 'Réservé':
        return Colors.orange.shade900;
      default:
        return green;
    }
  }

  String formatDate(String date) {
    final parts = date.split('-');

    if (parts.length != 3) return date;

    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(backgroundColor: green, content: Text(message)));
  }

  Future<void> loadReservations() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      await PropertyService.init();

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
    if (isCancelling || isLoading) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: ahBg,

        title: const Text('Annuler la visite ?'),

        content: Text(
          "Bien : ${reservation['name']}\n\n"
          "Date : ${formatDate(reservation['date']!)}\n"
          "Heure : ${reservation['time']}\n\n"
          "Voulez-vous annuler cette réservation ?",
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Conserver'),
          ),

          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),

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

    setState(() => isCancelling = true);

    try {
      final storageKey = reservation['storageKey']!;

      final bookings = List<String>.from(
        await prefs.getStringList(storageKey) ?? [],
      );

      bookings.remove(reservation['bookingKey']);

      await prefs.setStringList(storageKey, bookings);

      if (!mounted) return;

      await loadReservations();

      if (!mounted) return;

      showMessage('Votre visite a été annulée.');
    } catch (_) {
      showMessage('Impossible d’annuler cette réservation.');
    } finally {
      if (mounted) {
        setState(() => isCancelling = false);
      }
    }
  }

  Future<void> openDetails(Map<String, String> reservation) async {
    final property = PropertyService.getProperty(reservation['id'] ?? '');

    if (property == null) {
      showMessage('Cette propriété a été supprimée.');
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsScreen(property: property),
      ),
    );

    if (mounted) {
      await loadReservations();
    }
  }

  List<Map<String, String>> get filteredReservations {
    switch (selectedFilter) {
      case 'À venir':
        return reservations.where(isUpcoming).toList();

      case 'Passées':
        return reservations
            .where((reservation) => !isUpcoming(reservation))
            .toList();

      case 'À vérifier':
        return reservations.where(needsAttention).toList();

      default:
        return reservations;
    }
  }

  Widget filterButton(String title) {
    final selected = selectedFilter == title;

    return ChoiceChip(
      label: Text(title),
      selected: selected,
      selectedColor: green,
      backgroundColor: ahSurface,
      checkmarkColor: gold,

      labelStyle: TextStyle(
        color: selected ? gold : ahText,
        fontWeight: FontWeight.bold,
      ),

      padding: const EdgeInsets.all(12),

      onSelected: (_) {
        setState(() => selectedFilter = title);
      },
    );
  }

  Widget informationRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),

      child: Row(
        children: [
          Icon(icon, color: ahText),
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

  Widget badge(String title, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),

      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        title,

        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget warningCard(String status) {
    final color = ahStatus(statusColor(status));

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: ahBg,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(15),
      ),

      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: color, size: 35),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'Attention : propriété indisponible',

                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Text('Statut actuel : $status.'),

                const SizedBox(height: 8),

                const Text(
                  'Votre ancienne réservation est '
                  'toujours enregistrée. '
                  'La visite doit être vérifiée. '
                  'Vous pouvez annuler votre réservation.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget reservationCard(Map<String, String> reservation) {
    final upcoming = isUpcoming(reservation);
    final status = propertyStatus(reservation);
    final attention = needsAttention(reservation);

    final visitLabel = !upcoming
        ? 'PASSÉE'
        : attention
        ? 'À VÉRIFIER'
        : 'CONFIRMÉE';

    final visitColor = !upcoming
        ? Colors.grey.shade700
        : attention
        ? Colors.orange.shade900
        : green;

    return Card(
      color: ahSurface,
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
                reservation['image'] ?? 'assets/images/agency_001.jpg',

                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,

                errorBuilder: (context, error, stack) {
                  return SizedBox(
                    height: 240,

                    child: Center(
                      child: Icon(
                        Icons.home_work_outlined,
                        size: 80,
                        color: ahText,
                      ),
                    ),
                  );
                },
              ),

              Positioned(
                top: 15,
                left: 15,
                child: badge(visitLabel, visitColor),
              ),

              Positioned(
                bottom: 15,
                left: 15,

                child: badge(status.toUpperCase(), statusColor(status)),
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

                  style: TextStyle(
                    color: ahText,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Icon(Icons.location_on_outlined, color: ahText),

                    const SizedBox(width: 5),

                    Expanded(child: Text(reservation['city'] ?? '')),
                  ],
                ),

                const SizedBox(height: 15),

                Text(
                  reservation['price'] ?? '',

                  style: TextStyle(
                    color: ahText,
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

                informationRow(
                  Icons.info_outline,
                  'Statut actuel du bien',
                  status,
                ),

                if (attention) ...[
                  const SizedBox(height: 20),
                  warningCard(status),
                ],

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton.icon(
                    onPressed: isCancelling || status == 'Supprimé'
                        ? null
                        : () => openDetails(reservation),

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
                          : () => cancelReservation(reservation),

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

  Widget summaryCard(
    String title,
    int count,
    IconData icon, {
    Color color = green,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: color,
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
            textAlign: TextAlign.center,

            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget statistics() {
    final upcoming = reservations.where(isUpcoming).length;

    final past = reservations.length - upcoming;

    final attention = reservations.where(needsAttention).length;

    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.count(
          crossAxisCount: constraints.maxWidth >= 600 ? 3 : 2,

          shrinkWrap: true,

          physics: const NeverScrollableScrollPhysics(),

          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 170,

          children: [
            summaryCard('À venir', upcoming, Icons.event_available),

            summaryCard('Passées', past, Icons.history),

            summaryCard(
              'À vérifier',
              attention,
              Icons.warning_amber_rounded,
              color: Colors.orange.shade900,
            ),
          ],
        );
      },
    );
  }

  Widget emptyReservations() {
    return Padding(
      padding: const EdgeInsets.all(35),

      child: Column(
        children: [
          const Icon(Icons.calendar_month_outlined, color: gold, size: 90),

          const SizedBox(height: 25),

          Text(
            'Aucune réservation',

            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: ahText,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            selectedFilter == 'À vérifier'
                ? 'Aucune visite ne nécessite de vérification.'
                : selectedFilter == 'Passées'
                ? 'Vous n’avez aucune visite passée.'
                : 'Aucune visite dans cette catégorie.',

            textAlign: TextAlign.center,

            style: TextStyle(fontSize: 16, color: ahMuted),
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

  Widget reservationsContent() {
    final filtered = filteredReservations;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),

        child: ListView(
          padding: const EdgeInsets.all(24),

          children: [
            Text(
              'Vos visites immobilières',

              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: ahText,
              ),
            ),

            const SizedBox(height: 12),

            const Text('Consultez et gérez vos réservations.'),

            const SizedBox(height: 25),

            statistics(),

            const SizedBox(height: 25),

            Wrap(
              spacing: 12,
              runSpacing: 10,

              children: [
                filterButton('À venir'),
                filterButton('Passées'),
                filterButton('À vérifier'),
                filterButton('Toutes'),
              ],
            ),

            const SizedBox(height: 25),

            Text(
              'Réservations de démonstration '
              'enregistrées sur cet appareil.',

              style: TextStyle(color: ahMuted),
            ),

            const SizedBox(height: 15),

            Text(
              '${filtered.length} réservation(s)',

              style: TextStyle(color: ahText, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            if (filtered.isEmpty)
              emptyReservations()
            else
              ...filtered.map(reservationCard),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ahBg,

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
          ? Center(child: CircularProgressIndicator(color: ahText))
          : hasError
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  const Text(
                    'Impossible de charger '
                    'les réservations.',
                  ),

                  const SizedBox(height: 15),

                  ElevatedButton.icon(
                    onPressed: loadReservations,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            )
          : reservationsContent(),
    );
  }
}
