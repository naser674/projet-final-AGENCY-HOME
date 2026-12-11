import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/property_service.dart';

class BookingScreen extends StatefulWidget {
  final Map<String, String> property;

  const BookingScreen({super.key, required this.property});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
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

  final SharedPreferencesAsync prefs = SharedPreferencesAsync();

  DateTime selectedDate = DateUtils.dateOnly(DateTime.now());

  String? selectedTime;

  bool isLoading = true;
  bool isBooking = false;
  bool loadFailed = false;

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

  String get propertyId => widget.property['id'] ?? '';

  String get storageKey => 'agency_home_bookings_$propertyId';

  Map<String, String>? get currentProperty =>
      PropertyService.getProperty(propertyId);

  String get propertyStatus {
    final property = currentProperty;

    if (property == null) {
      return 'Supprimé';
    }

    return property['status'] ?? 'Disponible';
  }

  bool get propertyAvailable => propertyStatus == 'Disponible';

  Color get statusColor {
    switch (propertyStatus) {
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

  String get unavailableMessage {
    switch (propertyStatus) {
      case 'Vendu':
        return 'Cette propriété a été vendue. '
            'Les réservations sont fermées.';

      case 'Déjà loué':
        return 'Cette propriété est déjà louée. '
            'Vous ne pouvez plus réserver de visite.';

      case 'Réservé':
        return 'Cette propriété est actuellement réservée.';

      case 'Supprimé':
        return 'Cette annonce a été supprimée du catalogue.';

      default:
        return 'Cette propriété est indisponible.';
    }
  }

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

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> loadReservations() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      loadFailed = false;
    });

