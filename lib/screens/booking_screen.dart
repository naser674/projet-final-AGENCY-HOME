import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookingScreen extends StatefulWidget {
  final Map<String, String> property;

  const BookingScreen({super.key, required this.property});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final green = const Color(0xFF12372A);
  final gold = const Color(0xFFD4AF37);

  final SharedPreferencesAsync prefs = SharedPreferencesAsync();

  DateTime selectedDate = DateUtils.dateOnly(DateTime.now());

  String? selectedTime;

  bool isLoading = true;
  bool isBooking = false;

  Set<String> reservations = {};

  final List<String> timeSlots = [
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
  ];

  String get storageKey => "agency_home_bookings_${widget.property['id']}";

  String dateKey(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String get formattedDate {
    return '${selectedDate.day.toString().padLeft(2, '0')}/'
        '${selectedDate.month.toString().padLeft(2, '0')}/'
        '${selectedDate.year}';
  }

  String bookingKey(String time) {
    return '${dateKey(selectedDate)}_$time';
  }

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  Future<void> loadReservations() async {
    try {
      final saved = await prefs.getStringList(storageKey) ?? [];

      if (!mounted) return;

      setState(() {
        reservations = saved.toSet();
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de charger les disponibilités.'),
        ),
      );
    }
  }

  bool isAvailable(String time) {
    final parts = time.split(':');

    final visitDate = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );

    return visitDate.isAfter(DateTime.now()) &&
        !reservations.contains(bookingKey(time));
  }

  Future<void> chooseDate() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate.isBefore(today) ? today : selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: green,
              onPrimary: gold,
              surface: const Color(0xFFF5EFE6),
            ),
          ),
          child: child!,
        );
      },
    );

    if (date == null || !mounted) return;

    setState(() {
      selectedDate = date;
      selectedTime = null;
    });
  }

  Future<void> confirmBooking() async {
    if (isBooking || isLoading) return;

    final time = selectedTime;

    if (time == null || !isAvailable(time)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un horaire disponible.'),
        ),
      );
      return;
    }

    final key = bookingKey(time);
    final date = formattedDate;

    setState(() {
      isBooking = true;
    });

    try {
      final saved = await prefs.getStringList(storageKey) ?? [];

      if (!mounted) return;

      if (saved.contains(key)) {
        setState(() {
          reservations = saved.toSet();
          selectedTime = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ce créneau est déjà réservé.')),
        );

        return;
      }

      final updated = {...saved, key};

      await prefs.setStringList(storageKey, updated.toList());

      if (!mounted) return;

      setState(() {
        reservations = updated;
        selectedTime = null;
      });

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: const Color(0xFFF5EFE6),
          icon: Icon(Icons.check_circle, color: green, size: 75),
          title: const Text('Réservation confirmée !'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.property['name'] ?? '',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 15),

              Text('Date : $date'),
              Text('Heure : $time'),

              const SizedBox(height: 15),

              const Text(
                'Votre réservation de démonstration '
                'a été enregistrée sur cet appareil.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text('Terminer', style: TextStyle(color: green)),
            ),
          ],
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’enregistrer la réservation.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isBooking = false;
        });
      }
    }
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(color: green, fontSize: 23, fontWeight: FontWeight.bold),
    );
  }

  Widget timeButton(String time) {
    final available = isAvailable(time);
    final selected = selectedTime == time;

    return ChoiceChip(
      label: Text(available ? time : '$time - Indisponible'),
      selected: selected,
      selectedColor: green,
      backgroundColor: Colors.white,
      disabledColor: Colors.grey.shade300,
      checkmarkColor: gold,
      padding: const EdgeInsets.all(12),
      labelStyle: TextStyle(
        color: !available
            ? Colors.grey
            : selected
            ? gold
            : green,
      ),
      onSelected: available && !isBooking
          ? (value) {
              setState(() {
                selectedTime = value ? time : null;
              });
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE6),

      appBar: AppBar(
        title: const Text('Réserver une visite'),
        backgroundColor: green,
        foregroundColor: gold,
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),

          child: ListView(
            padding: const EdgeInsets.all(24),

            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  widget.property['image']!,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                widget.property['name']!,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Icon(Icons.location_on_outlined, color: green),
                  Expanded(child: Text(widget.property['city']!)),
                ],
              ),

              const SizedBox(height: 10),

              Text(
                widget.property['price']!,
                style: TextStyle(
                  color: green,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              sectionTitle('Planifiez votre visite'),

              const SizedBox(height: 12),

              const Text('Choisissez la date et l’heure qui vous conviennent.'),

              const SizedBox(height: 10),

              const Text(
                'Créneaux fictifs de démonstration.',
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 25),

              sectionTitle('1. Choisir une date'),

              const SizedBox(height: 15),

              OutlinedButton.icon(
                onPressed: isBooking ? null : chooseDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(formattedDate),
                style: OutlinedButton.styleFrom(
                  foregroundColor: green,
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.all(20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              sectionTitle('2. Horaires disponibles'),

              const SizedBox(height: 20),

              if (isLoading)
                Column(
                  children: [
                    CircularProgressIndicator(color: green),
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: loadReservations,
                      child: const Text('Recharger'),
                    ),
                  ],
                )
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: timeSlots.map(timeButton).toList(),
                ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Icon(Icons.circle, color: green, size: 15),
                  const SizedBox(width: 8),
                  const Text('Disponible'),
                  const SizedBox(width: 25),
                  Icon(Icons.circle, color: Colors.grey.shade400, size: 15),
                  const SizedBox(width: 8),
                  const Text('Indisponible'),
                ],
              ),

              const SizedBox(height: 30),

              if (selectedTime != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: green),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sectionTitle('Votre réservation'),

                      const SizedBox(height: 12),

                      Text('Date : $formattedDate'),

                      Text('Heure : $selectedTime'),

                      const Text('Durée : 30 minutes'),
                    ],
                  ),
                ),

              const SizedBox(height: 25),

              ElevatedButton.icon(
                onPressed: isLoading || isBooking || selectedTime == null
                    ? null
                    : confirmBooking,

                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: gold,
                  padding: const EdgeInsets.all(20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),

                icon: const Icon(Icons.event_available),

                label: Text(
                  isBooking ? 'Enregistrement...' : 'Confirmer la réservation',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              OutlinedButton.icon(
                onPressed: isBooking ? null : () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Retour au bien'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: green,
                  padding: const EdgeInsets.all(18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
