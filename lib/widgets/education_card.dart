import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';

/// Card summarising one [Education] entry in the education list.
class EducationCard extends StatelessWidget {
  const EducationCard({super.key, required this.education, this.onTap});

  final Education education;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.purple,
          foregroundColor: Colors.white,
          child: Icon(Icons.school),
        ),
        title: Text(
          education.institution,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${education.degree}\n${education.period}'),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
