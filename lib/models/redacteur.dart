import 'package:cloud_firestore/cloud_firestore.dart';

/// Modèle (M de MVC) représentant un rédacteur.
class Redacteur {
  /// Identifiant du document Firestore (null avant l'enregistrement).
  final String? id;
  final String nom;
  final String prenom;
  final String email;

  Redacteur({this.id, required this.nom, required this.prenom, required this.email});

  /// Données envoyées à Firestore. L'id n'est pas stocké dans le document :
  /// c'est l'identifiant du document lui-même.
  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'prenom': prenom,
      'email': email,
    };
  }

  /// Construit un Redacteur à partir d'un document Firestore.
  factory Redacteur.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Redacteur(
      id: doc.id,
      nom: data['nom'] ?? '',
      prenom: data['prenom'] ?? '',
      email: data['email'] ?? '',
    );
  }
}
