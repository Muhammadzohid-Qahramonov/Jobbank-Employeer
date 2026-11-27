import '../../../../src.dart';

/// Backend tayyor bo'lgunicha buyurtmalar uchun statik ma'lumotlar
/// (dizayndagi E2.1, E3.1–E3.8 ekranlari bilan bir xil).
abstract class OrdersStaticData {
  static DateTime _day(int offset, [int hour = 0, int minute = 0]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset, hour, minute);
  }

  /// Ustaning joylashuvi — GPS ruxsati bo'lmasa marshrut shu nuqtadan
  /// chiziladi (Chilonzor, Novza).
  static const GeoPoint masterLocation = GeoPoint(41.2906, 69.2196);

  static List<OrderEntity> orders() {
    final now = DateTime.now();
    return [
      // ==================== YANGI SO'ROVLAR ====================
      OrderEntity(
        number: 'JB-2495',
        status: OrderStatus.newRequest,
        isQuick: true,
        kind: ServiceKind.plumbing,
        serviceTitle: 'Kran almashtirish',
        price: 150000,
        clientName: 'Nodira Qosimova',
        clientPhone: '+998 93 *** ** 47',
        address: 'Chilonzor 9-kv, 12-uy',
        fullAddress: 'Chilonzor 9-kv, 12-uy, 45-xonadon',
        location: const GeoPoint(41.2849, 69.2042),
        distanceKm: 2.4,
        etaMinutes: 8,
        comment: 'Oshxonadagi kran oqyapti, yangisini olib kelish kerak',
        createdAt: now.subtract(const Duration(seconds: 13)),
        secondsLeft: 47,
      ),
      OrderEntity(
        number: 'JB-2496',
        status: OrderStatus.newRequest,
        kind: ServiceKind.electrical,
        serviceTitle: "Lyustra o'rnatish",
        price: 200000,
        clientName: 'Kamola Yusupova',
        clientPhone: '+998 97 *** ** 05',
        address: 'Yakkasaroy, Shota Rustaveli 41',
        fullAddress: 'Yakkasaroy tumani, Shota Rustaveli 41, 8-xonadon',
        location: const GeoPoint(41.2863, 69.2559),
        distanceKm: 3.1,
        etaMinutes: 12,
        comment: "Zalga 5 lampali lyustra, shift balandligi 3 metr",
        createdAt: now.subtract(const Duration(minutes: 2)),
        scheduledAt: _day(0, 16),
      ),

      // ==================== FAOL ====================
      OrderEntity(
        number: 'JB-2481',
        status: OrderStatus.assigned,
        kind: ServiceKind.electrical,
        serviceTitle: "Rozetka o'rnatish",
        quantity: 3,
        price: 90000,
        clientName: 'Dilnoza Rahimova',
        clientPhone: '+998 90 *** ** 21',
        address: 'Yunusobod 4-kv, 17-uy',
        fullAddress: 'Yunusobod 4-kv, 17-uy, 2-podyezd, 5-qavat, 34-xonadon',
        location: const GeoPoint(41.3603, 69.2866),
        distanceKm: 4.2,
        comment: 'Yotoqxona va oshxonaga yangi rozetka kerak. Simlar devor ichida.',
        clientPhotos: 2,
        createdAt: _day(0, 14, 52),
      ),
      OrderEntity(
        number: 'JB-2477',
        status: OrderStatus.started,
        kind: ServiceKind.plumbing,
        serviceTitle: "Unitaz o'rnatish",
        price: 100000,
        clientName: 'Bobur Aliyev',
        clientPhone: '+998 90 *** ** 21',
        address: 'Chilonzor 19-kv, 3-uy',
        fullAddress: 'Chilonzor 19-kv, 3-uy, 12-xonadon',
        location: const GeoPoint(41.2718, 69.1925),
        createdAt: _day(0, 12, 40),
        // Dizayndagi taymer: 01:05:42.
        startedAt: now.subtract(const Duration(hours: 1, minutes: 5, seconds: 42)),
      ),
      OrderEntity(
        number: 'JB-2490',
        status: OrderStatus.assigned,
        kind: ServiceKind.plumbing,
        serviceTitle: 'Kanalizatsiyani tozalash',
        price: 100000,
        clientName: 'Madina Sobirova',
        clientPhone: '+998 99 *** ** 64',
        address: 'Shayxontohur, Labzak 12',
        fullAddress: "Shayxontohur tumani, Labzak ko'chasi 12, 7-xonadon",
        location: const GeoPoint(41.3266, 69.2552),
        comment: "Vannaxonadagi trap tiqilib qolgan",
        createdAt: _day(0, 12, 30),
      ),

      // ==================== BAJARILGAN ====================
      OrderEntity(
        number: 'JB-2466',
        status: OrderStatus.completed,
        kind: ServiceKind.plumbing,
        serviceTitle: 'Smesitel almashtirish',
        price: 120000,
        clientName: 'Sardor Nazarov',
        address: "Mirobod, Afrosiyob ko'chasi 7",
        createdAt: _day(0, 10, 15),
        startedAt: _day(0, 10, 50),
        finishedAt: _day(0, 11, 40),
        rating: 5,
        review: 'Juda tez va sifatli!',
      ),
      OrderEntity(
        number: 'JB-2459',
        status: OrderStatus.completed,
        kind: ServiceKind.electrical,
        serviceTitle: "Lyustra o'rnatish",
        price: 200000,
        clientName: 'Gulnora Karimova',
        address: 'Olmazor, Qorasaroy 22',
        createdAt: _day(-1, 16, 30),
        startedAt: _day(-1, 17, 10),
        finishedAt: _day(-1, 18, 20),
        rating: 5,
      ),
      OrderEntity(
        number: 'JB-2451',
        status: OrderStatus.completed,
        kind: ServiceKind.plumbing,
        serviceTitle: "Suv isitgich o'rnatish",
        price: 325000,
        clientName: 'Jasur Toshmatov',
        address: 'Yakkasaroy, Bobur 14',
        createdAt: _day(-3, 8, 40),
        startedAt: _day(-3, 9, 0),
        finishedAt: _day(-3, 10, 15),
        rating: 4,
        review: 'Yaxshi, lekin biroz kechikdi',
      ),
      OrderEntity(
        number: 'JB-2420',
        status: OrderStatus.completed,
        kind: ServiceKind.plumbing,
        serviceTitle: 'Kanalizatsiyani tozalash',
        price: 100000,
        clientName: 'Otabek Rasulov',
        address: 'Chilonzor 6-kv, 31-uy',
        createdAt: _day(-12, 11),
        startedAt: _day(-12, 11, 40),
        finishedAt: _day(-12, 13, 5),
        rating: 5,
      ),
      OrderEntity(
        number: 'JB-2398',
        status: OrderStatus.completed,
        kind: ServiceKind.electrical,
        serviceTitle: "Rozetka o'rnatish",
        quantity: 2,
        price: 60000,
        clientName: 'Zarina Aliyeva',
        address: 'Shayxontohur, Beshyog\'och 5',
        createdAt: _day(-40, 15),
        startedAt: _day(-40, 15, 30),
        finishedAt: _day(-40, 16, 10),
        rating: 5,
      ),
    ];
  }

  /// Mijoz bilan yozishma (dizayn E3.8). Boshqa buyurtmalar uchun —
  /// faqat "biriktirildi" tizim xabari.
  static List<ChatMessageEntity> chat(String number) {
    if (number != 'JB-2481') {
      return [
        ChatMessageEntity(id: 's0', time: _day(0, 9), event: ChatSystemEvent.assigned),
      ];
    }
    return [
      ChatMessageEntity(id: 's1', time: _day(0, 14, 55), event: ChatSystemEvent.assigned),
      ChatMessageEntity(
        id: 'm1',
        text: 'Assalomu alaykum! Ustaman, 20 daqiqada yetib boraman.',
        time: _day(0, 14, 56),
        mine: true,
      ),
      ChatMessageEntity(
        id: 'm2',
        text: 'Va alaykum assalom, yaxshi. Domofon kodi 34#, 5-qavat.',
        time: _day(0, 14, 58),
      ),
      ChatMessageEntity(
        id: 'm3',
        text: "Rozetkalarni o'zingiz olib kelasizmi?",
        time: _day(0, 14, 58),
      ),
      ChatMessageEntity(
        id: 'm4',
        text: "Ha, Legrand rozetkalari bor, 3 tasi uchun 45 000 so'm qo'shiladi.",
        time: _day(0, 15, 1),
        mine: true,
      ),
      ChatMessageEntity(id: 's2', time: _day(0, 15, 20), event: ChatSystemEvent.started),
    ];
  }
}