    try {
      await PropertyService.init();

      final saved = await prefs.getStringList(storageKey) ?? [];

      if (!mounted) return;

      setState(() {
        reservations = saved.toSet();
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadFailed = true;
      });

      showMessage('Impossible de charger les disponibilités.');
    }
  }

  bool isAvailable(String time) {
    if (!propertyAvailable || isLoading || loadFailed) {
      return false;
    }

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
    if (!propertyAvailable || isBooking || isLoading || loadFailed) {
      return;
    }

    final today = DateUtils.dateOnly(DateTime.now());

    final lastDate = today.add(const Duration(days: 90));

    final date = await showDatePicker(
      context: context,

      initialDate:
          selectedDate.isBefore(today) || selectedDate.isAfter(lastDate)
          ? today
          : selectedDate,

      firstDate: today,
      lastDate: lastDate,

      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: ahText,
              onPrimary: ahDark ? green : gold,
              surface: ahBg,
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
    if (isBooking || isLoading || loadFailed) {
      return;
    }

    // Vérification du statut actuel du bien.
    if (!propertyAvailable) {
      setState(() {
        selectedTime = null;
      });

      showMessage(unavailableMessage);
      return;
    }

    final time = selectedTime;

    if (time == null || !isAvailable(time)) {
      showMessage('Veuillez sélectionner un horaire disponible.');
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

      // Nouvelle vérification avant la sauvegarde.
      if (!propertyAvailable) {
        setState(() {
          selectedTime = null;
        });

        showMessage(unavailableMessage);
        return;
      }

      if (saved.contains(key)) {
        setState(() {
          reservations = saved.toSet();
          selectedTime = null;
        });

        showMessage('Ce créneau est déjà réservé.');
        return;
      }

      if (!isAvailable(time)) {
        setState(() {
          selectedTime = null;
        });

        showMessage('Ce créneau n’est plus disponible.');
        return;
      }

      final updated = {...saved, key};

      await prefs.setStringList(storageKey, updated.toList());

      if (!mounted) return;

      setState(() {
        reservations = updated;
        selectedTime = null;
      });

      await showDialog<void>(
        context: context,
        barrierDismissible: false,

        builder: (dialogContext) => AlertDialog(
          backgroundColor: ahBg,

          icon: Icon(Icons.check_circle, color: ahText, size: 75),

          title: const Text('Réservation confirmée !'),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              Text(
                currentProperty?['name'] ?? widget.property['name'] ?? '',

                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 15),

              Text('Référence : $propertyId'),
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
              onPressed: () => Navigator.pop(dialogContext),

              child: Text('Terminer', style: TextStyle(color: ahText)),
            ),
          ],
        ),
      );
    } catch (_) {
      if (!mounted) return;

      showMessage('Impossible d’enregistrer la réservation.');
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

      style: TextStyle(
        color: ahText,
        fontSize: 23,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget timeButton(String time) {
    final available = isAvailable(time);
    final selected = selectedTime == time;

    return ChoiceChip(
      label: Text(available ? time : '$time - Indisponible'),

      selected: selected,
      selectedColor: green,
      backgroundColor: ahSurface,
      disabledColor: ahDark ? const Color(0xFF35433D) : Colors.grey.shade300,
      checkmarkColor: gold,

      padding: const EdgeInsets.all(12),

      labelStyle: TextStyle(
        color: !available
            ? ahMuted
            : selected
            ? gold
            : ahText,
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

  Widget propertyHeader() {
    final property = currentProperty ?? widget.property;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),

          child: Stack(
            children: [
              Image.asset(
                property['image'] ?? 'assets/images/agency_001.jpg',

                height: 250,
                width: double.infinity,
                fit: BoxFit.cover,

                errorBuilder: (context, error, stack) {
                  return SizedBox(
                    height: 250,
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

              if (!isLoading && !loadFailed)
                Positioned(
                  top: 15,
                  left: 15,

                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),

                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Text(
                      propertyStatus.toUpperCase(),

                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Text(
          property['name'] ?? '',

          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: ahText,
          ),
        ),

        const SizedBox(height: 10),

        Text('Référence : $propertyId', style: TextStyle(color: ahMuted)),

        const SizedBox(height: 10),

        Row(
          children: [
            Icon(Icons.location_on_outlined, color: ahText),

            const SizedBox(width: 5),

            Expanded(child: Text(property['city'] ?? '')),
          ],
        ),

        const SizedBox(height: 10),

        Text(
          property['price'] ?? '',

          style: TextStyle(
            color: ahText,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget unavailableCard() {
    return Container(
      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: ahSurface,

        border: Border.all(color: ahStatus(statusColor), width: 2),

        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        children: [
          Icon(Icons.event_busy, size: 80, color: ahStatus(statusColor)),

          const SizedBox(height: 20),

          Text(
            'Réservation indisponible',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: ahStatus(statusColor),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            unavailableMessage,
            textAlign: TextAlign.center,

            style: const TextStyle(fontSize: 16),
          ),

          const SizedBox(height: 20),

          const Text(
            'Vous pouvez consulter les autres '
            'propriétés disponibles.',

            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget bookingForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        sectionTitle('Planifiez votre visite'),

        const SizedBox(height: 12),

        const Text(
          'Choisissez la date et l’heure '
          'qui vous conviennent.',
        ),

        const SizedBox(height: 10),

        Text(
          'Créneaux fictifs de démonstration.',

          style: TextStyle(color: ahMuted),
        ),

        const SizedBox(height: 25),

        sectionTitle('1. Choisir une date'),

        const SizedBox(height: 15),

        OutlinedButton.icon(
          onPressed: isBooking ? null : chooseDate,

          icon: const Icon(Icons.calendar_month),

          label: Text(formattedDate),

          style: OutlinedButton.styleFrom(
            foregroundColor: ahText,
            backgroundColor: ahSurface,
            padding: const EdgeInsets.all(20),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),

        const SizedBox(height: 30),

        sectionTitle('2. Horaires disponibles'),

        const SizedBox(height: 20),

        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: timeSlots.map(timeButton).toList(),
        ),

        const SizedBox(height: 20),

        Wrap(
          spacing: 25,
          runSpacing: 10,

          children: [
            Row(
              mainAxisSize: MainAxisSize.min,

              children: [
                Icon(Icons.circle, color: ahText, size: 15),

                const SizedBox(width: 8),

                const Text('Disponible'),
              ],
            ),

            Row(
              mainAxisSize: MainAxisSize.min,

              children: [
                Icon(Icons.circle, color: Colors.grey.shade400, size: 15),

                const SizedBox(width: 8),

                const Text('Indisponible'),
              ],
            ),
          ],
        ),

        const SizedBox(height: 30),

        if (selectedTime != null)
          Container(
            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: ahSurface,

              borderRadius: BorderRadius.circular(15),

              border: Border.all(color: ahText),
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
          onPressed:
              isLoading ||
                  isBooking ||
                  selectedTime == null ||
                  !propertyAvailable ||
                  loadFailed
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

          icon: isBooking
              ? const SizedBox(
                  width: 20,
                  height: 20,

                  child: CircularProgressIndicator(color: gold, strokeWidth: 2),
                )
              : const Icon(Icons.event_available),

          label: Text(
            isBooking ? 'Enregistrement...' : 'Confirmer la réservation',

            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget loadingCard() {
    return Padding(
      padding: const EdgeInsets.all(30),

      child: Column(
        children: [
          CircularProgressIndicator(color: ahText),

          const SizedBox(height: 20),

          const Text('Chargement des disponibilités...'),
        ],
      ),
    );
  }

  Widget errorCard() {
    return Column(
      children: [
        const Icon(Icons.error_outline, color: Colors.red, size: 65),

        const SizedBox(height: 15),

        const Text(
          'Impossible de charger les disponibilités.',
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 15),

        OutlinedButton.icon(
          onPressed: loadReservations,

          icon: const Icon(Icons.refresh),

          label: const Text('Réessayer'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ahBg,

      appBar: AppBar(
        title: const Text('Réserver une visite'),
        backgroundColor: green,
        foregroundColor: gold,

        actions: [
          IconButton(
            tooltip: 'Actualiser les disponibilités',

            onPressed: isBooking || isLoading ? null : loadReservations,

            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),

          child: ListView(
            padding: const EdgeInsets.all(24),

            children: [
              propertyHeader(),

              const SizedBox(height: 30),

              if (isLoading)
                loadingCard()
              else if (loadFailed)
                errorCard()
              else if (!propertyAvailable)
                unavailableCard()
              else
                bookingForm(),

              const SizedBox(height: 20),

              OutlinedButton.icon(
                onPressed: isBooking ? null : () => Navigator.pop(context),

                icon: const Icon(Icons.arrow_back),

                label: const Text('Retour au bien'),

                style: OutlinedButton.styleFrom(
                  foregroundColor: ahText,
                  padding: const EdgeInsets.all(18),
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}
