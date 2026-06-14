import 'package:flutter_test/flutter_test.dart';
import 'package:magazine_app/models/redacteur.dart';

void main() {
  test('Redacteur.toMap expose nom/prenom/email sans id', () {
    final r = Redacteur(nom: 'Dupont', prenom: 'Jean', email: 'jean@exemple.com');
    final map = r.toMap();

    expect(map['nom'], 'Dupont');
    expect(map['prenom'], 'Jean');
    expect(map['email'], 'jean@exemple.com');
    // L'id n'est pas stocké dans le document Firestore.
    expect(map.containsKey('id'), isFalse);
  });
}
