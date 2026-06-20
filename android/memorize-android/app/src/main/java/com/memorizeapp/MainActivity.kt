package com.memorizeapp

import android.os.Bundle
import android.view.View
import androidx.activity.enableEdgeToEdge
import androidx.core.graphics.Insets
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.updatePadding
import dev.hotwire.core.config.Hotwire
import dev.hotwire.core.turbo.config.PathConfiguration
import dev.hotwire.navigation.activities.HotwireActivity
import dev.hotwire.navigation.navigator.NavigatorConfiguration

class MainActivity : HotwireActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
        val mainNavHost = findViewById<View>(R.id.main_nav_host)
        ViewCompat.setOnApplyWindowInsetsListener(mainNavHost) { view, windowInsets ->
            val systemBarsAndCutout = WindowInsetsCompat.Type.systemBars() or WindowInsetsCompat.Type.displayCutout()
            val safeAreaInsets = windowInsets.getInsets(systemBarsAndCutout)
            val imeInsets = windowInsets.getInsets(WindowInsetsCompat.Type.ime())
            val bottomInset = maxOf(safeAreaInsets.bottom, imeInsets.bottom)
            view.updatePadding(
                left = safeAreaInsets.left,
                right = safeAreaInsets.right,
                top = safeAreaInsets.top,
                bottom = bottomInset
            )
            WindowInsetsCompat.Builder(windowInsets)
                .setInsets(
                    systemBarsAndCutout,
                    Insets.NONE
                )
                .setInsets(
                    WindowInsetsCompat.Type.ime(),
                    Insets.NONE
                )
                .build()
        }
        ViewCompat.requestApplyInsets(mainNavHost)

        Hotwire.loadPathConfiguration(
            context = this,
            location = PathConfiguration.Location(
                assetFilePath = "json/configuration.json",
                remoteFileUrl = "${BuildConfig.BASE_URL}/native/path_configuration/android_v1.json"
            )
        )
    }

    override fun navigatorConfigurations() = listOf(
        NavigatorConfiguration(
            name = "main",
            startLocation = BuildConfig.BASE_URL,
            navigatorHostId = R.id.main_nav_host
        )
    )
}
