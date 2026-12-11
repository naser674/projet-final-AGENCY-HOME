import 'package:flutter/material.dart';

import '../data/properties_data.dart';
import '../services/auth_service.dart';
import '../services/property_service.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  bool get ahDark => Theme.of(context).brightness == Brightness.dark;

  Color get ahBg => ahDark ? const Color(0xFF121C18) : beige;

  Color get ahText => ahDark ? gold : green;

  Color get ahSurface => ahDark ? const Color(0xFF20332A) : Colors.white;

  Color get ahMuted => ahDark ? Colors.white70 : Colors.grey.shade700;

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

  String selectedCity = 'Paris';
  String selectedNeighborhood = 'Montmartre';
  String selectedCategory = 'Maison';
  String selectedType = 'vente';
  String selectedImage = 'assets/images/agency_001.jpg';

  bool isSaving = false;

  List<String> get images => List.generate(
    100,
    (index) =>
        'assets/images/agency_${(index + 1).toString().padLeft(3, '0')}.jpg',
  );

  Future<void> saveProperty() async {
    if (isSaving || !AuthService.isAdmin) return;

    if (!formKey.currentState!.validate()) return;

    final bedrooms = int.parse(bedroomsController.text.trim());

    final rooms = int.parse(roomsController.text.trim());

    if (bedrooms > rooms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Le nombre de chambres ne peut pas dépasser '
            'le nombre de pièces.',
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

      final property = await PropertyService.addProperty(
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

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,

        builder: (dialogContext) => AlertDialog(
          backgroundColor: ahBg,

          icon: Icon(Icons.check_circle, size: 80, color: ahText),

          title: const Text('Propriété ajoutée !', textAlign: TextAlign.center),

          content: Text(
            "L'annonce ${property['reference']} "
            "a été enregistrée avec succès.",

            textAlign: TextAlign.center,
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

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

          content: Text('Impossible d’ajouter la propriété : $error'),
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
          color: ahText,
          fontSize: 23,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget textField({
    required TextEditingController controller,
    required String title,
    required IconData icon,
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

  Widget numberField({
    required TextEditingController controller,
    required String title,
    required IconData icon,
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
            onPressed: () {
              Navigator.pop(dialogContext);
            },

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
            height: 280,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),

        const SizedBox(height: 15),

        OutlinedButton.icon(
          onPressed: isSaving ? null : chooseImage,

          icon: const Icon(Icons.photo_library),

          label: const Text('Choisir une autre photo'),

          style: OutlinedButton.styleFrom(
            foregroundColor: ahText,
            padding: const EdgeInsets.all(18),
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'Photos illustratives disponibles dans le catalogue.',

          textAlign: TextAlign.center,

          style: TextStyle(color: ahMuted, fontSize: 13),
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

      child: const Column(
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: gold,

            child: Icon(Icons.add_home_work, color: green, size: 50),
          ),

          SizedBox(height: 20),

          Text(
            'Nouvelle propriété',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: gold,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 12),

          Text(
            'Complétez les informations pour publier '
            'une nouvelle annonce immobilière.',

            textAlign: TextAlign.center,

            style: TextStyle(color: Colors.white, fontSize: 15),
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
        title: const Text('Ajouter une propriété'),
        backgroundColor: green,
        foregroundColor: gold,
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

                sectionTitle('Informations générales'),

                textField(
                  controller: nameController,
                  title: 'Nom de la propriété',
                  icon: Icons.home_outlined,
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
                    });
                  },
                ),

                numberField(
                  controller: priceController,

                  title: selectedType == 'vente'
                      ? 'Prix de vente (€)'
                      : 'Loyer mensuel (€)',

                  icon: Icons.euro,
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
                  controller: surfaceController,
                  title: 'Surface (m²)',
                  icon: Icons.square_foot,
                ),

                numberField(
                  controller: roomsController,
                  title: 'Nombre de pièces',
                  icon: Icons.meeting_room_outlined,
                ),

                numberField(
                  controller: bedroomsController,
                  title: 'Nombre de chambres',
                  icon: Icons.bed_outlined,
                  minimum: 0,
                ),

                numberField(
                  controller: bathroomsController,
                  title: 'Nombre de salles de bain',
                  icon: Icons.bathtub_outlined,
                ),

                sectionTitle('Description'),

                textField(
                  controller: descriptionController,
                  title: 'Description de la propriété',
                  icon: Icons.description_outlined,
                  maxLines: 5,
                ),

                sectionTitle('Photo de la propriété'),

                imageSelector(),

                const SizedBox(height: 30),

                ElevatedButton.icon(
                  onPressed: isSaving ? null : saveProperty,

                  icon: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,

                          child: CircularProgressIndicator(
                            color: gold,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.publish),

                  label: Text(
                    isSaving ? 'Enregistrement...' : 'Publier la propriété',

                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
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

                  icon: const Icon(Icons.close),

                  label: const Text('Annuler'),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: ahText,
                    padding: const EdgeInsets.all(18),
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
