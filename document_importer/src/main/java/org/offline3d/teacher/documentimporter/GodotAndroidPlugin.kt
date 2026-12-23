package org.offline3d.teacher.documentimporter

import android.app.Activity
import android.content.Intent
import android.database.Cursor
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.pdf.PdfRenderer
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.OpenableColumns
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.util.Log
import com.google.android.gms.tasks.Tasks
import com.google.ai.edge.litertlm.Conversation
import com.google.ai.edge.litertlm.ConversationConfig
import com.google.ai.edge.litertlm.Contents
import com.google.ai.edge.litertlm.Engine
import com.google.ai.edge.litertlm.EngineConfig
import com.google.ai.edge.litertlm.Message
import com.google.ai.edge.litertlm.MessageCallback
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.devanagari.DevanagariTextRecognizerOptions
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.SignalInfo
import org.godotengine.godot.plugin.UsedByGodot
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import java.util.Locale
import org.json.JSONArray
import org.json.JSONObject
import java.util.concurrent.Executors

class GodotAndroidPlugin(godot: Godot) : GodotPlugin(godot) {
    companion object {
        private const val REQUEST_DOCUMENT = 7341
        private const val REQUEST_OFFLINE_MODEL = 7342
        private const val MAX_MODEL_BYTES = 2L * 1024L * 1024L * 1024L
        private const val MAX_FILE_BYTES = 20L * 1024L * 1024L
        private const val MAX_IMAGE_EDGE = 2200
        private const val MAX_TEXT_CHARS = 200_000
        private const val TAG = "DocumentImporter"
        private val SIGNALS = mutableSetOf(
            SignalInfo("document_import_started"),
            SignalInfo("document_import_completed", String::class.java, String::class.java, String::class.java),
            SignalInfo("document_import_failed", String::class.java),
            SignalInfo("document_pages_ready", String::class.java, String::class.java),
            SignalInfo("offline_model_picker_started"),
            SignalInfo("offline_model_selected", String::class.java, String::class.java, java.lang.Long::class.java),
            SignalInfo("offline_model_picker_failed", String::class.java),
            SignalInfo("teacher_tts_ready", java.lang.Boolean::class.java),
            SignalInfo("teacher_tts_started"),
            SignalInfo("teacher_tts_range", java.lang.Integer::class.java, java.lang.Integer::class.java),
            SignalInfo("teacher_tts_completed"),
            SignalInfo("teacher_tts_error", String::class.java),
            SignalInfo("offline_ai_ready", java.lang.Boolean::class.java),
            SignalInfo("offline_ai_token", String::class.java),
            SignalInfo("offline_ai_completed"),
            SignalInfo("offline_ai_error", String::class.java)
        )
    }

    private val worker = Executors.newSingleThreadExecutor()
    private val localAiWorker = Executors.newSingleThreadExecutor()
    @Volatile private var localAiReady = false
    @Volatile private var localAiGenerating = false
    private var localAiEngine: Engine? = null
    private var localAiConversation: Conversation? = null
    @Volatile private var teacherTts: TextToSpeech? = null
    @Volatile private var teacherTtsReady = false
    @Volatile private var documentOutputDirectory = ""
    @Volatile private var lastPdfPagesJson = "[]"

    init {
        runOnHostThread { initializeTeacherTts() }
    }

