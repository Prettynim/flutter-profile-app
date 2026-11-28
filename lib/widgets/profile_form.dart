import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../screens/summary_screen.dart';

/// Form where the user enters their name and preferences.
///
/// This is a StatefulWidget because the values change while the user
/// interacts with the inputs.
class ProfileForm extends StatefulWidget {
  /// Content shown above the form (intro header and profile card).
  final Widget header;

  /// Favorite categories chosen on the Favorites screen (passed down
  /// from the Profile screen so the summary can show them).
  final List<String> favorites;

  const ProfileForm({
    super.key,
    required this.header,
    this.favorites = const [],
  });

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  // Default values, also used when the form is cleared
  static const String defaultPlatform = 'Android';
  static const double defaultRating = 5;
  static const String defaultCategory = 'Games';

  static const List<String> categories = [
    'Games',
    'Social Media',
    'Shopping',
    'Education',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  bool _likesMobileApps = false;
  String _platform = defaultPlatform;
  double _rating = defaultRating;
  String _category = defaultCategory;

  // Changing this key rebuilds the dropdown so it shows the default again
  int _resetCount = 0;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// Checks the form and opens the summary screen.
  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus(); // hide the keyboard

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name first.')),
      );
      // Scroll back up so the user can see the name field
      Scrollable.ensureVisible(
        _formKey.currentContext!,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      return;
    }

    // Wait until the user comes back from the summary screen
    final startOver = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => SummaryScreen(
          name: _nameController.text.trim().replaceAll(RegExp(r' +'), ' '),
          likesMobileApps: _likesMobileApps,
          platform: _platform,
          rating: _rating.round(),
          category: _category,
          favorites: widget.favorites,
        ),
      ),
    );

    if (startOver == true) {
      _clearForm();
    }
  }

  /// Asks for confirmation before clearing the form (AlertDialog).
  Future<void> _confirmClear() async {
    FocusScope.of(context).unfocus();

    final clear = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: const Icon(Icons.refresh, size: 40),
          title: const Text('Clear the form?'),
          content: const Text(
            'Your name and preferences will be reset to the default values.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );

    if (clear == true) {
      _clearForm();
    }
  }

  /// Puts every input back to its default value.
  void _clearForm() {
    FocusScope.of(context).unfocus();
    _nameController.clear();
    _formKey.currentState?.reset();
    setState(() {
      _likesMobileApps = false;
      _platform = defaultPlatform;
      _rating = defaultRating;
      _category = defaultCategory;
      _resetCount++;
    });
  }

  /// Returns an error message, or null when the name is valid.
  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return 'Please enter your name';
    }
    // Must start and end with a letter, e.g. O'Brien, Lee-Park
    if (!RegExp(r"^\p{L}[\p{L} '’-]*\p{L}$", unicode: true).hasMatch(name)) {
      return 'Use letters only (- and \' allowed)';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                widget.header,
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your Preferences',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          _buildNameField(),
                          const SizedBox(height: 4),
                          _buildCheckbox(),
                          const Divider(height: 16),
                          _buildPlatformRadios(),
                          const Divider(height: 16),
                          _buildRatingSlider(),
                          const SizedBox(height: 8),
                          _buildCategoryDropdown(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        _buildButtons(), // stays at the bottom of the screen
      ],
    );
  }

  // TextField for the user's name
  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _submitForm(),
      inputFormatters: [
        // Letters, spaces, hyphens and apostrophes only
        FilteringTextInputFormatter.allow(RegExp(r"[\p{L} '’-]", unicode: true)),
        LengthLimitingTextInputFormatter(40),
      ],
      decoration: const InputDecoration(
        labelText: 'Your name',
        hintText: 'e.g. Young Min Kim',
        helperText: "Letters only (- and ' allowed)",
        prefixIcon: Icon(Icons.person_outline),
      ),
      validator: _validateName,
    );
  }

  // Checkbox: I like mobile apps
  Widget _buildCheckbox() {
    return CheckboxListTile(
      title: const Text('I like mobile apps'),
      value: _likesMobileApps,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      onChanged: (value) {
        setState(() {
          _likesMobileApps = value ?? false;
        });
      },
    );
  }

  // Radio buttons: Android or iOS (only one can be selected)
  Widget _buildPlatformRadios() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(Icons.smartphone, 'Preferred platform'),
        RadioGroup<String>(
          groupValue: _platform,
          onChanged: (value) {
            setState(() {
              _platform = value!;
            });
          },
          child: const Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title: Text('Android'),
                  value: 'Android',
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: Text('iOS'),
                  value: 'iOS',
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Slider from 1 to 10 with the selected value shown on the right
  Widget _buildRatingSlider() {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _sectionTitle(
                  Icons.favorite_border, 'Rate mobile apps (1–10)'),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_rating.round()} / 10',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: _rating,
          min: 1,
          max: 10,
          divisions: 9,
          label: _rating.round().toString(),
          onChanged: (value) {
            setState(() {
              _rating = value;
            });
          },
        ),
      ],
    );
  }

  // Dropdown for the favorite app category
  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      key: ValueKey(_resetCount),
      initialValue: _category,
      decoration: const InputDecoration(
        labelText: 'Favorite app category',
        prefixIcon: Icon(Icons.category_outlined),
      ),
      items: categories.map((category) {
        return DropdownMenuItem<String>(
          value: category,
          child: Text(category),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _category = value!;
        });
      },
    );
  }

  // Clear and Submit buttons, always visible at the bottom
  Widget _buildButtons() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _confirmClear,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Clear'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: _submitForm,
                    icon: const Icon(Icons.send_rounded),
                    label:
                        const Text('Submit', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Small icon + bold title used above the radio buttons and slider
  Widget _sectionTitle(IconData icon, String title) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
