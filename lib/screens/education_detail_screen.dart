import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

/// Screen showing every field of a single [Education] entry.
///
/// Logged-in users also get a Delete action that calls the authenticated
/// `DELETE /api/v1/education/<id>/` endpoint. The screen pops with `true`
/// after a deletion so the list can refresh.
class EducationDetailScreen extends StatefulWidget {
  const EducationDetailScreen({super.key, required this.education});

  final Education education;

  @override
  State<EducationDetailScreen> createState() => _EducationDetailScreenState();
}

class _EducationDetailScreenState extends State<EducationDetailScreen> {
  bool _isDeleting = false;

  Education get _education => widget.education;

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete education?'),
        content: Text('"${_education.institution}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !mounted) return;

    final api = context.read<ApiClient>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isDeleting = true);
    try {
      final done = await runAuthenticated(context, (token) async {
        await api.deleteEducation(_education.id!, token: token);
        return true;
      });
      if (!mounted || done != true) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Education deleted.')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.statusCode == 403
                ? 'Only the portfolio owner can delete education (403).'
                : 'Failed to delete education (${e.statusCode}).',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not reach the server.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final hasThumbnail = _education.thumbnail.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(_education.institution),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          if (isLoggedIn && _education.id != null)
            IconButton(
              tooltip: 'Delete',
              onPressed: _isDeleting ? null : _delete,
              icon: _isDeleting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.purple.shade50,
                  child: hasThumbnail
                      ? ClipOval(
                          child: Image.network(
                            _education.thumbnail,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.school, color: Colors.purple),
                          ),
                        )
                      : const Icon(Icons.school, color: Colors.purple),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _education.institution,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _DetailRow(label: 'Degree', value: _education.degree),
            _DetailRow(label: 'Period', value: _education.period),
            const Text(
              'Courses',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            if (_education.courses.isEmpty)
              const Text('-')
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final course in _education.courses)
                    Chip(label: Text(course)),
                ],
              ),
            const SizedBox(height: 12),
            _DetailRow(
              label: 'Thumbnail URL',
              value: hasThumbnail ? _education.thumbnail : '-',
            ),
            _DetailRow(label: 'Display Order', value: '${_education.order}'),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          SelectableText(value),
        ],
      ),
    );
  }
}
