# ペトスム不動産 ペット可物件検索（iOS・Android共通ソース）

pet-sumu.jp の物件を探せる Flutter アプリです。2026年2月の試作版をもとに、
2026年11月に作り直しました（7月の Google Play 版のソースは見つからなかったため）。

## できること
- 物件をさがす：キーワード、賃貸/売買、都道府県、賃料の上下限で絞り込み。下へスクロールで続きを読み込み
- 物件詳細：写真、賃料・間取り・面積など、周辺環境、説明文、地図アプリで場所を開く
- お気に入り：端末内だけに保存（サーバーには送らない）
- お問い合わせ：アプリ内フォームから送信。失敗したら Web の問い合わせフォームへ案内。電話・LINE ボタンもあり

## データの取り先
`https://pet-sumu.jp/wp-json/petsumu-app/v1/`（WordPress の独自 API）
- `GET /fudo`（search, page, per_page, kind, pref, min_rent, max_rent, has_geo）
- `GET /fudo/{id}`（本文 content_text 付き）
- `POST /inquiry`（アプリ内お問い合わせ）

**要確認：** `/inquiry` が受け取る項目名はサイト側プラグインのコードで決まっています。
アプリは `fudo_id`, `post_id`, `fudo_title`, `name`, `email`, `tel`, `message`, `source` を JSON で送ります。
プラグイン側の項目名が違う場合は `lib/services/fudo_api.dart` の `sendInquiry` を合わせてください。
送信に失敗しても、利用者には Web フォーム・電話・LINE が案内されます。

## ID
| | ID |
|---|---|
| Android（Google Play 既存アプリと同じ） | `jp.pet_sumu.petsumu_app` |
| iOS（`_` が使えないため `-`） | `jp.pet-sumu.petsumu-app` |

バージョンは `pubspec.yaml` の `version: 1.1.0+100`。`+` の後ろ（Android の versionCode）は
Google Play の既存版より大きい必要があります。

## ビルド
Mac が無くても Codemagic（クラウド）でビルドできます。設定は `codemagic.yaml`。
- iOS：タグ `ios-v1.1.0` を push → TestFlight へ自動アップロード
- Android：タグ `android-v1.1.0` を push → 署名済み AAB を作成（Play Console へは手動アップロード）

手元で確認する場合：
```
flutter pub get
flutter test
flutter run
```

Android のリリース署名は `android/key.properties`（Git には入れない）に
`storePassword`, `keyPassword`, `keyAlias`, `storeFile` を書くと使われます。無い場合はデバッグ署名になります。
