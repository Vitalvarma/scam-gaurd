import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/models.dart';
import '../../core/theme.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<FamilyContact> contacts = [];
  bool loading = true;
  String? storageMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedContacts = preferences.getStringList('family_contacts') ?? [];
      final loadedContacts = <FamilyContact>[];
      var unreadableCount = 0;

      for (final savedContact in savedContacts) {
        try {
          final decoded = jsonDecode(savedContact);
          if (decoded is Map<String, dynamic>) {
            loadedContacts.add(FamilyContact.fromJson(decoded));
          } else {
            unreadableCount++;
          }
        } on FormatException {
          unreadableCount++;
        } on TypeError {
          unreadableCount++;
        }
      }

      if (!mounted) return;
      setState(() {
        contacts = loadedContacts;
        loading = false;
        if (unreadableCount > 0) {
          storageMessage =
              '$unreadableCount saved contact(s) could not be read.';
        }
      });
    } on PlatformException catch (error) {
      _showStorageError(
        'Could not load contacts: ${error.message ?? 'storage error'}',
      );
    } on MissingPluginException {
      _showStorageError('Contact storage is unavailable in this build.');
    }
  }

  Future<void> _save() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setStringList(
        'family_contacts',
        contacts.map((contact) => jsonEncode(contact.toJson())).toList(),
      );
      if (mounted && storageMessage != null) {
        setState(() => storageMessage = null);
      }
    } on PlatformException catch (error) {
      _showStorageError(
        'Could not save contacts: ${error.message ?? 'storage error'}',
      );
    } on MissingPluginException {
      _showStorageError('Contact storage is unavailable in this build.');
    }
  }

  void _showStorageError(String message) {
    if (!mounted) return;
    setState(() {
      loading = false;
      storageMessage = message;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _add() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add trusted contact'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a name.'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  hintText: '+1 555 123 4567',
                ),
                validator: _validatePhone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    nameController.dispose();
    phoneController.dispose();
    if (accepted != true || !mounted) return;

    setState(() {
      contacts = [
        ...contacts,
        FamilyContact(name: name, phone: phone),
      ];
    });
    await _save();
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^\+?[0-9\s()-]+$').hasMatch(phone) ||
        digits.length < 7 ||
        digits.length > 15) {
      return 'Enter a valid phone number (7-15 digits).';
    }
    return null;
  }

  Future<void> _testSms(FamilyContact contact) async {
    final uri = Uri(
      scheme: 'sms',
      path: contact.phone,
      queryParameters: {
        'body':
            'ScamGuard test: this is a test alert from your trusted contact setup. No scam has been detected.',
      },
    );
    try {
      if (!await launchUrl(uri) && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the SMS app.')),
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not open the SMS app: ${error.message ?? 'unavailable'}',
            ),
          ),
        );
      }
    }
  }

  Future<void> _remove(FamilyContact contact) async {
    setState(
      () => contacts = contacts.where((item) => item != contact).toList(),
    );
    await _save();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text(
            'Family protection',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            IconButton(
              onPressed: _add,
              icon: const Icon(Icons.person_add_alt_1),
              tooltip: 'Add trusted contact',
            ),
          ],
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Your trusted circle',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add people you trust to help verify suspicious calls.',
                    style: TextStyle(color: AppTheme.muted),
                  ),
                  if (storageMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      storageMessage!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (contacts.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Text(
                        'No trusted contacts added yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.muted),
                      ),
                    ),
                  ...contacts.map(
                    (contact) => Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.surface2,
                          child: Icon(Icons.person, color: AppTheme.mint),
                        ),
                        title: Text(contact.name),
                        subtitle: Text(contact.phone),
                        trailing: PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'test') _testSms(contact);
                            if (action == 'delete') _remove(contact);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'test',
                              child: Text('Test SMS'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Remove'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'A test opens your messaging app; review and send it yourself. '
                    'Automatic alerts are not implemented. Avoid including OTPs, '
                    'PINs, recordings, or full transcripts in messages.',
                    style: TextStyle(
                      color: AppTheme.muted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
      );
}
