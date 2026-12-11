/// アプリ全体の設定値。サイト側の変更に合わせてここだけ直せば済むようにしています。
class AppConfig {
  static const siteUrl = 'https://pet-sumu.jp';
  static const apiBase = '$siteUrl/wp-json/petsumu-app/v1';
  static const privacyPolicyUrl = '$siteUrl/privacy-policy';
  static const contactUrl = '$siteUrl/contact-b';
  static const phoneNumber = '072-981-9955';
  static const lineUrl = 'https://lin.ee/Pi8lfFDF';

  /// Webの物件お問い合わせフォーム（アプリ内送信に失敗した時の逃げ道）
  static String webInquiryUrl(int fudoId) => '$siteUrl/contact/?post_id=$fudoId';

  static const perPage = 20;

  /// AdMob バナー広告ユニットID（Android用）。
  /// AdMob「ペトスム不動産」アプリの「メインバナー」ユニット（2026-12-11に実IDへ差し替え済み）。
  static const admobBannerUnitId = 'ca-app-pub-4607807373405820/7116952543';
}
