package com.example.jobbank_employeer

import android.app.Application
import com.yandex.mapkit.MapKitFactory

/** Yandex MapKit kalitini ilova ishga tushganda o'rnatadi (jobbank bilan bir xil kalit). */
class MainApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        MapKitFactory.setLocale("uz_UZ")
        MapKitFactory.setApiKey("3be4d6df-3b08-4b4c-a3f3-3d4db67e29cc")
    }
}
