import 'package:flutter_test/flutter_test.dart';
import 'package:mufasa/rejeu/enregistrement.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('un enregistrement en cours reprend après redémarrage de l\'appli',
      () async {
    SharedPreferences.setMockInitialValues({});
    final avant = Enregistrement();
    await avant.demarrer();
    expect(avant.actif, isTrue);

    // Android ferme l'appli puis elle est relancée : nouvel objet.
    final apres = Enregistrement();
    expect(apres.actif, isFalse);
    await apres.reprendre();
    expect(apres.actif, isTrue);
    expect(apres.nom, avant.nom);

    await apres.arreter();
    final encore = Enregistrement();
    await encore.reprendre();
    expect(encore.actif, isFalse);
  });
}
