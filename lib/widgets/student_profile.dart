import 'package:flutter/material.dart';

/// Profile card that shows the student info passed in from the home screen.
class StudentProfile extends StatelessWidget {
  final String name;
  final String program;
  final String degree;
  final String school;

  const StudentProfile({
    super.key,
    required this.name,
    required this.program,
    required this.degree,
    required this.school,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: colors.primaryContainer,
              child: Icon(Icons.school_rounded,
                  size: 32, color: colors.onPrimaryContainer),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    program,
                    style: TextStyle(fontSize: 14, color: colors.primary),
                  ),
                  Text(
                    degree,
                    style: TextStyle(
                        fontSize: 13, color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  Chip(
                    avatar: Icon(Icons.location_on_outlined,
                        size: 16, color: colors.tertiary),
                    label: Text(school),
                    labelStyle: const TextStyle(fontSize: 12),
                    visualDensity: VisualDensity.compact,
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
