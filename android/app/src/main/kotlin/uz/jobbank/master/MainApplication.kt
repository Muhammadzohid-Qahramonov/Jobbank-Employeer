package uz.jobbank.master

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import com.yandex.mapkit.MapKitFactory

/** Yandex MapKit kalitini o'rnatadi va push-bildirishnomalar kanalini yaratadi. */
class MainApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        MapKitFactory.setLocale("uz_UZ")
        MapKitFactory.setApiKey("3be4d6df-3b08-4b4c-a3f3-3d4db67e29cc")
        createPushChannel()
    }

    /** Push-bildirishnomalar kanali (backend `channel_id = jobbank_default`). */
    private fun createPushChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            "jobbank_default",
            "Jobbank Usta",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply { description = "Buyurtmalar va xabarlar" }
        getSystemService(NotificationManager::class.java)?.createNotificationChannel(channel)
    }
}
