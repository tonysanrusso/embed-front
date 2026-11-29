package com.embed.embed_staff

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import kotlin.concurrent.thread

/**
 * Además de alojar la app, atiende el canal `embed/files`, que es por donde un archivo
 * entra o sale de ella con los diálogos del sistema:
 *
 * - `saveAs` abre el «Guardar como» y copia en el sitio elegido un archivo que la app ya ha
 *   descargado. La copia va de fichero a fichero, así que vale para uno grande.
 * - `pickImage` abre el selector de archivos para elegir una imagen PNG o JPEG y devuelve
 *   su contenido.
 * - `pickFile` abre el selector para elegir un archivo de los tipos que se le digan y
 *   devuelve su nombre y su contenido, si no pesa más de lo que se le diga.
 *
 * Leer y copiar se hace en otro hilo.
 *
 * Y el canal `embed/links`, que abre un enlace con la app a la que le corresponda: un
 * `https://wa.me/…` abre WhatsApp con su conversación.
 *
 * Y el canal `embed/screen`, por el que avisa a la app de que la pantalla se ha apagado
 * (`off`), para que se bloquee si el centro lo quiere. Es el aviso del sistema y no que la
 * app pase a segundo plano: elegir una foto o abrir WhatsApp no lo dan.
 *
 * Es una `FlutterFragmentActivity` y no una `FlutterActivity` por la identificación en
 * Keycloak: así la librería `oidc` abre la «Auth Tab» del navegador, que avisa cuando se
 * cierra sin identificarse. Con una pestaña normal no llega ningún aviso y la app se queda
 * esperando.
 */
class MainActivity : FlutterFragmentActivity() {

    private var pendingSave: PendingSave? = null
    private var pendingPick: PendingPick? = null
    private var screenOff: BroadcastReceiver? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveAs" -> saveAs(call, result)
                "pickImage" -> pickImage(result)
                "pickFile" -> pickFile(call, result)
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LINKS).setMethodCallHandler { call, result ->
            val url = call.argument<String>("url")
            if (call.method != "open" || url == null) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            try {
                startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                result.success(true)
            } catch (e: ActivityNotFoundException) {
                // Nada en el dispositivo sabe abrirlo.
                result.success(false)
            }
        }
        val screen = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SCREEN)
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                screen.invokeMethod("off", null)
            }
        }
        val filter = IntentFilter(Intent.ACTION_SCREEN_OFF)
        // Es un aviso del sistema: ninguna otra app tiene por qué poder mandarlo.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(receiver, filter)
        }
        screenOff = receiver
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        screenOff?.let { unregisterReceiver(it) }
        screenOff = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun saveAs(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val name = call.argument<String>("name")
        val mimeType = call.argument<String>("mimeType")
        if (path == null || name == null || mimeType == null) {
            result.error("arguments", "saveAs necesita path, name y mimeType", null)
            return
        }
        if (busy()) {
            result.error("busy", "Ya hay un diálogo de archivos abierto", null)
            return
        }
        pendingSave = PendingSave(File(path), result)
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(mimeType)
            .putExtra(Intent.EXTRA_TITLE, name)
        startActivityForResult(intent, SAVE_REQUEST)
    }

    private fun pickImage(result: MethodChannel.Result) {
        if (busy()) {
            result.error("busy", "Ya hay un diálogo de archivos abierto", null)
            return
        }
        pendingPick = PendingPick(result, MAX_IMAGE_BYTES, named = false)
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("image/*")
            .putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("image/png", "image/jpeg"))
        startActivityForResult(intent, PICK_REQUEST)
    }

    private fun pickFile(call: MethodCall, result: MethodChannel.Result) {
        val mimeTypes = call.argument<List<String>>("mimeTypes")
        val maxBytes = call.argument<Int>("maxBytes")
        if (mimeTypes.isNullOrEmpty() || maxBytes == null) {
            result.error("arguments", "pickFile necesita mimeTypes y maxBytes", null)
            return
        }
        if (busy()) {
            result.error("busy", "Ya hay un diálogo de archivos abierto", null)
            return
        }
        pendingPick = PendingPick(result, maxBytes, named = true)
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
            .putExtra(Intent.EXTRA_MIME_TYPES, mimeTypes.toTypedArray())
        startActivityForResult(intent, PICK_REQUEST)
    }

    private fun busy() = pendingSave != null || pendingPick != null

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        val chosen = if (resultCode == Activity.RESULT_OK) data?.data else null
        when (requestCode) {
            SAVE_REQUEST -> {
                val save = pendingSave ?: return
                pendingSave = null
                // Sin sitio elegido, se ha cerrado sin guardar.
                if (chosen == null) save.result.success(false) else thread { copy(save, chosen) }
            }
            PICK_REQUEST -> {
                val pick = pendingPick ?: return
                pendingPick = null
                // Sin nada elegido, se ha cerrado sin elegir.
                if (chosen == null) pick.result.success(null) else thread { read(chosen, pick) }
            }
            else -> super.onActivityResult(requestCode, resultCode, data)
        }
    }

    private fun copy(save: PendingSave, target: Uri) {
        try {
            val output = contentResolver.openOutputStream(target)
                ?: throw IllegalStateException("No se puede escribir en $target")
            output.use { out -> save.source.inputStream().use { it.copyTo(out) } }
            runOnUiThread { save.result.success(true) }
        } catch (e: Exception) {
            runOnUiThread { save.result.error("copy", e.message, null) }
        }
    }

    private fun read(source: Uri, pick: PendingPick) {
        val result = pick.result
        try {
            val input = contentResolver.openInputStream(source)
                ?: throw IllegalStateException("No se puede leer $source")
            val bytes = ByteArrayOutputStream()
            val buffer = ByteArray(64 * 1024)
            input.use { stream ->
                while (true) {
                    val read = stream.read(buffer)
                    if (read < 0) break
                    bytes.write(buffer, 0, read)
                    // Se lee entero en memoria: uno desmesurado no se acepta.
                    if (bytes.size() > pick.maxBytes) throw IllegalStateException("El archivo pesa demasiado")
                }
            }
            val content = bytes.toByteArray()
            val answer: Any = if (pick.named) mapOf("name" to nameOf(source), "bytes" to content) else content
            runOnUiThread { result.success(answer) }
        } catch (e: Exception) {
            runOnUiThread { result.error("read", e.message, null) }
        }
    }

    /** Cómo se llama el archivo, según quien lo guarda. */
    private fun nameOf(source: Uri): String {
        val name = contentResolver.query(source, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { cursor -> if (cursor.moveToFirst()) cursor.getString(0) else null }
        return name ?: source.lastPathSegment ?: ""
    }

    private class PendingSave(val source: File, val result: MethodChannel.Result)

    /** Lo que se está eligiendo: hasta cuánto puede pesar y si se devuelve con su nombre. */
    private class PendingPick(val result: MethodChannel.Result, val maxBytes: Int, val named: Boolean)

    private companion object {
        const val CHANNEL = "embed/files"
        const val LINKS = "embed/links"
        const val SCREEN = "embed/screen"
        const val SAVE_REQUEST = 4711
        const val PICK_REQUEST = 4712
        const val MAX_IMAGE_BYTES = 20 * 1024 * 1024
    }
}
