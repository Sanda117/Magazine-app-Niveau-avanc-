import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/redacteur.dart';

/// Couche d'accès aux données : lit/écrit les rédacteurs dans Cloud Firestore.
///
/// Remplace l'ancienne implémentation SQLite. Expose les opérations CRUD sur
/// la collection `redacteurs` ainsi qu'un flux temps réel.
class DatabaseManager {
  DatabaseManager._init();
  static final DatabaseManager instance = DatabaseManager._init();

  final CollectionReference<Map<String, dynamic>> _redacteurs =
      FirebaseFirestore.instance.collection('redacteurs');

  /// Flux temps réel de tous les rédacteurs, triés par nom.
  Stream<List<Redacteur>> getRedacteursStream() {
    return _redacteurs.orderBy('nom').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Redacteur.fromFirestore(doc))
              .toList(),
        );
  }

  /// Ajoute un nouveau rédacteur (Firestore génère l'id du document).
  Future<void> insertRedacteur(Redacteur r) async {
    await _redacteurs.add(r.toMap());
  }

  /// Met à jour le rédacteur identifié par son id de document.
  Future<void> updateRedacteur(Redacteur r) async {
    await _redacteurs.doc(r.id).update(r.toMap());
  }

  /// Supprime le rédacteur correspondant à [id].
  Future<void> deleteRedacteur(String id) async {
    await _redacteurs.doc(id).delete();
  }
}
