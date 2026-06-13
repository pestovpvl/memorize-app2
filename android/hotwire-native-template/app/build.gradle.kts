plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.memorizeapp"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.memorizeapp"
        minSdk = 28
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

dependencies {
    implementation("dev.hotwire:core:1.2.2")
    implementation("dev.hotwire:navigation-fragments:1.2.2")
}
