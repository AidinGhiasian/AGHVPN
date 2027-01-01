import 'package:flutter/material.dart';

/// The two interface languages. Persian is right-to-left; English is left-to-right.
enum AppLanguage {
  fa,
  en;

  Locale get locale => Locale(name);

  bool get isRtl => this == AppLanguage.fa;

  /// The font for this language: Vira (Persian, with Fira Code Latin glyphs) or Fira Code.
  String get fontFamily => this == AppLanguage.fa ? 'Vira' : 'FiraCode';

  /// The name shown in the language picker, always in that language.
  String get nativeName => this == AppLanguage.fa ? 'فارسی' : 'English';
}

/// Every string of the redesigned shell and new pages. Keys are used with [tr].
/// Strings not listed here still show their original English text.
const Map<String, Map<AppLanguage, String>> _strings = {
  'nav_dashboard': {AppLanguage.fa: 'داشبورد', AppLanguage.en: 'Dashboard'},
  'nav_servers': {AppLanguage.fa: 'سرورها', AppLanguage.en: 'Servers'},
  'nav_config': {AppLanguage.fa: 'پیکربندی', AppLanguage.en: 'Config'},
  'nav_network': {AppLanguage.fa: 'شبکه', AppLanguage.en: 'Network'},
  'nav_prefs': {AppLanguage.fa: 'تنظیمات', AppLanguage.en: 'Settings'},
  'nav_diag': {AppLanguage.fa: 'عیب‌یابی', AppLanguage.en: 'Diagnostics'},
  'nav_speed': {AppLanguage.fa: 'سرعت', AppLanguage.en: 'Speed'},
  'status_disconnected': {AppLanguage.fa: 'قطع', AppLanguage.en: 'Disconnected'},
  'status_connecting': {AppLanguage.fa: 'در حال اتصال', AppLanguage.en: 'Connecting'},
  'status_connected': {AppLanguage.fa: 'متصل', AppLanguage.en: 'Connected'},
  'status_disconnecting': {AppLanguage.fa: 'در حال قطع', AppLanguage.en: 'Disconnecting'},
  'status_error': {AppLanguage.fa: 'خطا', AppLanguage.en: 'Error'},
  'btn_connect': {AppLanguage.fa: 'اتصال', AppLanguage.en: 'Connect'},
  'btn_disconnect': {AppLanguage.fa: 'قطع اتصال', AppLanguage.en: 'Disconnect'},
  'btn_refresh': {AppLanguage.fa: 'به‌روزرسانی', AppLanguage.en: 'Refresh'},
  'btn_start_test': {AppLanguage.fa: 'شروع تست', AppLanguage.en: 'Start test'},
  'btn_run_again': {AppLanguage.fa: 'اجرای دوباره', AppLanguage.en: 'Run again'},
  'lbl_ip': {AppLanguage.fa: 'آی‌پی', AppLanguage.en: 'IP'},
  'lbl_local_ip': {AppLanguage.fa: 'آی‌پی محلی', AppLanguage.en: 'Local IP'},
  'lbl_isp': {AppLanguage.fa: 'اپراتور', AppLanguage.en: 'ISP'},
  'lbl_ping': {AppLanguage.fa: 'پینگ', AppLanguage.en: 'Ping'},
  'lbl_download': {AppLanguage.fa: 'دانلود', AppLanguage.en: 'Download'},
  'lbl_upload': {AppLanguage.fa: 'آپلود', AppLanguage.en: 'Upload'},
  'lbl_active_server': {AppLanguage.fa: 'سرور فعال', AppLanguage.en: 'Active server'},
  'lbl_mode': {AppLanguage.fa: 'حالت اتصال', AppLanguage.en: 'Connection mode'},
  'lbl_vpn_mode': {AppLanguage.fa: 'حالت VPN', AppLanguage.en: 'VPN mode'},
  'lbl_proxy_mode': {AppLanguage.fa: 'حالت پروکسی', AppLanguage.en: 'Proxy mode'},
  'lbl_language': {AppLanguage.fa: 'زبان', AppLanguage.en: 'Language'},
  'lbl_dns_mode': {AppLanguage.fa: 'حالت DNS', AppLanguage.en: 'DNS mode'},
  'lbl_ipv6': {AppLanguage.fa: 'IPv6', AppLanguage.en: 'IPv6'},
  'lbl_none': {AppLanguage.fa: 'ندارد', AppLanguage.en: 'None'},
  'lbl_unknown': {AppLanguage.fa: 'نامشخص', AppLanguage.en: 'Unknown'},
  'msg_not_connected': {AppLanguage.fa: 'متصل نیستید', AppLanguage.en: 'Not connected'},
  'msg_speed_note': {
    AppLanguage.fa:
        'تست از مسیر فعلی شبکه انجام می‌شود؛ در حالت VPN از داخل تونل. نتیجه بسته به شرایط شبکه و سرور تست متغیر است.',
    AppLanguage.en:
        'Measured over the current network path; through the tunnel in VPN mode. Results vary with network conditions and the test server.',
  },
  'msg_speed_failed': {AppLanguage.fa: 'تست سرعت انجام نشد', AppLanguage.en: 'Speed test failed'},
  'msg_ping_failed': {AppLanguage.fa: 'اندازه‌گیری پینگ انجام نشد', AppLanguage.en: 'Ping measurement failed'},
  'msg_no_server': {
    AppLanguage.fa: 'هنوز سروری تنظیم نشده است. ابتدا یک حساب Cloudflare اضافه کنید.',
    AppLanguage.en: 'No server is set up yet. Add a Cloudflare account first.',
  },
  'msg_busy': {AppLanguage.fa: 'لطفاً صبر کنید…', AppLanguage.en: 'Please wait…'},
  'title_network': {AppLanguage.fa: 'وضعیت شبکه', AppLanguage.en: 'Network status'},
  'title_speed': {AppLanguage.fa: 'تست سرعت', AppLanguage.en: 'Speed test'},
  'title_diag': {AppLanguage.fa: 'عیب‌یابی', AppLanguage.en: 'Diagnostics'},
  'title_servers': {AppLanguage.fa: 'سرورها', AppLanguage.en: 'Servers'},
  'title_config': {AppLanguage.fa: 'پیکربندی', AppLanguage.en: 'Configuration'},
  'title_prefs': {AppLanguage.fa: 'تنظیمات', AppLanguage.en: 'Preferences'},
  'lang_switched': {AppLanguage.fa: 'زبان تغییر کرد', AppLanguage.en: 'Language changed'},
};

/// Looks up [key] in the language currently shown by [context].
/// Reading the locale registers a dependency, so the widget rebuilds when the language changes.
String tr(BuildContext context, String key) {
  final code = Localizations.localeOf(context).languageCode;
  final lang = code == 'fa' ? AppLanguage.fa : AppLanguage.en;
  return _strings[key]?[lang] ?? _strings[key]?[AppLanguage.en] ?? key;
}

/// The language for a stored value, falling back to Persian (the default).
AppLanguage languageFromName(String? name) =>
    AppLanguage.values.asNameMap()[name] ?? AppLanguage.fa;
