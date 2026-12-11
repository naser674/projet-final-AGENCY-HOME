import 'package:flutter/material.dart';

import '../data/properties_data.dart';
import '../services/auth_service.dart';
import '../services/property_service.dart';

class EditPropertyScreen extends StatefulWidget {
  final Map<String, String> property;

  const EditPropertyScreen({super.key, required this.property});

  @override
  State<EditPropertyScreen> createState() => _EditPropertyScreenState();
}

class _EditPropertyScreenState extends State<EditPropertyScreen> {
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

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final surfaceController = TextEditingController();
  final roomsController = TextEditingController();
  final bedroomsController = TextEditingController();
  final bathroomsController = TextEditingController();
  final descriptionController = TextEditingController();

  late String selectedCity;
  late String selectedNeighborhood;
  late String selectedCategory;
  late String selectedType;
  late String selectedImage;
  late String selectedStatus;

  bool isSaving = false;

  List<String> get images => List.generate(
    100,
    (index) =>
        'assets/images/agency_${(index + 1).toString().padLeft(3, '0')}.jpg',
  );

  List<String> get statuses => [
    'Disponible',
    'Réservé',
    if (selectedType == 'vente') 'Vendu',
    if (selectedType == 'location') 'Déjà loué',
  ];

  String extractNumber(String? value) {
    return RegExp(r'\d+').firstMatch(value ?? '')?.group(0) ?? '';
  }

  Color get statusColor {
    switch (selectedStatus) {
      case 'Vendu':
        return Colors.red;

      case 'Déjà loué':
        return Colors.blue;

      case 'Réservé':
        return Colors.orange;

      default:
        return green;
    }
  }

  @override
  void initState() {
    super.initState();

    final property = widget.property;

    nameController.text = property['name'] ?? '';
    priceController.text = property['priceValue'] ?? '';

    surfaceController.text = extractNumber(property['surface']);

    roomsController.text = extractNumber(property['rooms']);

    bedroomsController.text = extractNumber(property['bedrooms']);

    bathroomsController.text = extractNumber(property['bathrooms']);

    descriptionController.text = property['description'] ?? '';

    selectedCity = PropertiesData.cities.contains(property['ville'])
        ? property['ville']!
        : PropertiesData.cities.first;

    final neighborhoods = PropertiesData.neighborhoods[selectedCity]!;

    selectedNeighborhood = neighborhoods.contains(property['neighborhood'])
        ? property['neighborhood']!
        : neighborhoods.first;

    selectedCategory = PropertiesData.categories.contains(property['category'])
        ? property['category']!
        : PropertiesData.categories.first;

    selectedType = property['type'] == 'location' ? 'location' : 'vente';

    selectedImage = property['image'] ?? 'assets/images/agency_001.jpg';

    selectedStatus = statuses.contains(property['status'])
        ? property['status']!
        : 'Disponible';
  }

