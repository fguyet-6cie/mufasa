// Écran éteint, Android « endort » les applis pour économiser la batterie :
// le GPS, le réseau et l'enregistrement de l'exercice s'arrêtent. Ici, on
// demande au téléphone de laisser MUFASA tourner (Android seulement).
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _canal = MethodChannel('mufasa/batterie');

bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Vrai si MUFASA est déjà exemptée de l'économie de batterie.
Future<bool> estSansVeille() async {
  if (!_android) return true;
  try {
    return await _canal.invokeMethod<bool>('estLibre') ?? true;
  } catch (_) {
    return true;
  }
}

/// Explique puis demande au téléphone de ne pas endormir MUFASA.
/// [toujours] : redemander même si on l'a déjà fait (début d'enregistrement).
Future<void> demanderSansVeille(BuildContext context,
    {bool toujours = false}) async {
  if (!_android || await estSansVeille()) return;
  final p = await SharedPreferences.getInstance();
  if (!toujours && (p.getBool('veilleDemandee') ?? false)) return;
  await p.setBool('veilleDemandee', true);
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.battery_alert_outlined, size: 40),
      title: const Text('Écran éteint'),
      content: const Text(
        'Pour économiser la batterie, ton téléphone endort les applis quand '
        'l\'écran est éteint : MUFASA arrête alors de partager ta position '
        'et d\'enregistrer l\'exercice.\n\n'
        'Sur l\'écran suivant, réponds « Autoriser » pour que MUFASA '
        'continue de tourner écran éteint.\n\n'
        'Sur certains téléphones (Samsung, Xiaomi, Huawei…), vérifie aussi '
        'dans Paramètres > Batterie que MUFASA n\'est pas dans les '
        'applis « en veille ».',
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Plus tard')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuer')),
      ],
    ),
  );
  if (ok != true) return;
  try {
    await _canal.invokeMethod('demanderLibre');
  } catch (_) {}
}
