import '../../src.dart';

/// Ilova matnlari uch tilda. `context.s.home` ko'rinishida ishlatiladi.
class AppStrings {
  final String lang;

  const AppStrings(this.lang);

  String _t(String uz, String ru, String en) => AppLocale.pick(lang, uz, ru, en);

  // ==================== NAVIGATSIYA ====================
  String get home => _t('Bosh sahifa', 'Главная', 'Home');
  String get orders => _t('Buyurtmalar', 'Заказы', 'Orders');
  String get earnings => _t('Daromad', 'Доход', 'Earnings');
  String get profile => _t('Profil', 'Профиль', 'Profile');

  // ==================== UMUMIY ====================
  String get search => _t('Qidiruv', 'Поиск', 'Search');
  String get all => _t('Barchasi', 'Все', 'All');
  String get retry => _t('Qayta urinish', 'Повторить', 'Try again');
  String get errorGeneric => _t('Xatolik yuz berdi', 'Произошла ошибка', 'Something went wrong');
  String get notFound => _t('Topilmadi', 'Не найдено', 'Not found');
  String get pageNotFound => _t('Sahifa topilmadi', 'Страница не найдена', 'Page not found');
  String get pageNotFoundText => _t(
      "Siz qidirgan sahifa mavjud emas yoki o'chirilgan.",
      'Страница, которую вы ищете, не существует или удалена.',
      "The page you're looking for doesn't exist or was removed.");
  String get noInternetTitle => _t("Internet aloqasi yo'q", 'Нет подключения к интернету', 'No internet connection');
  String get noInternetText => _t(
      "Ulanishni tekshirib, qayta urinib ko'ring.",
      'Проверьте подключение и попробуйте снова.',
      'Check your connection and try again.');
  String get requiredField => _t('Majburiy maydon', 'Обязательное поле', 'Required field');
  String get invalidPhone => _t("Telefon raqam noto'g'ri. Masalan: 90 123 45 67",
      'Неверный номер. Например: 90 123 45 67', 'Invalid number. E.g. 90 123 45 67');
  String get cancel => _t('Bekor qilish', 'Отмена', 'Cancel');
  String get save => _t('Saqlash', 'Сохранить', 'Save');
  String get saved => _t('Saqlandi', 'Сохранено', 'Saved');
  String get edit => _t('Tahrirlash', 'Изменить', 'Edit');
  String get delete => _t("O'chirish", 'Удалить', 'Delete');
  String get add => _t("Qo'shish", 'Добавить', 'Add');
  String get choose => _t('Tanlash', 'Выбрать', 'Select');
  String get change => _t("O'zgartirish", 'Изменить', 'Change');
  String get send => _t('Yuborish', 'Отправить', 'Send');
  String get confirm => _t('Tasdiqlash', 'Подтвердить', 'Confirm');
  String get details => _t('Batafsil', 'Подробнее', 'Details');
  String get done => _t('Bajarildi', 'Выполнено', 'Done');
  String get backToHome => _t('Bosh sahifaga qaytish', 'Вернуться на главную', 'Back to home');
  String get comingSoon => _t('Tez orada', 'Скоро', 'Coming soon');
  String get sum => _t("so'm", 'сум', 'UZS');
  String get yourPhone => _t('Telefon raqamingiz', 'Ваш номер телефона', 'Your phone number');
  String get phoneNumber => _t('Telefon raqam', 'Номер телефона', 'Phone number');
  String get verified => _t('Tasdiqlangan', 'Подтверждено', 'Verified');
  String get onReview => _t('Tekshiruvda', 'На проверке', 'In review');
  String get commentOptional => _t('Izoh (ixtiyoriy)', 'Комментарий (необязательно)', 'Comment (optional)');
  String get callUnavailable => _t(
      "Qo'ng'iroq backend ulangandan keyin ishlaydi (hozir statik rejim)",
      'Звонок заработает после подключения backend (сейчас статический режим)',
      'Calling will work once the backend is connected (static mode now)');

  // ---- Toast ----
  String get toastSuccess => _t('Muvaffaqiyatli', 'Успешно', 'Success');
  String get toastError => _t('Xatolik', 'Ошибка', 'Error');
  String get toastWarning => _t('Diqqat', 'Внимание', 'Attention');
  String get toastInfo => _t("Ma'lumot", 'Информация', 'Info');

  // ---- Rasm tanlash ----
  String get takePhoto => _t('Kamera bilan olish', 'Снять камерой', 'Take with camera');
  String get takePhotoHint => _t('Hozir suratga olish', 'Сфотографировать сейчас', 'Take a photo now');
  String get pickFromGallery => _t('Galereyadan tanlash', 'Выбрать из галереи', 'Choose from gallery');
  String get pickFromGalleryHint => _t('JPG yoki PNG, 10 MB gacha', 'JPG или PNG, до 10 МБ', 'JPG or PNG, up to 10 MB');
  String get deletePhoto => _t("Rasmni o'chirish", 'Удалить фото', 'Delete photo');
  String get attachPhoto => _t('Rasm biriktirish', 'Прикрепить фото', 'Attach a photo');
  String get profilePhoto => _t('Profil rasmi', 'Фото профиля', 'Profile photo');
  String get documentPhoto => _t('Hujjat rasmi', 'Фото документа', 'Document photo');