  Future<void> saveChanges() async {
    if (isSaving || !AuthService.isAdmin) return;

    if (!formKey.currentState!.validate()) return;

    final rooms = int.parse(roomsController.text.trim());

    final bedrooms = int.parse(bedroomsController.text.trim());

    if (bedrooms > rooms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Le nombre de chambres ne peut pas '
            'dépasser le nombre de pièces.',
          ),
        ),
      );

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isSaving = true;
    });

    try {
      await PropertyService.init();

      final id = widget.property['id']!;

      final updatedProperty = PropertyService.buildProperty(
        id: id,
        name: nameController.text,
        city: selectedCity,
        neighborhood: selectedNeighborhood,
        category: selectedCategory,
        type: selectedType,

        price: int.parse(priceController.text.trim()),

        surface: int.parse(surfaceController.text.trim()),

        rooms: rooms,
        bedrooms: bedrooms,

        bathrooms: int.parse(bathroomsController.text.trim()),

        description: descriptionController.text,
        image: selectedImage,
      );

      updatedProperty['status'] = selectedStatus;

      final sameLocation =
          selectedCity == widget.property['ville'] &&
          selectedNeighborhood == widget.property['neighborhood'];

      if (sameLocation) {
        updatedProperty['address'] =
            widget.property['address'] ?? updatedProperty['address']!;
      } else {
        updatedProperty['latitude'] = '';
        updatedProperty['longitude'] = '';
        updatedProperty['streetAddress'] = '';
      }

      final success = await PropertyService.updateProperty(id, updatedProperty);

      if (!mounted) return;

      if (!success) {
        throw StateError('Propriété introuvable.');
      }

      await showDialog<void>(
        context: context,
        barrierDismissible: false,

        builder: (dialogContext) => AlertDialog(
          backgroundColor: ahBg,

          icon: Icon(Icons.check_circle, color: ahText, size: 80),

          title: const Text(
            'Propriété modifiée !',
            textAlign: TextAlign.center,
          ),

          content: Text(
            'Référence : $id\n'
            'Nouveau statut : $selectedStatus\n\n'
            'Les modifications ont été enregistrées.',

            textAlign: TextAlign.center,
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),

              child: const Text('Terminer'),
            ),
          ],
        ),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,

          content: Text('Impossible de modifier la propriété : $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Future<void> deleteProperty() async {
    if (isSaving || !AuthService.isAdmin) return;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la propriété ?'),

        icon: const Icon(
          Icons.warning_amber_rounded,
          color: Colors.red,
          size: 50,
        ),

        content: Text(
          "Voulez-vous supprimer définitivement "
          "${widget.property['name']} ?\n\n"
          "Cette action est irréversible.",
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),

            child: const Text('Annuler'),
          ),

          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),

            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),

            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      isSaving = true;
    });

    try {
      await PropertyService.init();

      final success = await PropertyService.deleteProperty(
        widget.property['id']!,
      );

      if (!mounted) return;

      if (!success) {
        throw StateError('Propriété introuvable.');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: green,

          content: Text('Propriété supprimée avec succès.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,

          content: Text('Impossible de supprimer : $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  InputDecoration decoration(String title, IconData icon) {
    return InputDecoration(
      labelText: title,

      prefixIcon: Icon(icon, color: ahText),

      filled: true,
      fillColor: ahSurface,

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),

        borderSide: BorderSide(color: ahText, width: 2),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 15),

      child: Text(
        title,

        style: TextStyle(
          fontSize: 23,
          color: ahText,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget textField(
    TextEditingController controller,
    String title,
    IconData icon, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),

      child: TextFormField(
        controller: controller,
        enabled: !isSaving,
        maxLines: maxLines,

        decoration: decoration(title, icon),

        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Ce champ est obligatoire';
          }

          return null;
        },
      ),
    );
  }

  Widget numberField(
    TextEditingController controller,
    String title,
    IconData icon, {
    int minimum = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),

      child: TextFormField(
        controller: controller,
        enabled: !isSaving,

        keyboardType: TextInputType.number,

        decoration: decoration(title, icon),

        validator: (value) {
          final number = int.tryParse(value?.trim() ?? '');

          if (number == null || number < minimum) {
            return 'Entrez un nombre valide';
          }

          return null;
        },
      ),
    );
  }

  Widget dropdown({
    required String title,
    required IconData icon,
    required String value,
    required List<String> values,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),

      child: DropdownButtonFormField<String>(
        key: ValueKey('$title-$value'),
        initialValue: value,
        isExpanded: true,

        decoration: decoration(title, icon),

        items: values.map((item) {
          return DropdownMenuItem(
            value: item,

            child: Text(
              item == 'vente'
                  ? 'À vendre'
                  : item == 'location'
                  ? 'À louer'
                  : item,
            ),
          );
        }).toList(),

        onChanged: isSaving ? null : onChanged,
      ),
    );
  }

  Widget statusButton({
    required String title,
    required String status,
    required IconData icon,
    required Color color,
  }) {
    final selected = selectedStatus == status;

    return OutlinedButton.icon(
      onPressed: isSaving
          ? null
          : () {
              setState(() {
                selectedStatus = status;
              });
            },

      icon: Icon(icon),

      label: Text(title),

      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? color : ahSurface,

        foregroundColor: selected ? Colors.white : ahStatus(color),

        side: BorderSide(color: ahStatus(color)),

        padding: const EdgeInsets.all(16),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget statusSection() {
    return Card(
      color: ahSurface,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            Container(
              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: statusColor,

                borderRadius: BorderRadius.circular(15),
              ),

              child: Text(
                'Statut sélectionné : $selectedStatus',

                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            statusButton(
              title: 'Remettre en disponibilité',
              status: 'Disponible',
              icon: Icons.check_circle_outline,
              color: green,
            ),

            const SizedBox(height: 12),

            statusButton(
              title: 'Marquer comme réservé',
              status: 'Réservé',
              icon: Icons.schedule,
              color: Colors.orange.shade800,
            ),

            const SizedBox(height: 12),

            if (selectedType == 'vente')
              statusButton(
                title: 'Marquer comme vendu',
                status: 'Vendu',
                icon: Icons.sell_outlined,
                color: Colors.red,
              ),

            if (selectedType == 'location')
              statusButton(
                title: 'Marquer comme déjà loué',
                status: 'Déjà loué',
                icon: Icons.key,
                color: Colors.blue,
              ),

            const SizedBox(height: 15),

            Text(
              'Enregistrez les modifications pour '
              'appliquer le nouveau statut.',

              textAlign: TextAlign.center,

              style: TextStyle(color: ahMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> chooseImage() async {
    final result = await showDialog<String>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        backgroundColor: ahBg,

        title: const Text('Choisir une photo'),

        content: SizedBox(
          width: 650,
          height: 500,

          child: GridView.builder(
            itemCount: images.length,

            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 160,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.2,
            ),

            itemBuilder: (context, index) {
              final image = images[index];

              return GestureDetector(
                onTap: () {
                  Navigator.pop(dialogContext, image);
                },

                child: Container(
                  clipBehavior: Clip.antiAlias,

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),

                    border: Border.all(
                      color: selectedImage == image ? gold : Colors.transparent,

                      width: 3,
                    ),
                  ),

                  child: Image.asset(
                    image,
                    fit: BoxFit.cover,

                    errorBuilder: (context, error, stack) {
                      return const Center(child: Icon(Icons.home));
                    },
                  ),
                ),
              );
            },
          ),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),

            child: const Text('Annuler'),
          ),
        ],
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      selectedImage = result;
    });
  }

  Widget imageSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),

          child: Image.asset(
            selectedImage,
            width: double.infinity,
            height: 280,
            fit: BoxFit.cover,

            errorBuilder: (context, error, stack) {
              return SizedBox(
                height: 280,

                child: Center(child: Icon(Icons.home, size: 75, color: ahText)),
              );
            },
          ),
        ),

        const SizedBox(height: 15),

        OutlinedButton.icon(
          onPressed: isSaving ? null : chooseImage,

          icon: const Icon(Icons.photo_library),

          label: const Text('Changer la photo'),

          style: OutlinedButton.styleFrom(
            foregroundColor: ahText,
            padding: const EdgeInsets.all(18),
          ),
        ),
      ],
    );
  }

  Widget header() {
    return Container(
      padding: const EdgeInsets.all(30),

      decoration: BoxDecoration(
        color: green,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        children: [
          const CircleAvatar(
            radius: 45,
            backgroundColor: gold,

            child: Icon(Icons.edit_note, size: 55, color: green),
          ),

          const SizedBox(height: 20),

          const Text(
            'Modifier la propriété',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: gold,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            "Référence : ${widget.property['id']}",

            style: const TextStyle(color: Colors.white, fontSize: 17),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    surfaceController.dispose();
    roomsController.dispose();
    bedroomsController.dispose();
    bathroomsController.dispose();
    descriptionController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthService.isAdmin) {
      return Scaffold(
        backgroundColor: ahBg,

        appBar: AppBar(
          title: const Text('Accès refusé'),
          backgroundColor: green,
          foregroundColor: gold,
        ),

        body: const Center(child: Text('Accès réservé aux administrateurs.')),
      );
    }

    return Scaffold(
      backgroundColor: ahBg,

      appBar: AppBar(
        title: const Text('Modifier une propriété'),
        backgroundColor: green,
        foregroundColor: gold,

        actions: [
          IconButton(
            tooltip: 'Supprimer la propriété',

            onPressed: isSaving ? null : deleteProperty,

            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),

          child: Form(
            key: formKey,

            child: ListView(
              padding: const EdgeInsets.all(24),

              children: [
                header(),

                sectionTitle('Statut de la propriété'),

                statusSection(),

                sectionTitle('Informations générales'),

                textField(
                  nameController,
                  'Nom de la propriété',
                  Icons.home_outlined,
                ),

                dropdown(
                  title: 'Catégorie',
                  icon: Icons.category_outlined,
                  value: selectedCategory,
                  values: PropertiesData.categories,

                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      selectedCategory = value;
                    });
                  },
                ),

                dropdown(
                  title: 'Type de transaction',
                  icon: Icons.sell_outlined,
                  value: selectedType,
                  values: ['vente', 'location'],

                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      selectedType = value;

                      if (!statuses.contains(selectedStatus)) {
                        selectedStatus = 'Disponible';
                      }
                    });
                  },
                ),

                numberField(
                  priceController,

                  selectedType == 'vente'
                      ? 'Prix de vente (€)'
                      : 'Loyer mensuel (€)',

                  Icons.euro,
                ),

                sectionTitle('Localisation'),

                dropdown(
                  title: 'Ville',
                  icon: Icons.location_city,
                  value: selectedCity,
                  values: PropertiesData.cities,

                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      selectedCity = value;

                      selectedNeighborhood =
                          PropertiesData.neighborhoods[value]!.first;
                    });
                  },
                ),

                dropdown(
                  title: 'Quartier',
                  icon: Icons.location_on_outlined,
                  value: selectedNeighborhood,

                  values: PropertiesData.neighborhoods[selectedCity]!,

                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      selectedNeighborhood = value;
                    });
                  },
                ),

                sectionTitle('Caractéristiques'),

                numberField(
                  surfaceController,
                  'Surface (m²)',
                  Icons.square_foot,
                ),

                numberField(
                  roomsController,
                  'Nombre de pièces',
                  Icons.meeting_room_outlined,
                ),

                numberField(
                  bedroomsController,
                  'Nombre de chambres',
                  Icons.bed_outlined,
                  minimum: 0,
                ),

                numberField(
                  bathroomsController,
                  'Nombre de salles de bain',
                  Icons.bathtub_outlined,
                ),

                sectionTitle('Description'),

                textField(
                  descriptionController,
                  'Description',
                  Icons.description_outlined,
                  maxLines: 5,
                ),

                sectionTitle('Photo de la propriété'),

                imageSelector(),

                const SizedBox(height: 30),

                ElevatedButton.icon(
                  onPressed: isSaving ? null : saveChanges,

                  icon: isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,

                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: gold,
                          ),
                        )
                      : const Icon(Icons.save_outlined),

                  label: Text(
                    isSaving
                        ? 'Enregistrement...'
                        : 'Enregistrer les modifications',
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: gold,

                    padding: const EdgeInsets.all(20),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                OutlinedButton.icon(
                  onPressed: isSaving ? null : () => Navigator.pop(context),

                  icon: const Icon(Icons.arrow_back),

                  label: const Text('Annuler'),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: ahText,
                    padding: const EdgeInsets.all(18),
                  ),
                ),

                const SizedBox(height: 30),

                const Divider(),

                sectionTitle('Suppression'),

                const Text(
                  'La suppression retire définitivement '
                  'cette annonce du catalogue.',
                ),

                const SizedBox(height: 15),

                OutlinedButton.icon(
                  onPressed: isSaving ? null : deleteProperty,

                  icon: const Icon(Icons.delete_forever),

                  label: const Text('Supprimer cette propriété'),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,

                    side: const BorderSide(color: Colors.red),

                    padding: const EdgeInsets.all(20),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
