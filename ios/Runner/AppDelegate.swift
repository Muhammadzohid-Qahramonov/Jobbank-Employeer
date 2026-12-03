import Flutter
import UIKit
import YandexMapsMobile
import firebase_messaging

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Yandex MapKit kaliti — xarita ishlatilishidan oldin o'rnatiladi.
    YMKMapKit.setLocale("uz_UZ")
    YMKMapKit.setApiKey("3be4d6df-3b08-4b4c-a3f3-3d4db67e29cc")
    // Push: UIScene ilovada plaginlar didFinishLaunching'dan KEYIN ulanadi,
    // Apple esa bildirishnoma delegatini shu metod tugashidan OLDIN talab
    // qiladi. Busiz yopiq ilovani push bosib ochganda (getInitialMessage)
    // va ochiq ilovada push kelganda hodisa yo'qolishi mumkin.
    FLTFirebaseMessagingPlugin.configureNotificationCenterDelegate()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
