import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/idea_provider.dart';
import '../models/idea.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _tagCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool stay, bool goToIdeas = false}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final idea = Idea(
      name: _nameCtrl.text.trim(),
      tagline: _tagCtrl.text.trim(),
      description: _descCtrl.text.trim(),
    );

    Provider.of<IdeaProvider>(context, listen: false).addIdea(idea);
    await Future.delayed(const Duration(milliseconds: 150));
    setState(() => _submitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Submitted — AI rating ${idea.rating}/100'),
        action: SnackBarAction(
          label: 'View Ideas',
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
    }
    if (goToIdeas) {
      Navigator.pushNamed(context, '/ideas');
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProv = Provider.of<ThemeProvider>(context);
    final prov = Provider.of<IdeaProvider>(context);
    final recent = prov.ideas.reversed.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Startup Pitch'),
        actions: [
          IconButton(
            icon: Icon(themeProv.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProv.toggleTheme(),
            tooltip: 'Toggle theme',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh ideas',
            onPressed: () => prov.refresh(),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              const DrawerHeader(
                child: Text('Settings', style: TextStyle(fontSize: 18)),
              ),
              ListTile(
                leading: const Icon(Icons.light_mode),
                title: const Text('Toggle Theme'),
                onTap: () {
                  themeProv.toggleTheme();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_forever),
                title: const Text('Reset App Data'),
                onTap: () async {
                  final confirm =
                      await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('Confirm'),
                          content: const Text('Clear all ideas and votes?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(c, false),
                              child: const Text('No'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(c, true),
                              child: const Text('Yes'),
                            ),
                          ],
                        ),
                      ) ??
                      false;
                  if (confirm) {
                    await Provider.of<IdeaProvider>(
                      context,
                      listen: false,
                    ).resetAll();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Data cleared')),
                    );
                  }
                },
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text('Made with ❤️'),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // CTA card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome!',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Share your startup idea — get an AI-style rating and community votes.',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/submit'),
                        icon: const Icon(Icons.add),
                        label: const Text('Submit Idea'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/ideas'),
                        icon: const Icon(Icons.list),
                        label: const Text('Browse Ideas'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/leaderboard'),
                        icon: const Icon(Icons.emoji_events),
                        label: const Text('Leaderboard'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Inline submission short form (optional quick submit)
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Startup Name',
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Enter a name' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _tagCtrl,
                      decoration: const InputDecoration(labelText: 'Tagline'),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Enter a tagline'
                          : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                      maxLines: 4,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Enter a description'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    if (_submitting) const CircularProgressIndicator(),
                    if (!_submitting)
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _submit(stay: true),
                              child: const Text('Save & Add Another'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () =>
                                  _submit(stay: false, goToIdeas: true),
                              child: const Text('Save & View Ideas'),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),
          const Text(
            'Recent submissions',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            const Text('No recent ideas yet — submit one above!')
          else
            ...recent.map(
              (i) => ListTile(
                title: Text(i.name),
                subtitle: Text(i.tagline),
                trailing: Text('${i.rating}/100'),
              ),
            ),
        ],
      ),
    );
  }
}
