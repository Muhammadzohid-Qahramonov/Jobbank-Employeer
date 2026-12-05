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

    /**
     * Push-bildirishnomalar kanallari (Android 8+):
     * - `jobbank_default` — umumiy (manifestdagi standart kanal);
     * - `orders` — buyurtmalar;
     * - `quick_orders` — tezkor buyurtmalar (60 soniyada javob — baland, tebranish bilan).
     * Server push'da `channel_id` ni ko'rsatadi; noma'lum bo'lsa — standart kanal.
     */
    private fun createPushChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NotificationManager::class.java) ?: return
        manager.createNotificationChannel(
            NotificationChannel("jobbank_default", "Jobbank Usta", NotificationManager.IMPORTANCE_HIGH)
                .apply { description = "Buyurtmalar va xabarlar" },
        )
        manager.createNotificationChannel(
            NotificationChannel("orders", "Buyurtmalar", NotificationManager.IMPORTANCE_HIGH)
                .apply { description = "Yangi buyurtmalar va holat o'zgarishlari" },
        )
        manager.createNotificationChannel(
            NotificationChannel("quick_orders", "Tezkor buyurtmalar", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Tezkor arizalar — 60 soniya ichida javob bering"
                enableVibration(true)
                vibrationPattern = longArrayOf(0, 400, 200, 400)
            },
        )
    }
}