    private fun initializeTeacherTts() {
        val host = activity
        if (host == null) {
            emitTtsError("Android Activity उपलब्ध नहीं है।")
            emitSignal("teacher_tts_ready", false)
            return
        }
        teacherTts = TextToSpeech(host.applicationContext) { status ->
            val engine = teacherTts
            if (status == TextToSpeech.SUCCESS && engine != null) {
                val languageResult = engine.setLanguage(Locale.forLanguageTag("hi-IN"))
                teacherTtsReady = languageResult >= TextToSpeech.LANG_AVAILABLE
                engine.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                    override fun onStart(utteranceId: String) {
                        runOnHostThread { emitSignal("teacher_tts_started") }
                    }

                    override fun onRangeStart(utteranceId: String, start: Int, end: Int, frame: Int) {
                        runOnHostThread { emitSignal("teacher_tts_range", start, end) }
                    }

                    override fun onDone(utteranceId: String) {
                        runOnHostThread { emitSignal("teacher_tts_completed") }
                    }

                    @Deprecated("Deprecated by Android")
                    override fun onError(utteranceId: String) {
                        runOnHostThread { emitTtsError("Hindi voice playback में त्रुटि आई।") }
                    }

                    override fun onError(utteranceId: String, errorCode: Int) {
                        runOnHostThread { emitTtsError("Hindi voice playback error: $errorCode") }
                    }
                })
                runOnHostThread { emitSignal("teacher_tts_ready", teacherTtsReady) }
                if (!teacherTtsReady) {
                    emitTtsError("इस डिवाइस में Hindi TTS voice उपलब्ध नहीं है। Android की Text-to-Speech settings में Hindi voice जाँचें।")
                }
            } else {
                teacherTtsReady = false
                runOnHostThread {
                    emitSignal("teacher_tts_ready", false)
                    emitTtsError("Android Text-to-Speech engine शुरू नहीं हो पाया।")
                }
            }
        }
    }

    @UsedByGodot
    fun isTeacherTtsReady(): Boolean = teacherTtsReady

    @UsedByGodot
    fun speakTeacherText(text: String) {
        val cleanText = text.trim()
        runOnHostThread {
            val engine = teacherTts
            if (!teacherTtsReady || engine == null) {
                emitTtsError("Hindi voice अभी तैयार नहीं है या डिवाइस पर उपलब्ध नहीं है।")
            } else if (cleanText.isEmpty()) {
                emitTtsError("बोलने के लिए टेक्स्ट खाली है।")
            } else {
                val result = engine.speak(cleanText, TextToSpeech.QUEUE_FLUSH, null, "teacher-${System.nanoTime()}")
                if (result == TextToSpeech.ERROR) emitTtsError("Hindi voice ने टेक्स्ट स्वीकार नहीं किया।")
            }
        }
    }

    @UsedByGodot
    fun stopTeacherSpeech() {
        runOnHostThread { teacherTts?.stop() }
    }

    @UsedByGodot
    fun setTeacherSpeechRate(rate: Float) {
        runOnHostThread { teacherTts?.setSpeechRate(rate.coerceIn(0.75f, 1.25f)) }
    }

    /** Load a user-provided .litertlm model from an absolute path outside the APK. */
    @UsedByGodot
    fun loadOfflineTeacherModel(modelPath: String) {
        localAiWorker.execute {
            try {
                val model = File(modelPath)
                if (!model.isFile || model.length() <= 0L) {
                    throw IllegalArgumentException("Local AI model file नहीं मिली या खाली है।")
                }
                releaseOfflineTeacherModel()
                val engine = Engine(EngineConfig(
                    modelPath = model.absolutePath,
                    cacheDir = requireActivity().cacheDir.absolutePath
                ))
                engine.initialize()
                val conversation = engine.createConversation(ConversationConfig(
                    systemInstruction = Contents.of(
                        "तुम धैर्यवान Offline Hindi Teacher हो। दिए गए Notes के आधार पर सरल देवनागरी हिंदी में पढ़ाओ। पहले मूल बात, फिर उदाहरण, फिर सार समझाओ। Notes में जानकारी न हो तो साफ बताओ; तथ्य मत गढ़ो।"
                    )
                ))
                localAiEngine = engine
                localAiConversation = conversation
                localAiReady = true
                runOnHostThread { emitSignal("offline_ai_ready", true) }
            } catch (error: Exception) {
                localAiReady = false
                runOnHostThread {
                    emitSignal("offline_ai_ready", false)
                    emitSignal("offline_ai_error", error.localizedMessage ?: "Local AI model लोड नहीं हुई।")
                }
            }
        }
    }

    /** Stream generated teaching text to Godot in chunks. */
    @UsedByGodot
    fun askOfflineTeacher(prompt: String) {
        val cleanPrompt = prompt.trim()
        localAiWorker.execute {
            if (!localAiReady || localAiConversation == null) {
                runOnHostThread { emitSignal("offline_ai_error", "पहले Offline AI model लोड करें।") }
                return@execute
            }
            if (localAiGenerating) {
                runOnHostThread { emitSignal("offline_ai_error", "Teacher अभी पिछला जवाब दे रहा है।") }
                return@execute
            }
            if (cleanPrompt.isEmpty()) {
                runOnHostThread { emitSignal("offline_ai_error", "प्रश्न खाली है।") }
                return@execute
            }
            localAiGenerating = true
            try {
                localAiConversation!!.sendMessageAsync(cleanPrompt, object : MessageCallback {
                    override fun onMessage(message: Message) {
                        val chunk = message.toString()
                        if (chunk.isNotEmpty()) {
                            runOnHostThread { emitSignal("offline_ai_token", chunk) }
                        }
                    }
                    override fun onDone() {
                        localAiGenerating = false
                        runOnHostThread { emitSignal("offline_ai_completed") }
                    }
                    override fun onError(throwable: Throwable) {
                        localAiGenerating = false
                        runOnHostThread {
                            emitSignal("offline_ai_error", throwable.localizedMessage ?: "Local AI generation में त्रुटि आई।")
                        }
                    }
                })
            } catch (error: Exception) {
                localAiGenerating = false
                runOnHostThread {
                    emitSignal("offline_ai_error", error.localizedMessage ?: "Local AI request शुरू नहीं हुई।")
                }
            }
        }
    }

    @UsedByGodot
    fun closeOfflineTeacherModel() {
        localAiWorker.execute { releaseOfflineTeacherModel() }
    }

    private fun releaseOfflineTeacherModel() {
        localAiReady = false
        localAiGenerating = false
        try { localAiConversation?.close() } catch (_: Exception) {}
        localAiConversation = null
        try { localAiEngine?.close() } catch (_: Exception) {}
        localAiEngine = null
    }

    private fun emitTtsError(message: String) {
        runOnHostThread { emitSignal("teacher_tts_error", message) }
    }

    private fun requireActivity(): Activity =
        activity ?: throw IllegalStateException("Android activity is no longer available.")

    override fun getPluginName(): String = BuildConfig.GODOT_PLUGIN_NAME

    override fun getPluginSignals(): MutableSet<SignalInfo> = SIGNALS

    @UsedByGodot
    fun openDocumentPicker(outputDirectory: String) {
        documentOutputDirectory = outputDirectory
        runOnHostThread {
            try {
                val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = "*/*"
                    putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/pdf", "image/*", "text/plain"))
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
                }
                requireActivity().startActivityForResult(intent, REQUEST_DOCUMENT)
            } catch (error: Exception) {
                emitFailure("फाइल चुनने का विकल्प नहीं खुला: ${error.localizedMessage ?: "unknown error"}")
            }
        }
    }

    /** Let the user select a LiteRT-LM model and copy it into app-private storage. */
    @UsedByGodot
    fun openOfflineModelPicker() {
        runOnHostThread {
            try {
                val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = "*/*"
                    putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/octet-stream", "application/x-binary"))
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
                requireActivity().startActivityForResult(intent, REQUEST_OFFLINE_MODEL)
            } catch (error: Exception) {
                emitSignal("offline_model_picker_failed", error.localizedMessage ?: "Model picker नहीं खुला।")
            }
        }
    }

    override fun onMainActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onMainActivityResult(requestCode, resultCode, data)
        if (requestCode == REQUEST_OFFLINE_MODEL) {
            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                runOnHostThread { emitSignal("offline_model_picker_failed", "कोई मॉडल फाइल नहीं चुनी गई।") }
                return
            }
            val uri = data.data!!
            runOnHostThread { emitSignal("offline_model_picker_started") }
            localAiWorker.execute {
                try {
                    val name = queryDisplayName(uri) ?: "offline-model.litertlm"
                    if (!name.endsWith(".litertlm", ignoreCase = true)) {
                        throw IllegalArgumentException("सिर्फ .litertlm मॉडल फाइल चुनें।")
                    }
                    val modelDirectory = File(requireActivity().filesDir, "offline_teacher")
                    if (!modelDirectory.exists() && !modelDirectory.mkdirs()) {
                        throw IllegalStateException("मॉडल के लिए निजी स्टोरेज नहीं बन पाया।")
                    }
                    val target = File(modelDirectory, "teacher-model.litertlm")
                    val temporary = File(modelDirectory, "teacher-model.litertlm.partial")
                    try {
                        val input = requireActivity().contentResolver.openInputStream(uri)
                            ?: throw IllegalArgumentException("मॉडल फाइल पढ़ी नहीं जा सकी।")
                        input.use { source ->
                            FileOutputStream(temporary).use { output ->
                                val buffer = ByteArray(1024 * 1024)
                                var total = 0L
                                while (true) {
                                    val count = source.read(buffer)
                                    if (count < 0) break
                                    total += count
                                    if (total > MAX_MODEL_BYTES) throw IllegalArgumentException("मॉडल फाइल 2 GB से बड़ी है।")
                                    output.write(buffer, 0, count)
                                }
                                output.fd.sync()
                            }
                        }
                        if (temporary.length() <= 0L) throw IllegalArgumentException("चुनी हुई मॉडल फाइल खाली है।")
                        if (target.exists() && !target.delete()) throw IllegalStateException("पुरानी मॉडल फाइल बदली नहीं जा सकी।")
                        if (!temporary.renameTo(target)) throw IllegalStateException("मॉडल फाइल सुरक्षित रूप से सेव नहीं हुई।")
                        runOnHostThread { emitSignal("offline_model_selected", target.absolutePath, name, target.length()) }
                    } finally {
                        temporary.delete()
                    }
                } catch (error: Exception) {
                    runOnHostThread {
                        emitSignal("offline_model_picker_failed", error.localizedMessage ?: "मॉडल फाइल सेव नहीं हुई।")
                    }
                }
            }
            return
        }
        if (requestCode != REQUEST_DOCUMENT) return
        if (resultCode != Activity.RESULT_OK || data?.data == null) {
            emitFailure("फाइल नहीं चुनी गई।")
            return
        }

        val uri = data.data!!
        try {
            val flags = data.flags and (Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
            if (flags != 0) requireActivity().contentResolver.takePersistableUriPermission(uri, flags)
        } catch (_: Exception) {
            // Some document providers grant a temporary read permission only.
        }

        emitStarted()
        worker.execute {
            try {
                val displayName = queryDisplayName(uri) ?: "Imported document"
                val mime = requireActivity().contentResolver.getType(uri) ?: ""
                val result = when {
                    mime.equals("application/pdf", ignoreCase = true) || displayName.endsWith(".pdf", true) ->
                        extractPdf(uri)
                    mime.startsWith("image/") || displayName.matches(Regex("(?i).*\\.(png|jpe?g|webp|bmp)$")) ->
                        extractImage(uri)
                    mime.equals("text/plain", ignoreCase = true) || displayName.endsWith(".txt", true) ->
                        extractPlainText(uri)
                    else -> throw IllegalArgumentException("सिर्फ PDF, फोटो या TXT फाइल चुनें।")
                }
                val cleanText = result.first.trim()
                val isPdf = result.second == "pdf_ocr"
                if (cleanText.isEmpty() && !isPdf) throw IllegalArgumentException("फाइल में पढ़ने योग्य टेक्स्ट नहीं मिला।")
                val textForReview = when {
                    cleanText.isEmpty() -> "PDF पेज इमेज इम्पोर्ट हो गई हैं। OCR से पढ़ने योग्य टेक्स्ट नहीं मिला।"
                    cleanText.length > MAX_TEXT_CHARS && isPdf -> cleanText.take(MAX_TEXT_CHARS) + " [OCR टेक्स्ट 200,000 अक्षरों पर सीमित है; सभी PDF पेज इमेज पेज लाइब्रेरी में सुरक्षित हैं।]"
                    cleanText.length > MAX_TEXT_CHARS -> throw IllegalArgumentException("निकाला गया टेक्स्ट सीमा से बड़ा है।")
                    else -> cleanText
                }
                emitCompleted(displayName, textForReview, result.second)
                if (isPdf) runOnHostThread { emitSignal("document_pages_ready", displayName, lastPdfPagesJson) }
            } catch (error: Exception) {
                Log.e(TAG, "Document import failed", error)
                emitFailure(error.localizedMessage ?: "फाइल पढ़ने में समस्या आई।")
            }
        }
    }

    private fun extractPlainText(uri: Uri): Pair<String, String> {
        val bytes = readBounded(uri)
        return Pair(String(bytes, Charsets.UTF_8), "text_import")
    }

    private fun extractImage(uri: Uri): Pair<String, String> {
        val temp = copyToCache(uri, "teacher_image_", ".img")
        try {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(temp.absolutePath, bounds)
            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
                throw IllegalArgumentException("यह फोटो पढ़ने योग्य नहीं है।")
            }
            var sample = 1
            while (bounds.outWidth / sample > MAX_IMAGE_EDGE || bounds.outHeight / sample > MAX_IMAGE_EDGE) sample *= 2
            val bitmap = BitmapFactory.decodeFile(temp.absolutePath, BitmapFactory.Options().apply {
                inSampleSize = sample
                inPreferredConfig = Bitmap.Config.ARGB_8888
            }) ?: throw IllegalArgumentException("फोटो खुल नहीं सकी।")
            return try {
                Pair(recognize(bitmap), "image_ocr")
            } finally {
                bitmap.recycle()
            }
        } finally {
            temp.delete()
        }
    }

    private fun extractPdf(uri: Uri): Pair<String, String> {
        val temp = copyToCache(uri, "teacher_pdf_", ".pdf", Long.MAX_VALUE)
        val output = StringBuilder()
        val pages = JSONArray()
        if (documentOutputDirectory.isBlank()) { temp.delete(); throw IllegalStateException("PDF page storage path उपलब्ध नहीं है।") }
        val pageDirectory = File(documentOutputDirectory)
        if (!pageDirectory.exists() && !pageDirectory.mkdirs()) { temp.delete(); throw IllegalStateException("PDF pages के लिए app storage folder नहीं बन पाया।") }
        val importId = System.currentTimeMillis().toString()
        try {
            ParcelFileDescriptor.open(temp, ParcelFileDescriptor.MODE_READ_ONLY).use { descriptor ->
                PdfRenderer(descriptor).use { renderer ->
                    if (renderer.pageCount <= 0) throw IllegalArgumentException("PDF में कोई पेज नहीं मिला।")
                    // No fixed page-count limit: process one page at a time.
                    for (index in 0 until renderer.pageCount) {
                        renderer.openPage(index).use { page ->
                            val scale = minOf(1.0, MAX_IMAGE_EDGE.toDouble() / maxOf(page.width, page.height).toDouble())
                            val width = maxOf(1, (page.width * scale).toInt())
                            val height = maxOf(1, (page.height * scale).toInt())
                            val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
                            val pageFile = File(pageDirectory, "pdf_" + importId + "_page_" + (index + 1) + ".png")
                            try {
                                page.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                                val pageText = recognize(bitmap)
                                if (pageText.isNotBlank()) {
                                    if (output.isNotEmpty()) output.append("\n\n")
                                    output.append("पृष्ठ " + (index + 1) + "\n").append(pageText)
                                }
                                FileOutputStream(pageFile).use { stream ->
                                    if (!bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)) throw IllegalStateException("PDF पृष्ठ " + (index + 1) + " की image सेव नहीं हुई।")
                                    stream.fd.sync()
                                }
                                pages.put(JSONObject().put("path", "user://imported_pages/" + pageFile.name).put("page_number", index + 1).put("width", width).put("height", height))
                            } finally { bitmap.recycle() }
                        }
                    }
                }
            }
        } finally { temp.delete() }
        lastPdfPagesJson = pages.toString()
        return Pair(output.toString(), "pdf_ocr")
    }
    private fun recognize(bitmap: Bitmap): String {
        val image = InputImage.fromBitmap(bitmap, 0)
        val latin = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        val devanagari = TextRecognition.getClient(DevanagariTextRecognizerOptions.Builder().build())
        try {
            val latinText = Tasks.await(latin.process(image)).text
            val devanagariText = Tasks.await(devanagari.process(image)).text
            val devanagariCount = devanagariText.count { it in '\u0900'..'\u097F' }
            val latinCount = latinText.count { it.isLetterOrDigit() }
            return if (devanagariCount > 0) devanagariText else if (latinCount > 0) latinText else ""
        } finally {
            latin.close()
            devanagari.close()
        }
    }

    private fun readBounded(uri: Uri, maxBytes: Long = MAX_FILE_BYTES): ByteArray {
        val stream = requireActivity().contentResolver.openInputStream(uri)
            ?: throw IllegalArgumentException("फाइल पढ़ी नहीं जा सकी।")
        stream.use { input ->
            val out = java.io.ByteArrayOutputStream()
            val buffer = ByteArray(8192)
            var total = 0L
            while (true) {
                val count = input.read(buffer)
                if (count < 0) break
                total += count
                if (total > maxBytes) throw IllegalArgumentException("फाइल निर्धारित आकार से बड़ी है।")
                out.write(buffer, 0, count)
            }
            return out.toByteArray()
        }
    }

    private fun copyToCache(uri: Uri, prefix: String, suffix: String, maxBytes: Long = MAX_FILE_BYTES): File {
        val temp = File.createTempFile(prefix, suffix, requireActivity().cacheDir)
        try {
            val stream = requireActivity().contentResolver.openInputStream(uri)
                ?: throw IllegalArgumentException("फाइल पढ़ी नहीं जा सकी।")
            stream.use { input -> FileOutputStream(temp).use { output -> copyBounded(input, output, maxBytes) } }
            return temp
        } catch (error: Exception) {
            temp.delete()
            throw error
        }
    }

    private fun copyBounded(input: InputStream, output: FileOutputStream, maxBytes: Long = MAX_FILE_BYTES) {
        val buffer = ByteArray(8192)
        var total = 0L
        while (true) {
            val count = input.read(buffer)
            if (count < 0) break
            total += count
            if (total > MAX_FILE_BYTES) throw IllegalArgumentException("फाइल 20 MB से बड़ी है।")
            output.write(buffer, 0, count)
        }
    }

    private fun queryDisplayName(uri: Uri): String? {
        var cursor: Cursor? = null
        return try {
            cursor = requireActivity().contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            if (cursor != null && cursor.moveToFirst()) cursor.getString(0) else null
        } finally {
            cursor?.close()
        }
    }

    private fun emitStarted() = runOnHostThread { emitSignal("document_import_started") }
    private fun emitCompleted(title: String, text: String, source: String) =
        runOnHostThread { emitSignal("document_import_completed", title, text, source) }
    private fun emitFailure(message: String) = runOnHostThread { emitSignal("document_import_failed", message) }

    override fun onMainDestroy() {
        worker.shutdown()
        localAiWorker.execute { releaseOfflineTeacherModel() }
        localAiWorker.shutdown()
        teacherTts?.stop()
        teacherTts?.shutdown()
        teacherTts = null
        teacherTtsReady = false
        super.onMainDestroy()
    }
}
