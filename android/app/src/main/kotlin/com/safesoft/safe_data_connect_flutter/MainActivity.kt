package com.safesoft.safe_data_connect_flutter

import android.os.Bundle
import android.system.Os
import io.flutter.embedding.android.FlutterActivity
import java.io.File

class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        setupFirebirdEnvironment()
        super.onCreate(savedInstanceState)
    }

    /**
     * Prepare l'environnement natif du client Firebird AVANT tout appel a
     * libfbclient.so :
     *  - copie des fichiers de configuration / messages / donnees ICU depuis
     *    les assets vers un repertoire inscriptible ;
     *  - positionnement des variables d'environnement lues par le client.
     *
     * Les plugins (.so : libSrp.so, libChaCha.so, libLegacy_Auth.so, ...) sont
     * extraits par Android dans le repertoire natif de l'application : on
     * l'indique au client via FB_DIR_PLUGINS / FB_DIR_INTL.
     */
    private fun setupFirebirdEnvironment() {
        try {
            val root = File(filesDir, "firebird")
            if (!root.exists()) root.mkdirs()
            copyAssetDir("firebird", root)

            val tmp = cacheDir.absolutePath
            val nativeLibs = applicationInfo.nativeLibraryDir

            setEnv("FIREBIRD", root.absolutePath)
            setEnv("FIREBIRD_TMP", tmp)
            setEnv("FIREBIRD_LOCK", tmp)
            setEnv("FIREBIRD_MSG", File(root, "firebird.msg").absolutePath)
            setEnv("ICU_DATA", root.absolutePath)
            setEnv("FB_DIR_PLUGINS", nativeLibs)
            setEnv("FB_DIR_INTL", nativeLibs)
            setEnv("FB_DIR_MSG", root.absolutePath)
            setEnv("FB_DIR_CONF", root.absolutePath)
            setEnv("FB_DIR_SECDB", root.absolutePath)
            setEnv("FB_DIR_UDF", root.absolutePath)
        } catch (error: Exception) {
            // Le client reste utilisable avec ses valeurs par defaut ;
            // on n'empeche pas le demarrage de l'application.
            android.util.Log.w("FirebirdSetup", "Configuration Firebird echouee", error)
        }
    }

    /** Copie recursivement le contenu de l'asset [assetDir] vers [target]. */
    private fun copyAssetDir(assetDir: String, target: File) {
        val children = assets.list(assetDir) ?: return
        if (children.isEmpty()) {
            if (target.exists() && target.length() > 0L) return
            target.parentFile?.mkdirs()
            assets.open(assetDir).use { input ->
                target.outputStream().use { output -> input.copyTo(output) }
            }
            return
        }
        if (!target.exists()) target.mkdirs()
        for (name in children) {
            val childAsset = "$assetDir/$name"
            val childTarget = File(target, name)
            val grandchildren = assets.list(childAsset)
            if (!grandchildren.isNullOrEmpty()) {
                copyAssetDir(childAsset, childTarget)
            } else {
                if (childTarget.exists() && childTarget.length() > 0L) continue
                assets.open(childAsset).use { input ->
                    childTarget.outputStream().use { output -> input.copyTo(output) }
                }
            }
        }
    }

    private fun setEnv(name: String, value: String) {
        try {
            Os.setenv(name, value, true)
        } catch (error: Exception) {
            android.util.Log.w("FirebirdSetup", "setenv $name echoue", error)
        }
    }
}
