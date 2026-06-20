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
import dev.hotwire.navigation.config.defaultFragmentDestination
import dev.hotwire.navigation.config.registerFragmentDestinations
import dev.hotwire.navigation.fragments.HotwireWebBottomSheetFragment
import dev.hotwire.navigation.fragments.HotwireWebFragment
import dev.hotwire.navigation.navigator.NavigatorConfiguration

class MainActivity : HotwireActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
        Hotwire.defaultFragmentDestination = NoToolbarWebFragment::class
        Hotwire.registerFragmentDestinations(
            NoToolbarWebFragment::class,
            HotwireWebFragment::class,
            HotwireWebBottomSheetFragment::class
        )
        setContentView(R.layout.activity_main)
        val mainNavHost = findViewById<View>(R.id.main_nav_host)
        val initialPaddingLeft = mainNavHost.paddingLeft
        val initialPaddingTop = mainNavHost.paddingTop
        val initialPaddingRight = mainNavHost.paddingRight
        val initialPaddingBottom = mainNavHost.paddingBottom
        ViewCompat.setOnApplyWindowInsetsListener(mainNavHost) { view, windowInsets ->
            val systemBarsAndCutout = WindowInsetsCompat.Type.systemBars() or WindowInsetsCompat.Type.displayCutout()
            val safeAreaInsets = windowInsets.getInsets(systemBarsAndCutout)
            val imeInsets = windowInsets.getInsets(WindowInsetsCompat.Type.ime())
            val bottomInset = maxOf(safeAreaInsets.bottom, imeInsets.bottom)
            view.updatePadding(
                left = initialPaddingLeft + safeAreaInsets.left,
                top = initialPaddingTop + safeAreaInsets.top,
                right = initialPaddingRight + safeAreaInsets.right,
                bottom = initialPaddingBottom + bottomInset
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
