// The app's Android entry; also unpacks the speech models bundled in the APK and plays Uni's voice (float PCM from Dart) through AudioTrack.
package com.ailanguage.ai_language

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.os.Process
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    @Volatile private var track: AudioTrack? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ailanguage/pcm").setMethodCallHandler { call, result ->
            when (call.method) {
                "play" -> play(call.argument<FloatArray>("samples")!!, call.argument<Int>("rate")!!, result)
                "stop" -> {
                    stopTrack()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ailanguage/models").setMethodCallHandler { call, result ->
            val name = call.arguments as String
            thread {
                try {
                    val path = unpack(name)
                    runOnUiThread { result.success(path) }
                } catch (e: Exception) {
                    runOnUiThread { result.error("models", e.toString(), null) }
                }
            }
        }
    }

    private fun unpack(name: String): String {
        val files = assets.list("models/$name").orEmpty()
        require(files.isNotEmpty()) { "no bundled model $name" }
        val dir = File(filesDir, name).apply { mkdirs() }
        for (f in files) {
            val to = File(dir, f)
            if (to.exists()) continue
            val part = File(dir, "$f.part")
            assets.open("models/$name/$f").use { input -> part.outputStream().use { input.copyTo(it, 1 shl 20) } }
            check(part.renameTo(to)) { "cannot write $to" }
        }
        return dir.path
    }

    private fun play(samples: FloatArray, rate: Int, result: MethodChannel.Result) {
        stopTrack()
        val t = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build()
            )
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_FLOAT)
                    .setSampleRate(rate)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build()
            )
            .setBufferSizeInBytes(rate * 4 / 2)
            .setTransferMode(AudioTrack.MODE_STREAM)
            .build()
        track = t
        thread {
            Process.setThreadPriority(Process.THREAD_PRIORITY_AUDIO)
            val err = runCatching {
                t.play()
                // The track starts only once its buffer is full, so silence follows the sentence to fill it.
                val padded = samples + FloatArray(t.bufferSizeInFrames)
                var written = 0
                while (written < padded.size && track === t) {
                    val n = t.write(padded, written, padded.size - written, AudioTrack.WRITE_BLOCKING)
                    if (n <= 0) break
                    written += n
                }
                val end = minOf(written, samples.size)
                while (track === t && t.playbackHeadPosition < end) Thread.sleep(10)
            }.exceptionOrNull()
            finish(t)
            runOnUiThread { if (err == null) result.success(null) else result.error("pcm", err.toString(), null) }
        }
    }

    @Synchronized
    private fun stopTrack() {
        track?.run {
            pause()
            flush()
        }
        track = null
    }

    @Synchronized
    private fun finish(t: AudioTrack) {
        if (track === t) track = null
        t.release()
    }
}
