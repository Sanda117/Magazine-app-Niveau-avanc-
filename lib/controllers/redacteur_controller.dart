import '../models/redacteur.dart';
import '../db/database_manager.dart';

/// Contrôleur (C de MVC).
///
/// Fait le lien entre la Vue et le Model : porte les règles de validation
/// et délègue les opérations CRUD à la couche de données Firestore.
/// La Vue ne contient ainsi aucune logique métier.
class RedacteurController {
  final DatabaseManager _db = DatabaseManager.instance;

  /// Flux temps réel exposé à la Vue (pour le StreamBuilder).
  Stream<List<Redacteur>> get redacteursStream => _db.getRedacteursStream();

  // --- Règles de validation des formulaires ---

  String? validerNom(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le nom est obligatoire';
    }
    return null;
  }

  String? validerPrenom(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le prénom est obligatoire';
    }
    return null;
  }

  String? validerEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "L'email est obligatoire";
    }
    final emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Email invalide';
    }
    return null;
  }

  // --- Opérations CRUD ---

  Future<void> ajouter({
    required String nom,
    required String prenom,
    required String email,
  }) {
    final redacteur = Redacteur(
      nom: nom.trim(),
      prenom: prenom.trim(),
      email: email.trim(),
    );
    return _db.insertRedacteur(redacteur);
  }

  Future<void> modifier(Redacteur redacteur) {
    return _db.updateRedacteur(redacteur);
  }

  Future<void> supprimer(String id) {
    return _db.deleteRedacteur(id);
  }
}
