import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/idea.dart';
import '../providers/idea_provider.dart';

class SubmitIdeaScreen extends StatefulWidget {
  const SubmitIdeaScreen({super.key});

  @override
  State<SubmitIdeaScreen> createState() => _SubmitIdeaScreenState();
}

class _SubmitIdeaScreenState extends State<SubmitIdeaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _tagCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool stay}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final idea = Idea(
      name: _nameCtrl.text.trim(),
      tagline: _tagCtrl.text.trim(),
      description: _descCtrl.text.trim(),
    );
    Provider.of<IdeaProvider>(context, listen: false).addIdea(idea);
    await Future.delayed(const Duration(milliseconds: 150));
    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Submitted — AI rating ${idea.rating}/100'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => Navigator.pushNamed(context, '/ideas'),
        ),
      ),
    );

    if (stay) {
      _formKey.currentState!.reset();
      _nameCtrl.clear();
      _tagCtrl.clear();
      _descCtrl.clear();
      FocusScope.of(context).unfocus();
    } else {
      Navigator.pushReplacementNamed(context, '/ideas');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Idea')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Startup Name'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a name' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _tagCtrl,
                decoration: const InputDecoration(labelText: 'Tagline'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a tagline' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 6,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Enter a description'
                    : null,
              ),
              const SizedBox(height: 12),
              if (_loading) const Center(child: CircularProgressIndicator()),
              if (!_loading)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _submit(stay: true),
                        child: const Text('Save & Add Another'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _submit(stay: false),
                        child: const Text('Save & View Ideas'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
