plugins {
    id("com.android.application")
    // Yeni şablonlarda önerilen isim:
    id("org.jetbrains.kotlin.android")
    // Flutter plugin Android ve Kotlin'den sonra gelmeli:
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.habit_tracker"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    // Java 17 + desugaring
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.habit_tracker"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // İmzalama örnek olsun diye debug ile; kendi key'ini kullanabilirsin
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // 🔧 Kritik satır: sürümü 2.1.4+ yapıyoruz
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

    // (varsa diğer bağımlılıkların burada kalacak)
}
