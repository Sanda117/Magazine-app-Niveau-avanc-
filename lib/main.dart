import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'models/redacteur.dart';
import 'controllers/redacteur_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MonAppli());
}

class MonAppli extends StatelessWidget {
  const MonAppli({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion Rédacteurs',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.pink),
      home: const RedacteurInterface(),
    );
  }
}

/// Vue (V de MVC) : affiche l'interface et délègue toute la logique au
/// [RedacteurController].
class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final _controller = RedacteurController();
  final _formKey = GlobalKey<FormState>();

  final _nomController    = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController  = TextEditingController();

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _ajouterRedacteur() async {
    // Validation du formulaire avant tout enregistrement.
    if (!_formKey.currentState!.validate()) return;

    await _controller.ajouter(
      nom: _nomController.text,
      prenom: _prenomController.text,
      email: _emailController.text,
    );

    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
    _formKey.currentState!.reset();
  }

  Future<void> _modifierRedacteur(Redacteur r) async {
    final formKey = GlobalKey<FormState>();
    final nomCtrl    = TextEditingController(text: r.nom);
    final prenomCtrl = TextEditingController(text: r.prenom);
    final emailCtrl  = TextEditingController(text: r.email);

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Modifier rédacteur'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: nomCtrl,
              decoration: const InputDecoration(labelText: 'Nom'),
              validator: _controller.validerNom,
            ),
            TextFormField(
              controller: prenomCtrl,
              decoration: const InputDecoration(labelText: 'Prénom'),
              validator: _controller.validerPrenom,
            ),
            TextFormField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: _controller.validerEmail,
            ),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final navigator = Navigator.of(dialogContext);
              await _controller.modifier(Redacteur(
                id: r.id,
                nom: nomCtrl.text,
                prenom: prenomCtrl.text,
                email: emailCtrl.text,
              ));
              navigator.pop();
            },
            child: const Text('Sauvegarder'),
          ),
        ],
      ),
    );

    nomCtrl.dispose();
    prenomCtrl.dispose();
    emailCtrl.dispose();
  }

  Future<void> _supprimerRedacteur(String id) async {
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer'),
        content: const Text('Êtes-vous sûr ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(dialogContext);
              await _controller.supprimer(id);
              navigator.pop();
            },
            child: const Text('Oui'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des rédacteurs')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nomController,
                    decoration: const InputDecoration(labelText: 'Nom'),
                    validator: _controller.validerNom,
                  ),
                  TextFormField(
                    controller: _prenomController,
                    decoration: const InputDecoration(labelText: 'Prénom'),
                    validator: _controller.validerPrenom,
                  ),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: _controller.validerEmail,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _ajouterRedacteur,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un Rédacteur'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<List<Redacteur>>(
                stream: _controller.redacteursStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Erreur : ${snapshot.error}'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final redacteurs = snapshot.data ?? [];
                  if (redacteurs.isEmpty) {
                    return const Center(child: Text('Aucun rédacteur'));
                  }
                  return ListView.builder(
                    itemCount: redacteurs.length,
                    itemBuilder: (_, i) {
                      final r = redacteurs[i];
                      return Card(
                        child: ListTile(
                          title: Text('${r.nom} ${r.prenom}'),
                          subtitle: Text(r.email),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _modifierRedacteur(r),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _supprimerRedacteur(r.id!),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
