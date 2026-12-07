package fr.cie6.mufasa

import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Écran éteint, Android met en veille les applis pour économiser la batterie
 * (« optimisation de la batterie ») : le GPS, le réseau et l'enregistrement
 * s'arrêtent. Ce canal permet à MUFASA de demander à en être exemptée.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mufasa/batterie")
            .setMethodCallHandler { appel, reponse ->
                when (appel.method) {
                    "estLibre" -> reponse.success(estLibre())
                    "demanderLibre" -> reponse.success(demanderLibre())
                    "ouvrirReglages" -> reponse.success(ouvrirReglages())
                    else -> reponse.notImplemented()
                }
            }
    }

    private fun estLibre(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    @SuppressLint("BatteryLife")
    private fun demanderLibre(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        return try {
            startActivity(
                Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
                    .setData(Uri.parse("package:$packageName"))
            )
            true
        } catch (e: Exception) {
            ouvrirReglages()
        }
    }

    private fun ouvrirReglages(): Boolean {
        return try {
            startActivity(
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                    .setData(Uri.parse("package:$packageName"))
            )
            true
        } catch (e: Exception) {
            false
        }
    }
}
