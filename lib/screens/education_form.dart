import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/utils/formatters.dart';
import 'package:myportofolio_mobile/utils/validators.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/date_field.dart';
import 'package:myportofolio_mobile/widgets/form_text_field.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Screen with a form that creates an education entry through the REST API.
///
/// Callers open it behind `ensureLoggedIn(context)`; saving runs through
/// [runAuthenticated], which re-prompts the login when the token is no
/// longer valid. When [returnsToList] is true (opened from the list screen)
/// the form pops with `true` after a successful save so the list refreshes;
/// otherwise "View List" replaces the form with a freshly loaded list.
class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key, this.returnsToList = false});

  final bool returnsToList;

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _institutionController = TextEditingController();
  final _degreeController = TextEditingController();
  final _coursesController = TextEditingController();
  final _thumbnailController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _ongoing = false;
  bool _isSubmitting = false;

  /// True once the user has typed or picked anything.
  bool get _isDirty =>
      _institutionController.text.isNotEmpty ||
      _degreeController.text.isNotEmpty ||
      _coursesController.text.isNotEmpty ||
      _thumbnailController.text.isNotEmpty ||
      _startDate != null ||
      _endDate != null ||
      _ongoing;

  @override
  void dispose() {
    _institutionController.dispose();
    _degreeController.dispose();
    _coursesController.dispose();
    _thumbnailController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _institutionController.clear();
    _degreeController.clear();
    _coursesController.clear();
    _thumbnailController.clear();
    setState(() {
      _startDate = null;
      _endDate = null;
      _ongoing = false;
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
  }

  Education _buildEducation() {
    return Education(
      institution: _institutionController.text.trim(),
      degree: _degreeController.text.trim(),
      period: formatPeriod(_startDate!, _ongoing ? null : _endDate),
      courses: parseCourses(_coursesController.text),
      thumbnail: _thumbnailController.text.trim(),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final api = context.read<ApiClient>();
    final education = _buildEducation();
    setState(() => _isSubmitting = true);
    Education? created;
    try {
      created = await runAuthenticated(
        context,
        (token) => api.createEducation(education, token: token),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _showError(switch (e.statusCode) {
        400 => 'The server rejected the data (400): ${e.message}',
        403 => 'Only the portfolio owner can add education (403).',
        _ => 'Failed to save education (${e.statusCode}).',
      });
    } catch (_) {
      if (!mounted) return;
      _showError('Could not reach the server.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
    if (mounted && created != null) await _showSuccessDialog(created);
  }

  Future<void> _showSuccessDialog(Education education) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Education added successfully!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Institution: ${education.institution}'),
                Text('Degree: ${education.degree}'),
                Text('Period: ${education.period}'),
                Text(
                  'Courses: ${education.courses.isEmpty ? '-' : education.courses.join(', ')}',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Add Another'),
              onPressed: () {
                Navigator.pop(dialogContext);
                _resetForm();
              },
            ),
            TextButton(
              child: const Text('View List'),
              onPressed: () {
                Navigator.pop(dialogContext);
                if (widget.returnsToList) {
                  Navigator.pop(context, true);
                } else {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EducationListScreen(),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  /// Asks before leaving with unsaved input. Returns true if leaving is fine.
  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text(
          'The education you are entering has not been saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmDiscard()) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Add Education Form'),
          centerTitle: true,
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
        drawer: const LeftDrawer(),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // === Institution ===
                FormTextField(
                  label: 'Institution',
                  hint: 'Example: Universitas Indonesia',
                  controller: _institutionController,
                  onChanged: (_) => setState(() {}),
                  validator: Validators.combine([
                    Validators.required('Institution'),
                    Validators.length('Institution', min: 2, max: 255),
                  ]),
                ),

                // === Degree ===
                FormTextField(
                  label: 'Degree',
                  hint: 'Example: Bachelor of Computer Science',
                  controller: _degreeController,
                  onChanged: (_) => setState(() {}),
                  validator: Validators.combine([
                    Validators.required('Degree'),
                    Validators.length('Degree', min: 2, max: 255),
                  ]),
                ),

                // === Start Date ===
                DateField(
                  label: 'Start Date',
                  value: _startDate,
                  lastDate: DateTime.now(),
                  onChanged: (date) => setState(() => _startDate = date),
                  validator: (date) =>
                      Validators.requiredDate(date, 'start date'),
                ),

                // === Ongoing checkbox ===
                CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('Still studying here'),
                  value: _ongoing,
                  onChanged: (checked) {
                    setState(() {
                      _ongoing = checked ?? false;
                      if (_ongoing) _endDate = null;
                    });
                  },
                ),

                // === End Date ===
                DateField(
                  label: 'End Date',
                  value: _endDate,
                  enabled: !_ongoing,
                  onChanged: (date) => setState(() => _endDate = date),
                  validator: (date) {
                    if (_ongoing) return null;
                    return Validators.requiredDate(date, 'end date') ??
                        Validators.dateOrder(_startDate, date);
                  },
                ),

                // === Courses ===
                FormTextField(
                  label: 'Courses',
                  hint: 'Optional, comma separated: PBP, SDA, Basis Data',
                  controller: _coursesController,
                  maxLines: 3,
                  onChanged: (_) => setState(() {}),
                  validator: Validators.courses,
                ),

                // === Thumbnail ===
                FormTextField(
                  label: 'Thumbnail URL (Optional)',
                  hint: 'https://example.com/logo.png',
                  controller: _thumbnailController,
                  keyboardType: TextInputType.url,
                  onChanged: (_) => setState(() {}),
                  validator: Validators.combine([
                    Validators.length('Thumbnail URL', max: 200),
                    Validators.url,
                  ]),
                ),

                // === Buttons ===
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: _isDirty && !_isSubmitting
                            ? _resetForm
                            : null,
                        child: const Text('Reset'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor: WidgetStateProperty.all(
                            Colors.indigo,
                          ),
                        ),
                        onPressed: _isSubmitting ? null : _submit,
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Save',
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
