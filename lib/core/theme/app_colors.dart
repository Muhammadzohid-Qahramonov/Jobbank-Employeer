import "../../src.dart";

/// Ilovaning barcha ranglari (palitra). Nomlar — rangning HEX kodi.
///
/// ⚠️ Widgetlarda bu yerdan to'g'ridan-to'g'ri foydalanmang — rejimga
/// (yorug'/tungi) mos rang uchun `context.color.primary` kabi
/// [AppThemeColors] orqali oling. Bu klass faqat tema fayllari uchun.
abstract class AppColors {
  static const transparent = Color(0x00000000);
  static const c000000 = Color(0xFF000000);
  static const cFFFFFF = Color(0xFFFFFFFF);

  // ==================== BREND (jobbank.uz ko'k) ====================
  static const c2563EB = Color(0xFF2563EB); // primary
  static const c1D4ED8 = Color(0xFF1D4ED8); // primary (to'q)
  static const c1E40AF = Color(0xFF1E40AF); // Tezkor FAB gradienti oxiri (tungi)
  static const c3B82F6 = Color(0xFF3B82F6); // primary (tungi rejim)
  static const c60A5FA = Color(0xFF60A5FA); // gradient boshi / info (tungi)
  static const c38BDF8 = Color(0xFF38BDF8); // logo gradienti
  static const cE8EFFE = Color(0xFFE8EFFE); // primary och fon
  static const c1C2A47 = Color(0xFF1C2A47); // primary och fon (tungi)

  // ==================== YORUG' REJIM ====================
  static const cF5F7FB = Color(0xFFF5F7FB); // och kulrang yuza
  static const cE5E7EB = Color(0xFFE5E7EB); // chegara / divider
  static const cF3F4F6 = Color(0xFFF3F4F6); // ikkinchi darajali yuza
  static const c111827 = Color(0xFF111827); // asosiy matn
  static const c0F1729 = Color(0xFF0F1729); // dialog va toast soyasi
  static const c6B7280 = Color(0xFF6B7280); // ikkinchi darajali matn
  static const c9CA3AF = Color(0xFF9CA3AF); // hint / o'chiq ikonka

  // ==================== TUNGI REJIM ====================
  static const c0B1220 = Color(0xFF0B1220); // scaffold foni
  static const c151E2E = Color(0xFF151E2E); // yuza (card, appbar)
  static const c1E293B = Color(0xFF1E293B); // ikkinchi darajali yuza
  static const c263247 = Color(0xFF263247); // chegara / divider
  static const cF1F5F9 = Color(0xFFF1F5F9); // AppBar foni (yorug') / asosiy matn (tungi)
  static const c94A3B8 = Color(0xFF94A3B8); // ikkinchi darajali matn
  static const c64748B = Color(0xFF64748B); // hint (tungi)

  // ==================== TUNGI REJIM (Usta dizayni) ====================
  static const c0A0F1C = Color(0xFF0A0F1C); // scaffold foni
  static const c121A2B = Color(0xFF121A2B); // AppBar foni
  static const c1A2436 = Color(0xFF1A2436); // yuza (card, bottom bar, sheet)
  static const c253149 = Color(0xFF253149); // ikkinchi darajali yuza
  static const c334360 = Color(0xFF334360); // chegara / divider
  static const c1E3563 = Color(0xFF1E3563); // primary och fon

  // ==================== BOSH SAHIFA GRADIENTI ====================
  static const cC9DCFA = Color(0xFFC9DCFA); // yorug' — yuqori
  static const cE8F0FD = Color(0xFFE8F0FD); // yorug' — o'rta
  static const cF5F8FE = Color(0xFFF5F8FE); // yorug' — past
  static const c171F33 = Color(0xFF171F33); // toast foni
  static const cCCD6E5 = Color(0xFFCCD6E5); // toast matni
  static const c15305F = Color(0xFF15305F); // tungi — yuqori
  static const c0F1C36 = Color(0xFF0F1C36); // tungi — o'rta
  static const c1F3B8A = Color(0xFF1F3B8A); // bosh sahifa soyalari
  static const c113399 = Color(0xFF113399); // "Biz haqimizda" hero gradienti oxiri

  // ==================== HOLATLAR ====================
  static const c16A34A = Color(0xFF16A34A); // success
  static const c22C55E = Color(0xFF22C55E); // success (tungi)
  static const cDC2626 = Color(0xFFDC2626); // danger
  static const cF87171 = Color(0xFFF87171); // danger (tungi)
  static const cF59E0B = Color(0xFFF59E0B); // warning
  static const cD97706 = Color(0xFFD97706); // warning (to'q, gradient)
  static const cFBBF24 = Color(0xFFFBBF24); // warning (tungi)
  static const cEF4444 = Color(0xFFEF4444); // favorite (yurak)

  // ==================== QOPLAMALAR ====================
  static const cCC0B1F4D = Color(0xCC0B1F4D); // rasm ustidagi to'q qoplama

  // ==================== BOSH SAHIFA (E2) ====================
  static const c4ADE80 = Color(0xFF4ADE80); // onlayn nuqta
  static const c334155 = Color(0xFF334155); // oflayn karta gradienti
  static const cCBD5E1 = Color(0xFFCBD5E1); // oflayn nuqta
  static const c8B5CF6 = Color(0xFF8B5CF6); // "Daromad" tezkor amali
  static const cFB923C = Color(0xFFFB923C); // mijoz avatari
  static const cEEF3FA = Color(0xFFEEF3FA); // bosh sahifa foni
  static const cCFE0FF = Color(0xFFCFE0FF); // sarlavha nuri
  static const c1E3A8A = Color(0xFF1E3A8A); // sarlavha nuri (tungi)
  static const c0EA5E9 = Color(0xFF0EA5E9); // dezinfeksiya rangi
}
