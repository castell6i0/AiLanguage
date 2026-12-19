import java.net.URI
import java.security.DigestInputStream
import java.security.MessageDigest

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.ailanguage.ai_language"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.ailanguage.ai_language"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

// Speech models ship inside the APK but stay out of git: fetched once at build time, checked against pinned sha256.
val fetchModels by tasks.registering {
    val dir = layout.projectDirectory.dir("src/main/assets/models").asFile
    doLast {
        val hf = "https://huggingface.co/csukuangfj2"
        val supertonic = "$hf/sherpa-onnx-supertonic-tts-int8-2026-03-06/resolve/main"
        val moonshine = "$hf/sherpa-onnx-moonshine-tiny-en-quantized-2026-02-27/resolve/main"
        val models = listOf(
            Triple("silero-vad/silero_vad.onnx", "https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad.onnx", "9e2449e1087496d8d4caba907f23e0bd3f78d91fa552479bb9c23ac09cbb1fd6"),
            Triple("moonshine-tiny-en-2026-02-27/encoder_model.ort", "$moonshine/encoder_model.ort", "94e90a4654fc45cdfedb77c4c08e1739f48862998e58fada384b25118134f221"),
            Triple("moonshine-tiny-en-2026-02-27/decoder_model_merged.ort", "$moonshine/decoder_model_merged.ort", "cf524c4862d36e9e5ab032eddc73637efd822d70e868ac575cf1a46e1e4708a0"),
            Triple("moonshine-tiny-en-2026-02-27/tokens.txt", "$moonshine/tokens.txt", "2870d843e14c1e187bf1913a521562a63b53933814bd7f2145120468f494a049"),
            Triple("supertonic-int8-2026-03-06/duration_predictor.int8.onnx", "$supertonic/duration_predictor.int8.onnx", "6d556b3691165c364be91dc0bd894656b5949f5acd2750d8ec2f954010845011"),
            Triple("supertonic-int8-2026-03-06/text_encoder.int8.onnx", "$supertonic/text_encoder.int8.onnx", "dd5f535ed629f7df86071043e15f541ce1b2ab7f1bdbce4c7892b307bca79fa3"),
            Triple("supertonic-int8-2026-03-06/vector_estimator.int8.onnx", "$supertonic/vector_estimator.int8.onnx", "9cce89801068dc998719fbc91777f99f3f4d16ee36592281f8703f32e305daa2"),
            Triple("supertonic-int8-2026-03-06/vocoder.int8.onnx", "$supertonic/vocoder.int8.onnx", "db99c36fb871fbfb128b903662995f2e22213e875f2434f319f8d10ee0f10e90"),
            Triple("supertonic-int8-2026-03-06/tts.json", "$supertonic/tts.json", "ee531d9af9b80438a2ed703e22155ee6c83b12595ab22fd3bb6de94c7502fe96"),
            Triple("supertonic-int8-2026-03-06/unicode_indexer.bin", "$supertonic/unicode_indexer.bin", "06557ec23778a2c67130a99e28f5f550b9598fc1f04049cbb35d864549913154"),
            Triple("supertonic-int8-2026-03-06/voice.bin", "$supertonic/voice.bin", "12e0919ffc641ff20858026a4c655fbd9e5c414800bb1b756c9d4011e2536325"),
        )
        for ((path, url, sha) in models) {
            val file = File(dir, path)
            if (file.exists()) continue
            logger.lifecycle("Downloading speech model $path")
            file.parentFile.mkdirs()
            val part = File(file.path + ".part")
            val digest = MessageDigest.getInstance("SHA-256")
            URI(url).toURL().openConnection().apply { connectTimeout = 30_000; readTimeout = 60_000 }.getInputStream().use { input ->
                DigestInputStream(input, digest).use { d -> part.outputStream().use { d.copyTo(it) } }
            }
            val got = digest.digest().joinToString("") { "%02x".format(it) }
            if (got != sha) {
                part.delete()
                throw GradleException("Checksum mismatch for $path: $got")
            }
            check(part.renameTo(file)) { "Cannot write $file" }
        }
    }
}

tasks.named("preBuild") { dependsOn(fetchModels) }