  // ==================== SANA VA VAQT ====================
  static const _monthsUz = [
    'yanvar', 'fevral', 'mart', 'aprel', 'may', 'iyun',
    'iyul', 'avgust', 'sentabr', 'oktabr', 'noyabr', 'dekabr',
  ];
  static const _monthsRuGen = [
    'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
    'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря',
  ];
  static const _monthsRu = [
    'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
    'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь',
  ];
  static const _monthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const _monthsShortUz = [
    'Yan', 'Fev', 'Mar', 'Apr', 'May', 'Iyn', 'Iyl', 'Avg', 'Sen', 'Okt', 'Noy', 'Dek',
  ];
  static const _monthsShortRu = [
    'Янв', 'Фев', 'Мар', 'Апр', 'Май', 'Июн', 'Июл', 'Авг', 'Сен', 'Окт', 'Ноя', 'Дек',
  ];
  static const _weekdaysUz = [
    'Dushanba', 'Seshanba', 'Chorshanba', 'Payshanba', 'Juma', 'Shanba', 'Yakshanba',
  ];
  static const _weekdaysRu = [
    'Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота', 'Воскресенье',
  ];
  static const _weekdaysEn = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];
  static const _weekdaysShortUz = ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'];
  static const _weekdaysShortRu = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
  static const _weekdaysShortEn = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  String _two(int v) => v.toString().padLeft(2, '0');

  /// 1 — Dushanba ... 7 — Yakshanba.
  String weekdayName(int weekday) {
    final i = (weekday - 1).clamp(0, 6).toInt();
    return _t(_weekdaysUz[i], _weekdaysRu[i], _weekdaysEn[i]);
  }

  /// "Du", "Пн", "Mo".
  String weekdayShort(int weekday) {
    final i = (weekday - 1).clamp(0, 6).toInt();
    return _t(_weekdaysShortUz[i], _weekdaysShortRu[i], _weekdaysShortEn[i]);
  }

  /// "Noyabr", "Ноябрь", "November".
  String monthName(int month) {
    final i = (month - 1).clamp(0, 11).toInt();
    final uz = _monthsUz[i];
    return _t('${uz[0].toUpperCase()}${uz.substring(1)}', _monthsRu[i], _monthsEn[i]);
  }

  /// "Noy", "Ноя", "Nov".
  String monthShort(int month) {
    final i = (month - 1).clamp(0, 11).toInt();
    return _t(_monthsShortUz[i], _monthsShortRu[i], _monthsEn[i].substring(0, 3));
  }

  /// "8-noyabr", "8 ноября", "Nov 8".
  String dayMonth(DateTime d) => _t(
        '${d.day}-${_monthsUz[d.month - 1]}',
        '${d.day} ${_monthsRuGen[d.month - 1]}',
        '${_monthsEn[d.month - 1].substring(0, 3)} ${d.day}',
      );

  /// "4 — 10 noyabr".
  String dateRange(DateTime from, DateTime to) {
    if (from.month == to.month) {
      return _t(
        '${from.day} — ${to.day} ${_monthsUz[to.month - 1]}',
        '${from.day} — ${to.day} ${_monthsRuGen[to.month - 1]}',
        '${_monthsEn[to.month - 1].substring(0, 3)} ${from.day} — ${to.day}',
      );
    }
    return '${dayMonth(from)} — ${dayMonth(to)}';
  }

  /// "14:52".
  String hm(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  /// "Bugun", "Kecha", "Ertaga" yoki "8-noyabr".
  String relativeDay(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = day.difference(today).inDays;
    if (diff == 0) return _t('Bugun', 'Сегодня', 'Today');
    if (diff == -1) return _t('Kecha', 'Вчера', 'Yesterday');
    if (diff == 1) return _t('Ertaga', 'Завтра', 'Tomorrow');
    return dayMonth(d);
  }

  /// "Bugun, 14:52".
  String dayTime(DateTime d) => '${relativeDay(d)}, ${hm(d)}';

  /// "Hozirgina", "2 daqiqa oldin", "1 soat oldin", "Kecha, 20:00", "7-noyabr".
  String timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return _t('Hozirgina', 'Только что', 'Just now');
    final now = DateTime.now();
    final sameDay = d.year == now.year && d.month == now.month && d.day == now.day;
    if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      return _t('$m daqiqa oldin', '$m мин назад', '$m min ago');
    }
    if (sameDay) {
      final h = diff.inHours;
      return _t('$h soat oldin', '$h ч назад', '$h h ago');
    }
    if (diff.inDays < 2) return dayTime(d);
    if (diff.inDays < 7) return daysAgo(diff.inDays);
    return dayMonth(d);
  }

  /// Bildirishnomalar guruhi: "Bugun", "Kecha", "Oldinroq".
  String groupDay(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = DateTime(d.year, d.month, d.day).difference(today).inDays;
    if (diff == 0) return _t('Bugun', 'Сегодня', 'Today');
    if (diff == -1) return _t('Kecha', 'Вчера', 'Yesterday');
    return _t('Oldinroq', 'Ранее', 'Earlier');
  }

  /// "1 soat 12 daqiqa".
  String durationText(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h == 0) return _t('$m daqiqa', '$m мин', '$m min');
    if (m == 0) return _t('$h soat', '$h ч', '$h h');
    return _t('$h soat $m daqiqa', '$h ч $m мин', '$h h $m min');
  }

  /// "1 soat 05 daq".
  String durationShort(Duration d) {
    final h = d.inHours;
    final m = _two(d.inMinutes % 60);
    if (h == 0) return _t('${d.inMinutes} daq', '${d.inMinutes} мин', '${d.inMinutes} min');
    return _t('$h soat $m daq', '$h ч $m мин', '$h h $m min');
  }

  /// "01:05:42".
  String hhmmss(Duration d) =>
      '${_two(d.inHours)}:${_two(d.inMinutes % 60)}:${_two(d.inSeconds % 60)}';

  /// "00:47".
  String mmss(int seconds) => '${_two(seconds ~/ 60)}:${_two(seconds % 60)}';

  /// "8 daq".
  String minutesShort(int minutes) => _t('$minutes daq', '$minutes мин', '$minutes min');

  /// "2.4 km".
  String km(double value) => _t('${value.toStringAsFixed(1)} km',
      '${value.toStringAsFixed(1)} км', '${value.toStringAsFixed(1)} km');

  // ==================== SONLAR ====================
  /// "150 000 so'm".
  String money(int value) => '${formatNumber(value)} $sum';

  /// "3 ta".
  String pieces(int count) => _t('$count ta', '$count шт.', '$count');

  String years(int count) => _t('$count yil', '$count г.', '$count yrs');

  String ordersCount(int count) => _t('$count ta buyurtma', '$count заказов', '$count orders');

  String ratingsCount(int count) => _t('$count ta baho', '$count оценок', '$count ratings');

  /// "410k", "1.9M".
  String thousandShort(int value) => value >= 1000000
      ? '${(value / 1000000).toStringAsFixed(1)}M'
      : '${value ~/ 1000}k';

  // ==================== KIRISH (E1.1, E1.2) ====================
  String get login => _t('Kirish', 'Вход', 'Sign in');
  String get forMasters =>
      _t('Ustalar va mutaxassislar uchun', 'Для мастеров и специалистов', 'For craftsmen and specialists');
  String get loginHint => _t(
      'Telefon raqamingizni kiriting — sizga 6 xonali SMS kod yuboramiz.',
      'Введите номер телефона — мы отправим 6-значный SMS-код.',
      "Enter your phone number — we'll send you a 6-digit SMS code.");
  String get getCode => _t('Kod olish', 'Получить код', 'Get code');
  String get notRegisteredYet =>
      _t("Hali ro'yxatdan o'tmaganmisiz?", 'Ещё не зарегистрированы?', 'Not registered yet?');
  String get register => _t("Ro'yxatdan o'tish", 'Регистрация', 'Sign up');
  String get termsNote => _t(
      'Davom etish orqali siz foydalanish shartlari va maxfiylik siyosatiga rozilik bildirasiz.',
      'Продолжая, вы соглашаетесь с условиями использования и политикой конфиденциальности.',
      'By continuing, you agree to the terms of use and privacy policy.');
  String get confirmation => _t('Tasdiqlash', 'Подтверждение', 'Verification');
  String get enterSmsCode => _t('SMS kodni kiriting', 'Введите SMS-код', 'Enter the SMS code');
  String get codeSentSuffix =>
      _t('raqamiga 6 xonali kod yuborildi', '— на этот номер отправлен 6-значный код', '— a 6-digit code was sent');
  String get resendCodeIn => _t('Kodni qayta yuborish:', 'Отправить код повторно:', 'Resend code in:');
  String get resendCode => _t('Kodni qayta yuborish', 'Отправить код повторно', 'Resend code');
  String get changeNumber => _t("Raqamni o'zgartirish", 'Изменить номер', 'Change number');

  // ==================== RO'YXATDAN O'TISH (E1.3–E1.8) ====================
  String stepOf(int step, int total) =>
      _t('$step-qadam / $total', 'Шаг $step / $total', 'Step $step / $total');
  String get personalInfo => _t("Shaxsiy ma'lumotlar", 'Личные данные', 'Personal info');
  String get workDistricts => _t('Ishlaydigan tumanlar', 'Районы работы', 'Work districts');
  String get workDaysAndHours => _t('Ish kunlari va soatlari', 'Рабочие дни и часы', 'Work days and hours');
  String get identityCheck => _t('Shaxsni tasdiqlash', 'Подтверждение личности', 'Identity check');
  String get fullNameLabel => _t('F.I.Sh', 'Ф.И.О.', 'Full name');
  String get fullNameHint => _t('Ism va familiya', 'Имя и фамилия', 'First and last name');
  String get specialty => _t('Mutaxassislik', 'Специализация', 'Specialty');
  String get specialtyHint =>
      _t('Bir nechtasini tanlashingiz mumkin', 'Можно выбрать несколько', 'You can choose several');
  String get experience => _t('Tajriba', 'Опыт', 'Experience');
  String experienceLabel(ExperienceLevel level) => switch (level) {
        ExperienceLevel.lessThanYear => _t('1 yilgacha', 'до 1 года', '< 1 year'),
        ExperienceLevel.oneToThree => _t('1–3 yil', '1–3 года', '1–3 years'),
        ExperienceLevel.threeToFive => _t('3–5 yil', '3–5 лет', '3–5 years'),
        ExperienceLevel.custom => _t('Boshqa', 'Другое', 'Other'),
      };
  String get termsPrefix => _t('Men', 'Я ознакомился(-ась) с', 'I have read the');
  String get termsLink => _t('foydalanish shartlari', 'условиями использования', 'terms of use');
  String get termsSuffix => _t('bilan tanishdim va roziman', 'и согласен(-на)', 'and agree');
  String get continueText => _t('Davom etish', 'Продолжить', 'Continue');
  String get chooseSpecialty =>
      _t('Kamida bitta mutaxassislikni tanlang', 'Выберите хотя бы одну специализацию', 'Choose at least one specialty');
  String get acceptTermsFirst =>
      _t('Foydalanish shartlariga rozilik bildiring', 'Примите условия использования', 'Please accept the terms of use');
  String get registerAreaHint => _t(
      "Qaysi hududda buyurtma olishni xohlaysiz? Faqat tanlangan tumanlardagi buyurtmalar sizga keladi.",
      'В каком районе вы хотите получать заказы? Вам будут приходить заказы только из выбранных районов.',
      "Where do you want to get orders? You'll only receive orders from the selected districts.");
  String get regionCity => _t('Viloyat / shahar', 'Область / город', 'Region / city');
  String get chooseRegion => _t('Viloyatni tanlang', 'Выберите область', 'Choose a region');
  String get districts => _t('Tumanlar', 'Районы', 'Districts');
  String selectedCount(int count) => _t('$count ta tanlandi', 'Выбрано: $count', '$count selected');
  String districtsCount(int count) => _t('$count ta tuman', '$count районов', '$count districts');
  String get chooseDistrict =>
      _t('Kamida bitta tumanni tanlang', 'Выберите хотя бы один район', 'Choose at least one district');
  String get registerScheduleHint => _t(
      "Haftaning qaysi kunlari va soat nechadan nechagacha ishlaysiz? Bu jadval har hafta takrorlanadi — keyin Profildan o'zgartirishingiz mumkin.",
      'В какие дни недели и с какого по какое время вы работаете? Расписание повторяется каждую неделю — его можно изменить в профиле.',
      'Which days and hours do you work? This schedule repeats weekly — you can change it later in your profile.');
  String get everyDay => _t('Har kuni', 'Каждый день', 'Every day');
  String get dayOff => _t('Dam olish kuni', 'Выходной', 'Day off');
  String get startTime => _t('Boshlanish vaqti', 'Время начала', 'Start time');
  String get endTime => _t('Tugash vaqti', 'Время окончания', 'End time');
  String get outsideScheduleHint => _t(
      'Jadvaldan tashqari vaqtda sizga yangi buyurtmalar kelmaydi.',
      'Вне расписания новые заказы не поступают.',
      "You won't get new orders outside your schedule.");
  String get chooseWorkDay =>
      _t('Kamida bitta ish kunini yoqing', 'Включите хотя бы один рабочий день', 'Enable at least one work day');
  String get documentsHint => _t(
      "Profilingiz tasdiqlangach, mijozlarga «Tekshirilgan usta» belgisi bilan ko'rinasiz.",
      'После проверки профиля клиенты будут видеть вас с отметкой «Проверенный мастер».',
      'Once verified, clients will see you with the «Verified master» badge.');
  String get passportFront => _t('Pasport / ID karta (old tomoni)', 'Паспорт / ID-карта (лицевая сторона)', 'Passport / ID card (front)');
  String get passportBack => _t('Pasport / ID karta (orqa tomoni)', 'Паспорт / ID-карта (обратная сторона)', 'Passport / ID card (back)');
  String get selfieWithPassport => _t('Pasport bilan selfi', 'Селфи с паспортом', 'Selfie with passport');
  String get takeOrPickPhoto =>
      _t('Rasmga olish yoki galereyadan tanlash', 'Сфотографируйте или выберите из галереи', 'Take a photo or choose from gallery');
  String get selfieHint =>
      _t("Yuzingiz va hujjat aniq ko'rinsin", 'Лицо и документ должны быть хорошо видны', 'Your face and the document must be clearly visible');
  String get uploaded => _t('Yuklandi', 'Загружено', 'Uploaded');
  String get documentsSecureHint => _t(
      'Hujjatlaringiz shifrlangan holda saqlanadi va faqat tekshiruv uchun ishlatiladi.',
      'Документы хранятся в зашифрованном виде и используются только для проверки.',
      'Your documents are stored encrypted and used only for verification.');
  String get uploadAllDocuments =>
      _t('Barcha hujjatlarni yuklang', 'Загрузите все документы', 'Upload all documents');
  String get sendForReview => _t('Tekshiruvga yuborish', 'Отправить на проверку', 'Send for review');
  String get applicationInReview => _t('Arizangiz tekshirilmoqda', 'Ваша заявка на проверке', 'Your application is in review');
  String get applicationInReviewHint => _t(
      'Odatda 24 soat ichida tasdiqlanadi. Natija haqida SMS va bildirishnoma orqali xabar beramiz.',
      'Обычно проверка занимает до 24 часов. О результате сообщим по SMS и уведомлением.',
      "It's usually approved within 24 hours. We'll notify you by SMS and push notification.");
  String get applicationSent => _t('Ariza yuborildi', 'Заявка отправлена', 'Application sent');
  String get documentsInReview => _t('Hujjatlar tekshirilmoqda', 'Документы проверяются', 'Documents in review');
  String get moderatorReviewing => _t("Moderator ko'rib chiqmoqda", 'Модератор рассматривает', 'A moderator is reviewing');
  String get profileActivates => _t('Profil faollashadi', 'Профиль активируется', 'Profile activates');
  String get startAcceptingOrders =>
      _t('Buyurtmalar qabul qila boshlaysiz', 'Вы начнёте принимать заказы', "You'll start receiving orders");
  String get supportService => _t("Qo'llab-quvvatlash xizmati", 'Служба поддержки', 'Support service');

  // ==================== BOSH SAHIFA (E2.1–E2.4) ====================
  String hello(String name) => _t('Salom, $name 👋', 'Привет, $name 👋', 'Hi, $name 👋');
  String get online => _t('Onlayn', 'Онлайн', 'Online');
  String get offline => _t('Oflayn', 'Офлайн', 'Offline');
  String get acceptingOrders =>
      _t('Siz buyurtma qabul qilyapsiz', 'Вы принимаете заказы', "You're accepting orders");
  String todaySchedule(String range) =>
      _t('Bugungi jadval: $range', 'Сегодня: $range', "Today's schedule: $range");
  String get todayScheduleTitle => _t('Bugungi jadval', 'Расписание на сегодня', "Today's schedule");
  String get youAreOffline => _t('Siz hozir oflaynsiz', 'Вы сейчас офлайн', "You're offline now");
  String get offlineHint => _t(
      "Yangi buyurtmalar kelmaydi. Ishga tayyor bo'lsangiz onlayn rejimni yoqing.",
      'Новые заказы не поступают. Будете готовы — включите онлайн-режим.',
      "No new orders will come. Turn on online mode when you're ready to work.");
  String get goOnline => _t("Onlayn bo'lish", 'Выйти в онлайн', 'Go online');
  String get todayEarnings => _t('Bugungi daromad', 'Доход за сегодня', "Today's earnings");
  String get todayJobs => _t('Bugungi ishlar', 'Работ сегодня', "Today's jobs");
  String get rating => _t('Reyting', 'Рейтинг', 'Rating');
  String get newRequests => _t("Yangi so'rovlar", 'Новые запросы', 'New requests');
  String get activeOrder => _t('Faol buyurtma', 'Активный заказ', 'Active order');
  String get noActiveOrders => _t("Faol buyurtmalar yo'q", 'Нет активных заказов', 'No active orders');
  String get noActiveOrdersHint => _t(
      "Onlayn bo'lganingizda yangi so'rovlar shu yerda chiqadi",
      'Когда вы будете онлайн, новые запросы появятся здесь',
      "New requests will appear here when you're online");
  String get waitingRequestsHint => _t(
      "Yangi so'rov kelishi bilan shu yerda ko'rinadi",
      'Новый запрос появится здесь, как только поступит',
      'A new request will show up here as soon as it arrives');
  String get quickOrderUpper => _t('TEZKOR BUYURTMA', 'СРОЧНЫЙ ЗАКАЗ', 'URGENT ORDER');
  String get answerInOneMinute =>
      _t('1 daqiqa ichida javob bering', 'Ответьте в течение 1 минуты', 'Reply within 1 minute');
  String get quickOrderTitle => _t('Tezkor buyurtma!', 'Срочный заказ!', 'Urgent order!');
  String get quickOrderText => _t(
      "Mijoz ustani zudlik bilan kutmoqda. 1 daqiqa ichida javob bermasangiz, buyurtma boshqa ustaga o'tadi.",
      'Клиент срочно ждёт мастера. Если не ответите в течение 1 минуты, заказ перейдёт другому мастеру.',
      "The client needs a master urgently. If you don't reply within 1 minute, the order goes to another master.");
  String get accept => _t('Qabul qilish', 'Принять', 'Accept');
  String get reject => _t('Rad etish', 'Отклонить', 'Decline');
  String get orderAcceptedTitle => _t('Buyurtma qabul qilindi!', 'Заказ принят!', 'Order accepted!');
  String get orderAcceptedText => _t(
      "Mijozga xabar yuborildi. Manzilga yetib borgach, «Ishni boshlash» tugmasini bosing.",
      'Клиент получил уведомление. Когда приедете на адрес, нажмите «Начать работу».',
      'The client has been notified. When you arrive, tap “Start work”.');
  String get rejectReasonTitle => _t('Rad etish sababi', 'Причина отказа', 'Reason for declining');
  String get rejectReasonHint => _t(
      "Sababni tanlang — bu bizga buyurtmalarni to'g'ri taqsimlashga yordam beradi",
      'Выберите причину — это помогает нам правильно распределять заказы',
      'Choose a reason — it helps us distribute orders correctly');
  String get reasonTooFar => _t('Manzil juda uzoq', 'Адрес слишком далеко', 'The address is too far');
  String get reasonBusy => _t('Hozir boshqa buyurtmadaman', 'Сейчас на другом заказе', "I'm on another order");
  String get reasonNotMyJob => _t('Bu ishni bajarmayman', 'Не выполняю такую работу', "I don't do this job");
  String get reasonNoTools => _t("Kerakli asbob yo'q", 'Нет нужных инструментов', "I don't have the tools");
  String get reasonOther => _t('Boshqa sabab', 'Другая причина', 'Other reason');

  // ==================== BUYURTMALAR (E3.1–E3.8) ====================
  String newTab(int count) => _t('Yangi ($count)', 'Новые ($count)', 'New ($count)');
  String activeTab(int count) => _t('Faol ($count)', 'Активные ($count)', 'Active ($count)');
  String get completedTab => _t('Tugallangan', 'Завершённые', 'Completed');
  String get searchOrdersHint =>
      _t('Xizmat, mijoz yoki raqam...', 'Услуга, клиент или номер...', 'Service, client or number...');
  String get ordersEmpty => _t("Buyurtmalar yo'q", 'Заказов нет', 'No orders');
  String get ordersEmptyHint => _t(
      "Bu bo'limda hozircha buyurtma yo'q",
      'В этом разделе пока нет заказов',
      'There are no orders in this section yet');
  String get today => _t('Bugun', 'Сегодня', 'Today');
  String get thisWeek => _t('Bu hafta', 'На этой неделе', 'This week');
  String get thisMonth => _t('Bu oy', 'В этом месяце', 'This month');
  String get allTime => _t('Hammasi', 'Все', 'All');
  String periodOrders(String period, int count) =>
      _t('$period $count ta buyurtma', '$period: $count заказов', '$period: $count orders');
  String get statusNewRequest => _t("Yangi so'rov", 'Новый запрос', 'New request');
  String get statusAssigned => _t('Qabul qilindi', 'Принят', 'Accepted');
  String get statusStarted => _t('Ish boshlandi', 'Работа начата', 'In progress');
  String get statusCompleted => _t('Tugallandi', 'Завершён', 'Completed');
  String get statusCancelled => _t('Bekor qilindi', 'Отменён', 'Cancelled');
  String orderTime(String time) => _t('Buyurtma vaqti: $time', 'Время заказа: $time', 'Ordered: $time');
  String get orderTimeLabel => _t('Buyurtma vaqti', 'Время заказа', 'Order time');
  String workStartedAt(String time, String duration) => _t(
      'Ish boshlangan: $time · $duration', 'Начато: $time · $duration', 'Started: $time · $duration');
  String workStartedAtShort(String time) =>
      _t('Ish boshlangan: $time', 'Начато в $time', 'Started at $time');
  String get orderStatus => _t('Buyurtma holati', 'Статус заказа', 'Order status');
  String get client => _t('Mijoz', 'Клиент', 'Client');
  String get address => _t('Manzil', 'Адрес', 'Address');
  String get service => _t('Xizmat', 'Услуга', 'Service');
  String get clientComment => _t('Mijoz izohi', 'Комментарий клиента', "Client's note");
  String get openRoute => _t("Yo'nalishni ochish", 'Открыть маршрут', 'Open route');
  String get startWork => _t('Ishni boshlash', 'Начать работу', 'Start work');
  String get finishWork => _t('Ishni yakunlash', 'Завершить работу', 'Finish work');
  String get workTime => _t('Ish vaqti', 'Время работы', 'Work time');
  String workTimeLine(String duration) => _t('Ish vaqti: $duration', 'Время работы: $duration', 'Work time: $duration');
  String get writeToClient => _t('Mijozga yozish', 'Написать клиенту', 'Message the client');
  String get callClient => _t("Mijozga qo'ng'iroq", 'Позвонить клиенту', 'Call the client');
  String get result => _t('Natija', 'Итог', 'Result');
  String get receivedAmount => _t('Olingan summa', 'Получено', 'Amount received');
  String get clientRating => _t('Mijoz bahosi', 'Оценка клиента', "Client's rating");
  String get servicePrice => _t('Xizmat narxi', 'Стоимость услуги', 'Service price');
  String servicePriceLine(String price) => _t('Xizmat narxi: $price', 'Стоимость услуги: $price', 'Service price: $price');
  String get amountFromClient => _t('Mijozdan olinadigan summa', 'Сумма к оплате клиентом', 'Amount to collect');
  String extraAmountLine(String price, String extra) => _t(
      "Xizmat narxi $price · qo'shimcha ish va material: +$extra",
      'Услуга $price · доп. работы и материалы: +$extra',
      'Service $price · extra work and materials: +$extra');
  String get afterWorkPhotos => _t('Ishdan keyingi rasmlar', 'Фото после работы', 'Photos after work');
  String get workCommentHint => _t('Bajarilgan ish haqida qisqacha', 'Кратко о выполненной работе', 'Briefly about the work done');
  String get amountSaved => _t('Summa saqlandi', 'Сумма сохранена', 'Amount saved');
  String amountSavedText(String amount) =>
      _t('Mijozdan olinadigan summa: $amount', 'Сумма к оплате: $amount', 'Amount to collect: $amount');
  String get editAmountTitle => _t('Summani tahrirlash', 'Изменить сумму', 'Edit amount');
  String get editAmountHint => _t(
      "Qo'shimcha ish yoki material bo'lsa, mijoz bilan kelishilgan yakuniy summani kiriting",
      'Если были доп. работы или материалы, введите итоговую сумму, согласованную с клиентом',
      'If there was extra work or materials, enter the final amount agreed with the client');
  String get finalAmount => _t('Yakuniy summa', 'Итоговая сумма', 'Final amount');
  String get amountNoteHint => _t("Masalan: Gofra quvur — 45 000 so'm", 'Например: гофра — 45 000 сум', 'E.g. corrugated pipe — 45,000 UZS');
  String get orderDoneTitle => _t('Buyurtma bajarildi!', 'Заказ выполнен!', 'Order completed!');
  String get orderDoneText => _t(
      'Mijozga xabar yuborildi. U sizni baholagach, reytingingiz yangilanadi.',
      'Клиент получил уведомление. Рейтинг обновится после его оценки.',
      'The client was notified. Your rating updates once they rate you.');
  String get yourEarning => _t('Daromadingiz', 'Ваш доход', 'Your earning');
  String get orderDetails => _t('Buyurtma tafsiloti', 'Детали заказа', 'Order details');
  String get writeMessage => _t('Xabar yozing...', 'Напишите сообщение...', 'Write a message...');
  String get replyOnTheWay => _t("Yo'ldaman", 'Я в пути', "I'm on my way");
  String get replyFiveMinutes => _t('5 daqiqada yetaman', 'Буду через 5 минут', "I'll be there in 5 min");
  String get replyArrived => _t('Yetib keldim', 'Я на месте', "I've arrived");
  String chatAssigned(String day, String time) => _t(
      '$day · Buyurtma sizga biriktirildi $time',
      '$day · Заказ назначен вам в $time',
      '$day · Order assigned to you at $time');
  String chatStarted(String time) => _t('Ish boshlandi · $time', 'Работа начата · $time', 'Work started · $time');

  // ==================== XIZMATLAR (E4.1, E4.2) ====================
  String get myServices => _t('Mening xizmatlarim', 'Мои услуги', 'My services');
  String servicesSummary(int total, int active) => _t(
      '$total ta xizmat · $active tasi faol', '$total услуг · $active активны', '$total services · $active active');
  String get activeFilter => _t('Faol', 'Активные', 'Active');
  String get inactiveFilter => _t('Nofaol', 'Неактивные', 'Inactive');
  String get inactiveHidden =>
      _t("Nofaol — mijozlarga ko'rinmaydi", 'Неактивна — скрыта от клиентов', 'Inactive — hidden from clients');
  String get noServices => _t("Xizmatlar yo'q", 'Услуг нет', 'No services');
  String get addService => _t("Xizmat qo'shish", 'Добавить услугу', 'Add service');
  String get addNewService => _t("Yangi xizmat qo'shish", 'Добавить новую услугу', 'Add a new service');
  String get newService => _t('Yangi xizmat', 'Новая услуга', 'New service');
  String get editService => _t('Xizmatni tahrirlash', 'Изменить услугу', 'Edit service');
  String get serviceSaved => _t('Xizmat saqlandi', 'Услуга сохранена', 'Service saved');
  String priceUnit(PriceUnit unit) => switch (unit) {
        PriceUnit.piece => _t('dona', 'шт.', 'pc'),
        PriceUnit.squareMeter => 'm²',
        PriceUnit.hour => _t('soat', 'час', 'hour'),
      };
  String priceUnitTitle(PriceUnit unit) => switch (unit) {
        PriceUnit.piece => _t('Dona', 'Штука', 'Piece'),
        PriceUnit.squareMeter => 'm²',
        PriceUnit.hour => _t('Soat', 'Час', 'Hour'),
      };
  /// "~1 soat", "~1,5 soat", "~30 daqiqa", "kelishiladi".
  String durationValue(int? minutes) {
    if (minutes == null) return _t('kelishiladi', 'по договорённости', 'negotiable');
    if (minutes < 60) return _t('~$minutes daqiqa', '~$minutes мин', '~$minutes min');
    if (minutes % 60 == 0) {
      return _t('~${minutes ~/ 60} soat', '~${minutes ~/ 60} ч', '~${minutes ~/ 60} h');
    }
    final hours = (minutes / 60).toStringAsFixed(1);
    return _t('~${hours.replaceAll('.', ',')} soat', '~${hours.replaceAll('.', ',')} ч', '~$hours h');
  }

  String durationLine(int? minutes) {
    final value = durationValue(minutes);
    return _t('Davomiylik: $value', 'Длительность: $value', 'Duration: $value');
  }

  String durationPreset(int minutes) => minutes < 60
      ? _t('$minutes daq', '$minutes мин', '$minutes min')
      : _t('${minutes ~/ 60} soat', '${minutes ~/ 60} ч', '${minutes ~/ 60} h');
  String get category => _t('Kategoriya', 'Категория', 'Category');
  String get categoryAutoHint => _t(
      "Mutaxassisligingiz bo'yicha avtomatik belgilanadi",
      'Определяется автоматически по специализации',
      'Set automatically from your specialty');
  String get serviceName => _t('Xizmat nomi', 'Название услуги', 'Service name');
  String get serviceNameHint => _t('Masalan: kran almashtirish', 'Например: замена крана', 'E.g. faucet replacement');
  String get price => _t('Narx', 'Цена', 'Price');
  String get priceUnitLabel => _t('Narx birligi', 'Единица цены', 'Price unit');
  String get estimatedDuration => _t('Taxminiy davomiylik', 'Примерная длительность', 'Estimated duration');
  String get minuteUnit => _t('daqiqa', 'минут', 'minutes');
  String get hourUnit => _t('soat', 'часов', 'hours');
  String get durationHint => _t(
      "Raqam bilan o'zingiz kiriting yoki tayyor variantni tanlang",
      'Введите число или выберите готовый вариант',
      'Enter a number or choose a preset');
  String get descriptionLabel => _t('Tavsif', 'Описание', 'Description');
  String get serviceDescriptionHint =>
      _t('Xizmat haqida qisqacha yozing...', 'Коротко опишите услугу...', 'Briefly describe the service...');
  String get samplePhotos => _t('Rasmlar (ishlaringiz namunasi)', 'Фото (примеры работ)', 'Photos (work samples)');
  String get showToClients => _t("Mijozlarga ko'rsatish", 'Показывать клиентам', 'Show to clients');
  String get showToClientsHint => _t(
      "O'chirsangiz, xizmat vaqtincha yashiriladi",
      'Если выключить, услуга временно скроется',
      'Turn off to hide the service temporarily');

  // ==================== ISH JADVALI VA HUDUD (E5.1, E5.2) ====================
  String get workSchedule => _t('Ish jadvali', 'График работы', 'Work schedule');
  String get workArea => _t('Ish hududi', 'Зона работы', 'Work area');
  String get autoOnline => _t("Jadval bo'yicha onlayn", 'Онлайн по графику', 'Online by schedule');
  String get autoOnlineHint => _t(
      "Ish vaqtida avtomatik onlayn bo'lasiz",
      'В рабочее время вы автоматически онлайн',
      "You'll be online automatically during work hours");
  String get lunchBreak => _t('Tushlik tanaffusi', 'Обеденный перерыв', 'Lunch break');
  String lunchBreakHint(String range) =>
      _t('$range · buyurtma kelmaydi', '$range · заказы не поступают', '$range · no orders');
  String get scheduleSaved => _t('Ish jadvali saqlandi', 'График сохранён', 'Schedule saved');
  String get workAreaHint => _t(
      'Faqat tanlangan tumanlardan buyurtmalar qabul qilinadi!',
      'Заказы принимаются только из выбранных районов!',
      'Orders are accepted only from the selected districts!');
  String get areaSaved => _t('Ish hududi saqlandi', 'Зона работы сохранена', 'Work area saved');
  String get noWorkDays => _t("Ish kunlari yo'q", 'Нет рабочих дней', 'No work days');

  // ==================== DAROMAD (E6.1, E6.2) ====================
  String get week => _t('Hafta', 'Неделя', 'Week');
  String get month => _t('Oy', 'Месяц', 'Month');
  String get year => _t('Yil', 'Год', 'Year');
  String comparedToPrevious(EarningsPeriod period) => switch (period) {
        EarningsPeriod.week => _t("o'tgan haftaga nisbatan", 'к прошлой неделе', 'vs last week'),
        EarningsPeriod.month => _t("o'tgan oyga nisbatan", 'к прошлому месяцу', 'vs last month'),
        EarningsPeriod.year => _t("o'tgan yilga nisbatan", 'к прошлому году', 'vs last year'),
      };
  String chartTitle(EarningsPeriod period) => switch (period) {
        EarningsPeriod.week => _t('Kunlik daromad', 'Доход по дням', 'Daily earnings'),
        EarningsPeriod.month => _t('Haftalik daromad', 'Доход по неделям', 'Weekly earnings'),
        EarningsPeriod.year => _t('Oylik daromad', 'Доход по месяцам', 'Monthly earnings'),
      };
  String get thousandSum => _t("so'm", 'сум', 'UZS');
  String weekNumber(int n) => _t('$n-hafta', '$n нед.', 'W$n');
  String get completedJobs => _t('Bajarilgan ishlar', 'Выполнено работ', 'Completed jobs');
  String get averageAmount => _t("O'rtacha summa, so'm", 'Средний чек, сум', 'Average, UZS');
  String get earningsByService => _t("Xizmatlar bo'yicha daromad", 'Доход по услугам', 'Earnings by service');
  String get earningsByServiceHint => _t(
      'Qaysi xizmatdan qancha ishladingiz', 'Сколько заработали на каждой услуге', 'How much each service earned');
  String get recentIncomes => _t("So'nggi tushumlar", 'Последние поступления', 'Recent income');
  String get byServicesTitle => _t("Xizmatlar bo'yicha", 'По услугам', 'By service');
  String periodTotal(String period) => _t('$period, jami', '$period, всего', '$period, total');

  // ==================== REYTING (E7.1) ====================
  String get ratingAndReviews => _t('Reyting va sharhlar', 'Рейтинг и отзывы', 'Rating and reviews');
  String get whatClientsLiked => _t('Mijozlar nimani yoqtirdi', 'Что понравилось клиентам', 'What clients liked');
  String get withComment => _t('Izohli', 'С текстом', 'With text');
  String get writeReply => _t('Javob yozish', 'Ответить', 'Reply');
  String get yourReply => _t('Sizning javobingiz', 'Ваш ответ', 'Your reply');
  String get replyHint => _t('Mijozga javobingiz...', 'Ваш ответ клиенту...', 'Your reply to the client...');
  String get noReviews => _t("Sharhlar yo'q", 'Отзывов нет', 'No reviews');

  // ==================== PROFIL (E8.1–E8.3) ====================
  String get verifiedMaster => _t('Tasdiqlangan usta', 'Проверенный мастер', 'Verified master');
  String get completedShort => _t('Bajarilgan', 'Выполнено', 'Completed');
  String get editProfile => _t('Profilni tahrirlash', 'Редактировать профиль', 'Edit profile');
  String get workSection => _t('Ish', 'Работа', 'Work');
  String get accountSection => _t('Hisob', 'Аккаунт', 'Account');
  String get helpSection => _t('Yordam', 'Помощь', 'Help');
  String activeServicesCount(int count) =>
      _t('$count ta faol xizmat', '$count активных услуг', '$count active services');
  String areaSummary(int districts, String region) =>
      _t('$districts ta tuman · $region', '$districts районов · $region', '$districts districts · $region');
  String get earningsAndReport => _t('Daromad va hisobot', 'Доход и отчёт', 'Earnings and report');
  String get documents => _t('Hujjatlar', 'Документы', 'Documents');
  String get notifications => _t('Bildirishnomalar', 'Уведомления', 'Notifications');
  String get appearance => _t("Ko'rinish", 'Оформление', 'Appearance');
  String get language => _t('Til', 'Язык', 'Language');
  String get support => _t("Qo'llab-quvvatlash", 'Поддержка', 'Support');
  String get termsOfUse => _t('Foydalanish shartlari', 'Условия использования', 'Terms of use');
  String get logout => _t('Chiqish', 'Выйти', 'Log out');
  String get logoutTitle => _t('Akkauntdan chiqasizmi?', 'Выйти из аккаунта?', 'Log out of your account?');
  String get logoutConfirm => _t(
      'Qayta kirish uchun telefon raqamingizga SMS kod yuboriladi. Chiqqaningizda yangi buyurtmalar kelmaydi.',
      'Для повторного входа на ваш номер придёт SMS-код. После выхода новые заказы поступать не будут.',
      "To sign in again we'll send an SMS code to your number. You won't get new orders while logged out.");
  String get changePhoto => _t('Rasmni almashtirish', 'Сменить фото', 'Change photo');
  String get aboutMe => _t("O'zim haqimda", 'О себе', 'About me');
  String get aboutMeHint => _t(
      'Tajribangiz va ish uslubingiz haqida', 'О вашем опыте и подходе к работе', 'About your experience and work style');
  String get deleteAccount => _t("Akkauntni o'chirish", 'Удалить аккаунт', 'Delete account');
  String get deleteAccountTitle => _t("Akkauntni o'chirasizmi?", 'Удалить аккаунт?', 'Delete your account?');
  String get deleteAccountConfirm => _t(
      "Profilingiz, xizmatlaringiz, reyting va daromad tarixi butunlay o'chiriladi. Bu amalni ortga qaytarib bo'lmaydi.",
      'Профиль, услуги, рейтинг и история доходов будут удалены навсегда. Это действие нельзя отменить.',
      'Your profile, services, rating and earnings history will be deleted permanently. This cannot be undone.');
  String get deleteAccountAck => _t(
      "Tushundim, barcha ma'lumotlarim o'chirilsin",
      'Понимаю, удалить все мои данные',
      'I understand, delete all my data');
  String get profileSaved => _t('Profil saqlandi', 'Профиль сохранён', 'Profile saved');
  String get markRead => _t("O'qildi", 'Прочитано', 'Mark read');
  String get noNotifications => _t("Bildirishnomalar yo'q", 'Уведомлений нет', 'No notifications');

  // ---- Ko'rinish (tema) ----
  String get themeLight => _t("Yorug'", 'Светлая', 'Light');
  String get themeLightHint => _t("Oq fon, to'q matn", 'Светлый фон, тёмный текст', 'Light background, dark text');
  String get themeDark => _t("Qorong'i", 'Тёмная', 'Dark');
  String get themeDarkHint => _t("To'q fon — ko'zni charchatmaydi", 'Тёмный фон — бережёт глаза', 'Dark background — easy on the eyes');
  String get themeSystem => _t("Tizim bo'yicha", 'Как в системе', 'System');
  String get themeSystemHint => _t('Telefon sozlamasiga moslashadi', 'Как в настройках телефона', 'Follows your phone settings');

  // ==================== DIALOGLAR (E9.1–E9.8) ====================
  String get goOfflineTitle => _t("Oflayn bo'lmoqchimisiz?", 'Перейти в офлайн?', 'Go offline?');
  String get goOfflineText => _t(
      "Yangi buyurtmalar kelishi to'xtaydi. Faol buyurtmalaringiz saqlanib qoladi.",
      'Новые заказы перестанут поступать. Активные заказы сохранятся.',
      'New orders will stop coming. Your active orders stay as they are.');
  String get goOffline => _t("Oflayn bo'lish", 'Уйти в офлайн', 'Go offline');
  String get openOrder => _t('Buyurtmani ochish', 'Открыть заказ', 'Open order');
  String get close => _t('Yopish', 'Закрыть', 'Close');
  String get timeUpTitle => _t('Vaqt tugadi', 'Время вышло', "Time's up");
  String get timeUpText => _t(
      "Siz 1 daqiqa ichida javob bermadingiz. Tezkor buyurtma boshqa ustaga o'tkazildi.",
      'Вы не ответили в течение 1 минуты. Срочный заказ передан другому мастеру.',
      "You didn't reply within 1 minute. The urgent order went to another master.");
  String get understood => _t('Tushunarli', 'Понятно', 'Got it');
  String get startWorkTitle => _t('Ishni boshlaysizmi?', 'Начать работу?', 'Start the job?');
  String get startWorkText => _t(
      'Manzilga yetib kelganingizni tasdiqlang. Ish vaqti taymeri ishga tushadi va mijozga xabar boradi.',
      'Подтвердите, что вы на месте. Запустится таймер работы, клиент получит уведомление.',
      "Confirm you've arrived. The work timer starts and the client gets notified.");
  String get startShort => _t('Boshlash', 'Начать', 'Start');
  String get finishWorkTitle => _t('Ishni yakunlaysizmi?', 'Завершить работу?', 'Finish the job?');
  String get finishWorkText => _t(
      "Tasdiqlagach buyurtma «Bajarildi» holatiga o'tadi va summani o'zgartirib bo'lmaydi.",
      'После подтверждения заказ станет «Выполнен», и сумму изменить будет нельзя.',
      "Once confirmed, the order becomes “Completed” and the amount can't be changed.");
  String get amountReceivedFromClient => _t('Mijozdan olingan summa', 'Получено от клиента', 'Collected from client');
  String get back => _t('Ortga', 'Назад', 'Back');
  String get yesDone => _t('Ha, bajarildi', 'Да, выполнено', 'Yes, done');
  String get deleteServiceTitle => _t("Xizmatni o'chirasizmi?", 'Удалить услугу?', 'Delete this service?');
  String deleteServiceText(String title) => _t(
      "«$title» xizmati butunlay o'chiriladi. Vaqtincha yashirish uchun uni nofaol qilishingiz mumkin.",
      'Услуга «$title» будет удалена навсегда. Чтобы временно скрыть её, сделайте её неактивной.',
      '“$title” will be deleted permanently. To hide it temporarily, make it inactive instead.');
  String get deleteService => _t("Xizmatni o'chirish", 'Удалить услугу', 'Delete service');
  String get serviceDeleted => _t("Xizmat o'chirildi", 'Услуга удалена', 'Service deleted');

  // ==================== BOTTOM SHEETLAR (E10.1–E10.12) ====================
  String dayWorkTime(String day) => _t('$day — ish vaqti', '$day — время работы', '$day — working hours');
  String get workTimeHint =>
      _t('Boshlanish va tugash vaqtini tanlang', 'Выберите время начала и окончания', 'Choose the start and end time');
  String get startShortLabel => _t('Boshlanishi', 'Начало', 'Start');
  String get endShortLabel => _t('Tugashi', 'Окончание', 'End');
  String applyToAllWorkDays(String range) =>
      _t("Barcha ish kunlariga qo'llash ($range)", 'Применить ко всем рабочим дням ($range)', 'Apply to all working days ($range)');
  String get endAfterStart => _t(
      "Tugash vaqti boshlanishdan keyin bo'lishi kerak",
      'Время окончания должно быть позже начала',
      'The end time must be after the start time');
  String get addPhotoTitle => _t("Rasm qo'shish", 'Добавить фото', 'Add a photo');
  String get documentPhotoHint =>
      _t("Hujjat aniq va to'liq ko'rinishi kerak", 'Документ должен быть чётким и целиком в кадре', 'The document must be clear and fully visible');
  String get copyAddress => _t('Manzilni nusxalash', 'Скопировать адрес', 'Copy address');
  String get addressCopied => _t('Manzil nusxalandi', 'Адрес скопирован', 'Address copied');
  String get cancelOrder => _t('Buyurtmani bekor qilish', 'Отменить заказ', 'Cancel order');
  String get cancelReasonTitle => _t('Bekor qilish sababi', 'Причина отмены', 'Reason for cancelling');
  String get cancelReasonHint => _t("Sababni tanlang va izoh yozing — mijozga ko'rsatiladi",
      'Выберите причину и напишите комментарий — его увидит клиент', 'Choose a reason and write a comment — the client will see it');
  String get cancelClientNoAnswer => _t('Mijoz javob bermayapti', 'Клиент не отвечает', "The client doesn't answer");
  String get cancelClientAsked => _t("Mijoz bekor qilishni so'radi", 'Клиент попросил отменить', 'The client asked to cancel');
  String get cancelWrongAddress =>
      _t("Manzil noto'g'ri yoki topilmadi", 'Адрес неверный или не найден', 'Wrong address or not found');
  String get cancelWarning => _t(
      "Tez-tez bekor qilish reytingingizga va yangi buyurtmalar soniga ta'sir qiladi.",
      'Частые отмены влияют на рейтинг и количество новых заказов.',
      'Frequent cancellations affect your rating and the number of new orders.');
  String get orderCancelled => _t('Buyurtma bekor qilindi', 'Заказ отменён', 'Order cancelled');
  String clientOrderLine(String number) => _t('Mijoz · $number', 'Клиент · $number', 'Client · $number');
  String get makeCall => _t("Qo'ng'iroq qilish", 'Позвонить', 'Call');
  String get whereOpenRoute => _t("Yo'nalishni qayerda ochamiz?", 'Где открыть маршрут?', 'Where should we open the route?');
  String get yandexNavigator => _t('Yandex Navigator', 'Яндекс Навигатор', 'Yandex Navigator');
  String get yandexMaps => _t('Yandex Xaritalar', 'Яндекс Карты', 'Yandex Maps');
  String get googleMaps => _t('Google Maps', 'Google Карты', 'Google Maps');
  String get rememberChoice => _t('Tanlovni eslab qolish', 'Запомнить выбор', 'Remember my choice');
  String get open => _t('Ochish', 'Открыть', 'Open');
  String get choosePeriod => _t('Davrni tanlang', 'Выберите период', 'Choose a period');
  String get lastWeek => _t("O'tgan hafta", 'Прошлая неделя', 'Last week');
  String get lastMonth => _t("O'tgan oy", 'Прошлый месяц', 'Last month');
  String get thisWeekShort => _t('Bu hafta', 'Эта неделя', 'This week');
  String get thisMonthShort => _t('Bu oy', 'Этот месяц', 'This month');
  String daysCount(int n) => _t('$n kun', '$n дн.', n == 1 ? '1 day' : '$n days');
  String monthYear(int month, int year) => '${monthName(month)} $year';
  String get apply => _t("Qo'llash", 'Применить', 'Apply');
  String get replyToReview => _t('Sharhga javob', 'Ответ на отзыв', 'Reply to review');
  String get replyVisibleHint =>
      _t("Javobingiz mijozlarga ko'rinadi", 'Ваш ответ увидят клиенты', 'Clients will see your reply');
  String get replySent => _t('Javob yuborildi', 'Ответ отправлен', 'Reply sent');
  String get supportHint => _t(
      "Savol yoki muammo bo'lsa, biz 24/7 yordam beramiz",
      'Если есть вопрос или проблема — поможем 24/7',
      "Got a question or a problem? We're here 24/7");
  String get writeInTelegram => _t('Telegram orqali yozish', 'Написать в Telegram', 'Message us on Telegram');
  String get supportHours => _t('Ish vaqti: har kuni, 24/7', 'Время работы: ежедневно, 24/7', 'Hours: every day, 24/7');

  // ==================== SPLASH VA TANISHTIRUV (E0) ====================
  String get appTagline => _t('Ustalar uchun ilova', 'Приложение для мастеров', 'App for professionals');
  String versionLabel(String v) => _t('Versiya $v', 'Версия $v', 'Version $v');
  String get loadingData => _t("Ma'lumotlar yuklanmoqda…", 'Загружаем данные…', 'Loading data…');
  String get checkConnectionRetry =>
      _t("Ulanishni tekshirib, qayta urinib ko'ring", 'Проверьте подключение и попробуйте снова', 'Check your connection and try again');
  String get newVersionTitle => _t('Yangi versiya mavjud', 'Доступна новая версия', 'A new version is available');
  String newVersionText(String v) => _t(
      "Jobbank Usta $v versiyasi chiqdi: ilova tezroq ishlaydi va yangi imkoniyatlar qo'shildi. Davom etish uchun ilovani yangilang.",
      'Вышла версия Jobbank Usta $v: приложение работает быстрее и получило новые возможности. Обновите приложение, чтобы продолжить.',
      'Jobbank Usta $v is out: the app is faster and has new features. Update the app to continue.');
  String get update => _t('Yangilash', 'Обновить', 'Update');
  String get updateRequired => _t('Bu yangilanish majburiy', 'Это обязательное обновление', 'This update is required');
  String get skip => _t("O'tkazib yuborish", 'Пропустить', 'Skip');
  String get next => _t('Keyingi', 'Далее', 'Next');
  String get start => _t('Boshlash', 'Начать', 'Get started');
  String get haveAccount => _t('Hisobingiz bormi?', 'Уже есть аккаунт?', 'Have an account?');
  String get signIn => _t('Kirish', 'Войти', 'Sign in');
  String get onboarding1Title => _t('Buyurtmalarni qabul qiling', 'Принимайте заказы', 'Accept orders');
  String get onboarding1Text => _t(
      "Hududingizdagi yangi buyurtmalar darhol keladi. Tezkor so'rovlarga 1 daqiqa ichida javob bering.",
      'Новые заказы в вашем районе приходят сразу. На срочные запросы отвечайте в течение 1 минуты.',
      'New orders in your area arrive instantly. Reply to urgent requests within 1 minute.');
  String get onboarding2Title => _t('Jadval va ish hududi', 'График и район работы', 'Schedule and work area');
  String get onboarding2Text => _t(
      "Ish kunlari, soatlari va tumanlaringizni belgilang — buyurtmalar faqat shu vaqt va hududda keladi.",
      'Укажите рабочие дни, часы и районы — заказы будут приходить только в это время и в этих районах.',
      'Set your working days, hours and districts — orders come only at those times and places.');
  String get onboarding3Title => _t('Daromadingizni kuzating', 'Следите за доходом', 'Track your earnings');
  String get onboarding3Text => _t(
      "Bajarilgan ishlar, daromad va reytingingiz bir joyda. Yaxshi baho — ko'proq buyurtma.",
      'Выполненные работы, доход и рейтинг — в одном месте. Хорошая оценка — больше заказов.',
      'Completed jobs, earnings and rating in one place. Better rating — more orders.');
  String get newOrderShort => _t('Yangi buyurtma', 'Новый заказ', 'New order');
  String get quickShort => _t('Tezkor', 'Срочно', 'Urgent');
  String newOrdersCountShort(int n) => _t('+$n ta yangi buyurtma', '+$n новых заказа', '+$n new orders');
  String get workDaysShort => _t('Ish kunlari', 'Рабочие дни', 'Working days');
  String get tashkentShort => _t('Toshkent', 'Ташкент', 'Tashkent');
  String reviewsCountShort(int n) => _t('$n sharh', '$n отзывов', '$n reviews');
  String jobsDoneCount(int n) => _t('$n ta ish bajarildi', '$n работ выполнено', '$n jobs done');

  // ==================== RO'YXATDAN O'TISH — MyID (E1) ====================
  String get identityTitle => _t('Shaxsni tasdiqlash', 'Подтверждение личности', 'Identity verification');
  String get myIdVerifyTitle => _t('Shaxsingizni MyID orqali tasdiqlang', 'Подтвердите личность через MyID', 'Verify your identity with MyID');
  String get myIdStep1 => _t('MyID oynasi ochiladi', 'Откроется окно MyID', 'The MyID window opens');
  String get myIdStep2 => _t("Yuzingizni kameraga ko'rsatasiz", 'Покажите лицо камере', 'Show your face to the camera');
  String get myIdStep3 => _t("Ma'lumotlaringiz avtomatik to'ldiriladi", 'Данные заполнятся автоматически', 'Your details are filled in automatically');
  String get myIdVerifyButton => _t('MyID orqali tasdiqlash', 'Подтвердить через MyID', 'Verify with MyID');
  String get placeFaceInFrame => _t('Yuzingizni ramka ichiga joylashtiring', 'Поместите лицо в рамку', 'Place your face inside the frame');
  String get holdPhoneHint => _t(
      "Telefonni yuz darajasida ushlang va yorug' joyda turing",
      'Держите телефон на уровне лица и стойте в светлом месте',
      'Hold the phone at face level and stand in a well-lit place');
  String checkingPercent(int p) => _t('Tekshirilmoqda… $p%', 'Проверка… $p%', 'Checking… $p%');
  String get identityConfirmed => _t('Shaxsingiz tasdiqlandi', 'Личность подтверждена', 'Identity confirmed');
  String get birthDate => _t("Tug'ilgan sana", 'Дата рождения', 'Date of birth');
  String get professionAndExperience => _t('Kasb va tajriba', 'Профессия и опыт', 'Profession and experience');
  String get verifiedByMyId => _t('MyID orqali tasdiqlangan', 'Подтверждено через MyID', 'Verified with MyID');
  String get verifiedByMyIdLocked =>
      _t("MyID orqali tasdiqlangan — o'zgartirib bo'lmaydi", 'Подтверждено через MyID — изменить нельзя', "Verified with MyID — can't be changed");
  String get chooseOneOrMoreDirections =>
      _t("Bir yoki bir nechta yo'nalishni tanlang", 'Выберите одно или несколько направлений', 'Choose one or more directions');
  String get scheduleWeekHint =>
      _t('Hafta davomida ish kuni va vaqtini belgilang!', 'Отметьте рабочие дни и часы на неделе!', 'Set your working days and hours for the week!');
  String get dataInReview => _t("Ma'lumotlar tekshirilmoqda", 'Данные проверяются', 'Data in review');
  String get verifyIdentityFirst => _t('Avval shaxsingizni tasdiqlang', 'Сначала подтвердите личность', 'Verify your identity first');
  String get experienceYearsTitle => _t('Tajriba (yil)', 'Опыт (лет)', 'Experience (years)');
  String get experienceYearsHint =>
      _t('Necha yillik ish tajribangiz borligini kiriting', 'Введите, сколько лет у вас опыта', 'Enter how many years of experience you have');
  String get yearUnit => _t('yil', 'лет', 'yrs');
  String experienceYearsRule(int min, int max) =>
      _t('Faqat raqam kiritiladi ($min–$max)', 'Только число ($min–$max)', 'Numbers only ($min–$max)');
  String get updateExperienceTitle => _t('Tajribani yangilang', 'Обновите опыт', 'Update your experience');
  String get updateExperienceHint => _t('Necha yillik ish tajribangiz bor?', 'Сколько лет у вас опыта?', 'How many years of experience do you have?');
  String get manualEntry => _t("Qo'lda", 'Вручную', 'Enter manually');
  String get currentBadge => _t('Joriy', 'Текущий', 'Current');
  String experienceSetTo(String v) => _t('Tajriba $v qilib belgilandi', 'Опыт установлен: $v', 'Experience set to $v');
  String get updatedConfirmWithSave =>
      _t('Yangilandi — «Saqlash» bilan tasdiqlang', 'Обновлено — подтвердите «Сохранить»', 'Updated — confirm with “Save”');
  String get applyToAllDays => _t("Barcha kunlarga qo'llash", 'Применить ко всем дням', 'Apply to all days');

  // ==================== BOSH SAHIFA VA BUYURTMALAR (E2, E3) ====================
  String get finishShort => _t('Tugatish', 'Завершить', 'Finish');
  String get goodMorning => _t('Xayrli tong,', 'Доброе утро,', 'Good morning,');
  String get goodAfternoon => _t('Xayrli kun,', 'Добрый день,', 'Good afternoon,');
  String get goodEvening => _t('Xayrli kech,', 'Добрый вечер,', 'Good evening,');
  String get openForOrders => _t('Buyurtmalarga ochiq', 'Открыт для заказов', 'Open for orders');
  String get openForOrdersHint =>
      _t('Yangi buyurtmalar qabul qilishga ochiqsiz', 'Вы готовы принимать новые заказы', "You're ready to accept new orders");
  String get offlineNow => _t('Hozir oflayndasiz', 'Сейчас вы офлайн', "You're offline now");
  String get offlineNowHint => _t('Yangi buyurtmalar qabul qilinmaydi', 'Новые заказы не принимаются', 'New orders are not accepted');
  String get earningsShort => _t('Daromadlar', 'Доход', 'Earnings');
  String countPieces(int n) => _t('$n ta', '$n', '$n');
  String get now => _t('Hozir', 'Сейчас', 'Now');
  String get chat => _t('Chat', 'Чат', 'Chat');
  String get call => _t("Qo'ng'iroq", 'Позвонить', 'Call');
  String get quickActions => _t('Tezkor amallar', 'Быстрые действия', 'Quick actions');
  String get myServicesShort => _t('Xizmatlarim', 'Мои услуги', 'My services');
  String scheduleWithDistricts(String range, int n) =>
      _t('$range · $n ta tuman', '$range · районов: $n', '$range · $n districts');
  String get rejectReasonHintNew => _t(
      'Sababini tanlang — iltimos, buyurtmani olishdan voz kechish sababini tanlang',
      'Выберите причину — пожалуйста, укажите, почему вы отказываетесь от заказа',
      'Choose a reason — please tell us why you are declining the order');
  String get newShort => _t('Yangi', 'Новый', 'New');
  String weeksShort(int n) => _t('$n hafta', '$n нед.', n == 1 ? '1 week' : '$n weeks');

  /// Buyurtma vaqti qoidasi (dizayn "Izoh · Buyurtma vaqti formati"):
  /// 24 soatgacha — "14:52", 7 kungacha — "1 hafta", 1 oygacha — "n hafta",
  /// undan keyin — "12.10.2026".
  String orderTimeShort(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inHours < 24) return hm(d);
    if (diff.inDays < 7) return weeksShort(1);
    if (diff.inDays < 30) return weeksShort(diff.inDays ~/ 7);
    return dateNumeric(d);
  }

  // ==================== XIZMAT QO'SHISH VA TAFSILOTI (E4.2–E4.6) ====================
  String get chooseCategory => _t('Kategoriyani tanlang', 'Выберите категорию', 'Choose a category');
  String get chooseCategoryHint =>
      _t("Xizmatingiz qaysi yo'nalishga tegishli?", 'К какому направлению относится услуга?', 'Which field does your service belong to?');
  String photosCount(int n, int max) => _t('Rasmlar ($n/$max)', 'Фото ($n/$max)', 'Photos ($n/$max)');
  String get previewTitle => _t("Ko'rib chiqish", 'Предпросмотр', 'Preview');
  String get previewInfo => _t(
      "Mijozlar xizmatingizni aynan shunday ko'radi. E'lon qilishdan oldin tekshirib oling.",
      'Клиенты увидят услугу именно так. Проверьте перед публикацией.',
      'Clients will see your service exactly like this. Check it before publishing.');
  String get publish => _t("E'lon qilish", 'Опубликовать', 'Publish');
  String get serviceAddedTitle => _t("Xizmat qo'shildi!", 'Услуга добавлена!', 'Service added!');
  String get serviceAddedText => _t(
      "Xizmatingiz e'lon qilindi va endi hududingizdagi mijozlarga ko'rinadi.",
      'Услуга опубликована и теперь видна клиентам в вашем районе.',
      'Your service is published and now visible to clients in your area.');
  String get serviceTip => _t(
      "Maslahat: sifatli rasmlar va aniq narx ko'proq buyurtma olib keladi.",
      'Совет: качественные фото и точная цена приносят больше заказов.',
      'Tip: good photos and an exact price bring more orders.');
  String get goToMyServices => _t("Xizmatlarimga o'tish", 'К моим услугам', 'Go to my services');
  String get addAnotherService => _t("Yana xizmat qo'shish", 'Добавить ещё услугу', 'Add another service');
  String get serviceDetails => _t('Xizmat tafsiloti', 'Детали услуги', 'Service details');
  String get activeVisible => _t("Faol — mijozlarga ko'rinadi", 'Активна — видна клиентам', 'Active — visible to clients');
  String get views => _t("Ko'rishlar", 'Просмотры', 'Views');
  String get addedDate => _t("Qo'shilgan sana", 'Дата добавления', 'Date added');
  String get durationTitle => _t('Davomiylik', 'Длительность', 'Duration');
  String get recentReviews => _t("So'nggi sharhlar", 'Последние отзывы', 'Recent reviews');
  String warrantyMonthsLabel(int n) => _t('Kafolat $n oy', 'Гарантия $n мес.', '$n-month warranty');
  String get activeShort => _t('Faol', 'Активна', 'Active');
  String masterStatsLine(double rating, int reviews, int orders) => _t(
      '${rating.toStringAsFixed(1)} · $reviews sharh · $orders buyurtma',
      '${rating.toStringAsFixed(1)} · $reviews отзывов · $orders заказов',
      '${rating.toStringAsFixed(1)} · $reviews reviews · $orders orders');

  /// "12.10.2026".
  String dateNumeric(DateTime d) => '${_two(d.day)}.${_two(d.month)}.${d.year}';

  // ==================== PROFIL (E8.1) ====================
  String get completedOrdersTitle => _t('Yakunlangan buyurtmalar', 'Завершённые заказы', 'Completed orders');
  String ratingWith(double v) => _t('Reyting · ${v.toStringAsFixed(1)}', 'Рейтинг · ${v.toStringAsFixed(1)}',
      'Rating · ${v.toStringAsFixed(1)}');
  String get reviewsShort => _t('Sharhlar', 'Отзывы', 'Reviews');
  String get verifiedUpper => _t('TASDIQLANGAN', 'ПОДТВЕРЖДЁН', 'VERIFIED');
  String get myIdTitle => 'MyID';
  String get hiddenShort => _t('Yashirin', 'Скрыта', 'Hidden');
  String serviceRatingOrders(double rating, int orders) => _t(
      '${rating.toStringAsFixed(1)} · $orders buyurtma',
      '${rating.toStringAsFixed(1)} · $orders заказов',
      '${rating.toStringAsFixed(1)} · $orders orders');
  String get addServiceTwoLine => _t("Xizmat\nqo'shish", 'Добавить\nуслугу', 'Add\nservice');
  String get appLanguage => _t('Ilova tili', 'Язык приложения', 'App language');
  String get aboutUs => _t('Biz haqimizda', 'О нас', 'About us');
  String get privacyPolicy => _t('Maxfiylik siyosati', 'Политика конфиденциальности', 'Privacy policy');
  String appVersionFull(String version, int build) =>
      _t('Jobbank Usta · Versiya $version ($build)', 'Jobbank Usta · Версия $version ($build)',
          'Jobbank Usta · Version $version ($build)');

  // ==================== BIZ HAQIMIZDA, SHARTLAR, MAXFIYLIK (E8.4–E8.6) ====================
  String get aboutHeroText => _t(
      "Jobbank.uz — missiyamiz, qadriyatlarimiz va loyiha ortidagi jamoa haqida.",
      'Jobbank.uz — о нашей миссии, ценностях и команде проекта.',
      'Jobbank.uz — our mission, values and the team behind the project.');
  String get specialistsShort => _t('mutaxassis', 'специалистов', 'specialists');
  String get ordersShortLower => _t('buyurtma', 'заказов', 'orders');
  String get ratingLower => _t('reyting', 'рейтинг', 'rating');
  String get ourMission => _t('Bizning missiyamiz', 'Наша миссия', 'Our mission');
  String get ourMissionText => _t(
      "Jobbank.uz — O'zbekistondagi ish va xizmatlarni topish bo'yicha yetakchi onlayn platforma bo'lib, "
          "mijozlar va mutaxassislar o'rtasidagi aloqani soddalashtirishga qaratilgan. Maqsadimiz — "
          "iste'dodlarni imkoniyatlar bilan bog'lash.",
      'Jobbank.uz — ведущая онлайн-платформа Узбекистана для поиска работы и услуг, которая упрощает связь '
          'между клиентами и специалистами. Наша цель — соединять таланты с возможностями.',
      "Jobbank.uz is Uzbekistan's leading online platform for finding jobs and services, making it easier "
          'for clients and specialists to connect. Our goal is to match talent with opportunity.');
  List<(String, String)> get aboutValues => [
        (
          _t('Shaffoflik', 'Прозрачность', 'Transparency'),
          _t("Barcha xizmatlarning narxi va tavsifi oldindan ko'rsatiladi.",
              'Цена и описание всех услуг видны заранее.', 'Prices and descriptions of all services are shown upfront.'),
        ),
        (
          _t('Innovatsiya', 'Инновации', 'Innovation'),
          _t("Tizim sizni hududingizdagi faol mutaxassislarga yo'naltiradi.",
              'Система направляет к активным специалистам в вашем районе.',
              'The system connects you with active specialists in your area.'),
        ),
        (
          _t("Mijozga yo'naltirilganlik", 'Клиентоориентированность', 'Customer focus'),
          _t('Buyurtmalar tez qabul qilinadi va hal etiladi.', 'Заказы быстро принимаются и выполняются.',
              'Orders are accepted and resolved quickly.'),
        ),
        (
          _t('Rivojlanish', 'Развитие', 'Growth'),
          _t("Mutaxassislar muntazam buyurtma olib, kasbiy o'sadi.",
              'Специалисты регулярно получают заказы и растут профессионально.',
              'Specialists get regular orders and grow professionally.'),
        ),
      ];
  String lastUpdated(String date) =>
      _t('Oxirgi yangilanish: $date', 'Последнее обновление: $date', 'Last updated: $date');
  String get legalUpdatedDate => _t('1-noyabr, 2026', '1 ноября 2026', 'November 1, 2026');
  List<(String, String)> get termsSections => [
        (
          _t('1. Umumiy qoidalar', '1. Общие положения', '1. General rules'),
          _t(
              "Jobbank Usta ilovasidan foydalanib, siz ushbu shartlarga rozilik bildirasiz. Shaxsingiz MyID orqali tasdiqlangan bo'lishi shart.",
              'Пользуясь приложением Jobbank Usta, вы соглашаетесь с этими условиями. Ваша личность должна быть подтверждена через MyID.',
              'By using Jobbank Usta you agree to these terms. Your identity must be verified via MyID.'),
        ),
        (
          _t('2. Buyurtmalarni qabul qilish', '2. Приём заказов', '2. Accepting orders'),
          _t(
              "Qabul qilingan buyurtmani belgilangan vaqtda bajarish, kechikish bo'lsa mijozni oldindan ogohlantirish kerak.",
              'Принятый заказ нужно выполнить в срок, а при опоздании заранее предупредить клиента.',
              'Accepted orders must be completed on time; warn the client in advance if you are late.'),
        ),
        (
          _t("3. Narx va to'lov", '3. Цена и оплата', '3. Price and payment'),
          _t(
              "Xizmat narxi ilovada ko'rsatilgandek bo'ladi. Qo'shimcha ish faqat mijoz roziligi bilan summaga qo'shiladi.",
              'Цена услуги соответствует указанной в приложении. Дополнительные работы добавляются только с согласия клиента.',
              'The service price is as shown in the app. Extra work is added only with the client\'s consent.'),
        ),
        (
          _t('4. Reyting va sharhlar', '4. Рейтинг и отзывы', '4. Ratings and reviews'),
          _t(
              'Mijozlar har bir ishdan keyin baho qoldiradi. Past reyting buyurtmalar sonini kamaytirishi mumkin.',
              'Клиенты оценивают каждую работу. Низкий рейтинг может уменьшить количество заказов.',
              'Clients rate every job. A low rating may reduce the number of orders.'),
        ),
        (
          _t('5. Hisobni bloklash', '5. Блокировка аккаунта', '5. Account suspension'),
          _t(
              'Qoidalar qayta-qayta buzilganda hisob vaqtincha yoki butunlay bloklanishi mumkin.',
              'При неоднократном нарушении правил аккаунт может быть заблокирован временно или навсегда.',
              'Repeated violations may lead to a temporary or permanent account suspension.'),
        ),
      ];
  List<(String, String)> get privacySections => [
        (
          _t("1. Qanday ma'lumot olinadi", '1. Какие данные собираются', '1. What data we collect'),
          _t(
              "F.I.Sh, tug'ilgan sana va telefon raqam — MyID orqali. Pasport yoki hujjat rasmlari so'ralmaydi va saqlanmaydi.",
              'Ф.И.О., дата рождения и номер телефона — через MyID. Фото паспорта или документов не запрашиваются и не хранятся.',
              'Full name, date of birth and phone number — via MyID. Passport or document photos are neither requested nor stored.'),
        ),
        (
          _t('2. Joylashuv', '2. Геолокация', '2. Location'),
          _t(
              "Joylashuvingiz faqat onlayn bo'lganingizda yaqin buyurtmalarni ko'rsatish uchun ishlatiladi.",
              'Геолокация используется только когда вы онлайн, чтобы показывать ближайшие заказы.',
              'Your location is used only while you are online to show nearby orders.'),
        ),
        (
          _t("3. Ma'lumotlardan foydalanish", '3. Использование данных', '3. How data is used'),
          _t(
              "Ma'lumotlar buyurtmalarni ulash, to'lovlar va qo'llab-quvvatlash uchun ishlatiladi. Uchinchi shaxslarga sotilmaydi.",
              'Данные используются для подбора заказов, оплаты и поддержки. Третьим лицам не продаются.',
              'Data is used to match orders, for payments and support. It is never sold to third parties.'),
        ),
        (
          _t('4. Saqlash muddati', '4. Срок хранения', '4. Retention'),
          _t(
              "Hisob o'chirilganda shaxsiy ma'lumotlar qonunda belgilangan muddatdan keyin o'chiriladi.",
              'После удаления аккаунта личные данные удаляются по истечении установленного законом срока.',
              'When the account is deleted, personal data is erased after the period set by law.'),
        ),
        (
          _t("5. Bog'lanish", '5. Связь', '5. Contact'),
          _t(
              "Savollar bo'lsa, Profil → Qo'llab-quvvatlash orqali murojaat qiling.",
              'Если есть вопросы, обратитесь через Профиль → Поддержка.',
              'If you have questions, contact us via Profile → Support.'),
        ),
      ];

  /// Profil maydonidagi tajriba: "1 yilgacha", "1 — 3 yil", "3 — 5 yil", "7 yil".
  String experienceValue(ExperienceLevel level, int years) => switch (level) {
        ExperienceLevel.lessThanYear => _t('1 yilgacha', 'до 1 года', 'under 1 year'),
        ExperienceLevel.oneToThree => _t('1 — 3 yil', '1 — 3 года', '1 — 3 years'),
        ExperienceLevel.threeToFive => _t('3 — 5 yil', '3 — 5 лет', '3 — 5 years'),
        ExperienceLevel.custom => _t('$years yil', '$years лет', '$years years'),
      };

  // ==================== BILDIRISHNOMALAR (E8.3) ====================
  String get viewRequest => _t("So'rovni ko'rish", 'Посмотреть запрос', 'View request');
  String get viewReport => _t("Hisobotni ko'rish", 'Посмотреть отчёт', 'View report');
  String daysAgo(int n) => _t('$n kun oldin', '$n дн. назад', '$n days ago');

  // ==================== BEKOR QILISH (E10.4) ====================
  String get cancelNoParts => _t("Ehtiyot qism yoki material yo'q", 'Нет запчастей или материала', 'No spare parts or materials');
  String get commentToClient => _t('Mijozga izoh', 'Комментарий клиенту', 'Comment to the client');
  String get commentToClientHint =>
      _t("Masalan: kerakli qism omborda yo'q, 2–3 kun kerak bo'ladi", 'Например: нужной детали нет на складе, понадобится 2–3 дня', 'E.g. the part is out of stock, it will take 2–3 days');
  String get commentVisibleToClient => _t("Izoh mijozning buyurtma sahifasida ko'rinadi",
      'Комментарий будет виден на странице заказа клиента', "The comment is shown on the client's order page");

  // ==================== MOBIL API ====================
  String get enterPhoneToRegister => _t(
      "Ro'yxatdan o'tish uchun avval telefon raqamingizni kiriting",
      'Чтобы зарегистрироваться, сначала введите номер телефона',
      'Enter your phone number first to register');
  String get fullNameSheetHint => _t(
      "Pasportdagidek to'liq ism va familiyangizni kiriting",
      'Введите имя и фамилию как в паспорте',
      'Enter your full name as in your passport');

  /// Bildirishnoma sarlavhasi (API faqat turini qaytaradi).
  String notificationTitle(NotificationType type) => switch (type) {
        NotificationType.quickOrder => _t("Tezkor buyurtma so'rovi", 'Срочный запрос', 'Urgent order request'),
        NotificationType.newOrder => _t('Yangi buyurtma', 'Новый заказ', 'New order'),
        NotificationType.rating => _t('Yangi baho', 'Новая оценка', 'New rating'),
        NotificationType.cancelled => _t('Buyurtma bekor qilindi', 'Заказ отменён', 'Order cancelled'),
        NotificationType.report => _t('Haftalik hisobot tayyor', 'Недельный отчёт готов', 'Weekly report is ready'),
        NotificationType.schedule => _t('Ish jadvali eslatmasi', 'Напоминание о графике', 'Schedule reminder'),
        NotificationType.verified => _t('Profilingiz tasdiqlandi', 'Профиль подтверждён', 'Your profile is verified'),
        NotificationType.chat => _t('Yangi xabar', 'Новое сообщение', 'New message'),
        NotificationType.system => _t('Bildirishnoma', 'Уведомление', 'Notification'),
      };

  /// Push banneri: chat xabarining sarlavhasi (yuboruvchi ismi kelmasa).
  /// Tezkor taklif qabul qilinmadi (`410`): muddat o'tgan yoki boshqa ustaga ketgan.
  String get offerGoneTitle => _t('Ariza endi mavjud emas', 'Заявка больше недоступна', 'Request is no longer available');
  String get offerGoneText => _t(
      "Javob berish vaqti tugadi yoki ariza boshqa ustaga o'tdi. Keyingi arizalarni kuting.",
      'Время на ответ истекло или заявку уже взял другой мастер. Ожидайте следующие заявки.',
      'The response time is over or another master has taken it. Wait for the next requests.');

  /// Ilova ichidagi xabar: yangi tezkor ariza (push kelmagan bo'lsa ham).
  String get newQuickOrder => _t('⚡ Tezkor buyurtma', '⚡ Срочный заказ', '⚡ Urgent order');

  String get newMessage => _t('Yangi xabar', 'Новое сообщение', 'New message');

  // ==================== MOBIL API (6-bosqich) ====================
  String get deleteAccountCodeHint => _t(
      "Telefoningizga yuborilgan kodni kiriting. Akkaunt bloklanadi, xizmatlaringiz yashiriladi.",
      'Введите код из SMS. Аккаунт будет заблокирован, услуги скрыты.',
      'Enter the code sent to your phone. The account will be blocked and services hidden.');

  String get registerTokenMissing => _t(
        "Tasdiqlash muddati tugadi. Raqamni qaytadan kiriting va SMS kodni tasdiqlang.",
        'Срок подтверждения истёк. Введите номер заново и подтвердите SMS-код.',
        'Verification expired. Enter your number again and confirm the SMS code.',
      );

  String get photoUpdated => _t('Profil rasmi yangilandi', 'Фото профиля обновлено', 'Profile photo updated');
  String get photoDeleted => _t("Profil rasmi o'chirildi", 'Фото профиля удалено', 'Profile photo deleted');

  String get noActiveSubscription => _t(
        "Faol obunangiz yo'q — yangi va tezkor buyurtmalar kelmaydi. Obunani faollashtiring.",
        'Нет активной подписки — новые и срочные заказы не поступают. Активируйте подписку.',
        'No active subscription — new and urgent orders will not arrive. Please activate a subscription.',
      );
  String subscriptionEndsIn(int days) => days <= 0
      ? _t('Obunangiz bugun tugaydi', 'Подписка заканчивается сегодня', 'Your subscription ends today')
      : _t('Obuna tugashiga $days kun qoldi', 'До окончания подписки осталось $days дн.',
          'Your subscription ends in $days days');

  String get messageNotSent => _t('Xabar yuborilmadi', 'Сообщение не отправлено', 'Message not sent');
  String get chats => _t('Xabarlar', 'Сообщения', 'Messages');
  String get chatsSearchHint => _t("Mijoz ismi bo'yicha qidirish", 'Поиск по имени клиента', 'Search by client name');
  String get chatOpensAfterAccept => _t(
        'Chat buyurtma qabul qilingandan keyin ochiladi',
        'Чат открывается после принятия заказа',
        'Chat opens after the order is accepted',
      );
  String get noChats => _t("Hozircha suhbatlar yo'q", 'Пока нет переписок', 'No conversations yet');
  String get youPrefix => _t('Siz', 'Вы', 'You');
  String get photoMessage => _t('Rasm', 'Фото', 'Photo');
  String get noRecentIncomes => _t("Hozircha tushumlar yo'q", 'Пока нет поступлений', 'No income yet');
  String get noRecentIncomesHint => _t(
        "Bajarilgan buyurtmalardan tushgan pul shu yerda ko'rinadi",
        'Здесь появятся деньги за выполненные заказы',
        'Money from completed orders will appear here',
      );

  String get sending => _t('Yuborilmoqda...', 'Отправляется...', 'Sending...');
  String get appleMaps => _t('Apple Xaritalar', 'Apple Карты', 'Apple Maps');
  String get otherApp => _t('Boshqa ilova', 'Другое приложение', 'Other app');
  String get openInBrowser => _t('Brauzerda ochish', 'Открыть в браузере', 'Open in browser');

  String get viewProfile => _t("Profilni ko'rish", 'Посмотреть профиль', 'View profile');
  String get openChat => _t('Chatni ochish', 'Открыть чат', 'Open chat');
  String get deleteChatTitle => _t("Suhbatni o'chirasizmi?", 'Удалить переписку?', 'Delete conversation?');
  String deleteChatConfirm(String name) => _t(
        "$name bilan suhbat ro'yxatdan olib tashlanadi. Mijoz yangi xabar yozsa, suhbat yana paydo bo'ladi.",
        'Переписка с $name будет удалена из списка. Если клиент напишет снова, она появится.',
        'The conversation with $name will be removed from the list. It will reappear if the client writes again.',
      );
  String get chatDeleted => _t("Suhbat o'chirildi", 'Переписка удалена', 'Conversation deleted');

  String get finishCurrentOrderTitle =>
      _t('Avval joriy buyurtmani yakunlang', 'Сначала завершите текущий заказ', 'Finish your current order first');
  String get finishCurrentOrderText => _t(
        "Bir vaqtda faqat bitta buyurtma bajarish mumkin. Joriy buyurtmani yakunlagach, yangilarini qabul qila olasiz.",
        'Одновременно можно выполнять только один заказ. Завершите текущий, чтобы принимать новые.',
        'You can only work on one order at a time. Finish the current one to accept new orders.',
      );
}
