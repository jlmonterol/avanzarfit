package com.jlavanzarfit.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException
import java.io.InputStream
import java.util.concurrent.Executors

/**
 * Copia automática: la persona autoriza una carpeta, o un archivo de Google
 * Drive u otra nube, en el selector de Android. La app conserva ese permiso y
 * no necesita internet: lo sube la aplicación dueña del archivo.
 */
class BackupTargets(private val activity: Activity) : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL = "avanzarfit/backup"
        private const val PICK_FOLDER = 7301
        private const val PICK_FILE = 7302
        private const val MIME = "application/zip"
        private const val ACCESS =
            Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        private const val LOCAL_FILES = "com.android.externalstorage.documents"
        private const val GOOGLE_DRIVE = "com.google.android.apps.docs"
    }

    private val resolver get() = activity.applicationContext.contentResolver
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var pending: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pickFolder" -> pick(PICK_FOLDER, Intent(Intent.ACTION_OPEN_DOCUMENT_TREE), result)
            "pickFile" -> pick(
                PICK_FILE,
                Intent(Intent.ACTION_CREATE_DOCUMENT)
                    .addCategory(Intent.CATEGORY_OPENABLE)
                    .setType(MIME)
                    .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")),
                result,
            )
            "write" -> background(result) {
                val target = Uri.parse(call.argument<String>("target")!!)
                val source = File(call.argument<String>("path")!!)
                if (call.argument<Boolean>("cloud") == true) {
                    overwrite(target, source)
                    target.toString()
                } else {
                    create(target, call.argument<String>("name")!!, source).toString()
                }
            }
            "delete" -> background(result) {
                delete(Uri.parse(call.argument<String>("id")!!))
                null
            }
            "release" -> background(result) {
                resolver.releasePersistableUriPermission(
                    Uri.parse(call.argument<String>("id")!!), ACCESS)
                null
            }
            else -> result.notImplemented()
        }
    }

    private fun pick(code: Int, intent: Intent, result: MethodChannel.Result) {
        // Si quedó una petición sin responder, se da por cancelada.
        pending?.success(null)
        pending = result
        intent.addFlags(ACCESS or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
        try {
            activity.startActivityForResult(intent, code)
        } catch (e: ActivityNotFoundException) {
            pending = null
            result.error("missing", e.message, null)
        }
    }

    /** Devuelve si la respuesta era de este selector. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PICK_FOLDER && requestCode != PICK_FILE) return false
        val result = pending ?: return true
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return true
        }
        background(result) {
            // Sin esto, el permiso se pierde al cerrar la app.
            resolver.takePersistableUriPermission(uri, ACCESS)
            mapOf("id" to uri.toString(), "label" to label(uri, requestCode == PICK_FOLDER))
        }
        return true
    }

    private fun label(uri: Uri, folder: Boolean): String {
        if (uri.authority.orEmpty().startsWith(GOOGLE_DRIVE)) return "Google Drive"
        val document = if (folder) folderDocument(uri) else uri
        return try {
            resolver.query(document, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
                if (it.moveToFirst()) it.getString(0) else null
            }
        } catch (e: Exception) {
            null
        }.orEmpty()
    }

    private fun folderDocument(tree: Uri): Uri = DocumentsContract.buildDocumentUriUsingTree(
        tree, DocumentsContract.getTreeDocumentId(tree))

    /** Copia nueva en la carpeta. Si no queda idéntica, se borra. */
    private fun create(tree: Uri, name: String, source: File): Uri {
        val document = try {
            DocumentsContract.createDocument(resolver, folderDocument(tree), MIME, name)
        } catch (e: IllegalArgumentException) {
            // Así responde Android cuando la carpeta ya no existe.
            throw FileNotFoundException(e.message)
        } ?: throw IOException("No se pudo crear el archivo")
        try {
            resolver.openOutputStream(document, "w").use { out ->
                source.inputStream().use { it.copyTo(out ?: throw IOException("Sin acceso")) }
            }
            // Una nube puede tardar en mostrar lo que recibió; ahí no se compara.
            if (tree.authority == LOCAL_FILES && !same(document, source)) {
                throw IOException("La copia quedó incompleta")
            }
        } catch (e: Exception) {
            try {
                delete(document)
            } catch (ignored: Exception) {
                // Importa el primer error.
            }
            throw e
        }
        return document
    }

    /** Cambia el contenido del archivo de la nube. */
    private fun overwrite(uri: Uri, source: File) {
        // "wt" borra lo anterior; con "w" podrían quedar restos al final.
        resolver.openOutputStream(uri, "wt").use { out ->
            source.inputStream().use { it.copyTo(out ?: throw IOException("Sin acceso")) }
        }
    }

    private fun same(document: Uri, source: File): Boolean {
        val copy = resolver.openInputStream(document) ?: return false
        return copy.buffered().use { a -> source.inputStream().buffered().use { b -> equal(a, b) } }
    }

    private fun equal(a: InputStream, b: InputStream): Boolean {
        while (true) {
            val x = a.read()
            if (x != b.read()) return false
            if (x == -1) return true
        }
    }

    private fun delete(document: Uri) {
        try {
            DocumentsContract.deleteDocument(resolver, document)
        } catch (e: FileNotFoundException) {
            // Ya no estaba.
        } catch (e: IllegalArgumentException) {
            // Ya no estaba.
        }
    }

    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        worker.execute {
            try {
                val value = work()
                main.post { result.success(value) }
            } catch (e: Exception) {
                val code = when (e) {
                    is SecurityException -> "permission"
                    is FileNotFoundException -> "missing"
                    else -> "io"
                }
                main.post { result.error(code, e.message, null) }
            }
        }
    }
}
