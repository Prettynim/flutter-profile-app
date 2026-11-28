import 'package:flutter/material.dart';

/// Shows the information the user submitted on the form.
///
/// Returns true to the form screen when the user taps Start Over,
/// or false when the user taps Edit.
class SummaryScreen extends StatelessWidget {
  final String name;
  final bool likesMobileApps;
  final String platform;
  final int rating;
  final String category;
  final List<String> favorites;

  const SummaryScreen({
    super.key,
    required this.name,
    required this.likesMobileApps,
    required this.platform,
    required this.rating,
    required this.category,
    this.favorites = const [],
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Summary'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thank-you header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.primary, colors.tertiary],
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded,
                        color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Thank you, $name!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your answers',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Submitted values
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    _summaryRow(context, Icons.person_outline, 'Name', name),
                    const Divider(height: 1),
                    _summaryRow(context, Icons.thumb_up_outlined,
                        'Likes mobile apps', likesMobileApps ? 'Yes' : 'No'),
                    const Divider(height: 1),
                    _summaryRow(context, Icons.smartphone,
                        'Preferred platform', platform),
                    const Divider(height: 1),
                    _summaryRow(context, Icons.favorite_border, 'Rating',
                        '$rating / 10'),
                    const Divider(height: 1),
                    _summaryRow(context, Icons.category_outlined,
                        'Favorite category', category),
                    const Divider(height: 1),
                    _summaryRow(context, Icons.favorite_outline,
                        'My favorites',
                        favorites.isEmpty ? 'None' : favorites.join(', ')),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Edit and Start Over buttons, always visible at the bottom
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pop(context, true),
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Start Over',
                        style: TextStyle(fontSize: 16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // One line of the summary: icon, label on the left, value on the right
  Widget _summaryRow(
      BuildContext context, IconData icon, String label, String value) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 22, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: TextStyle(color: colors.onSurfaceVariant)),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
