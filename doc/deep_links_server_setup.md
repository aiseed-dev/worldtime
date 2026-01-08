# ディープリンク サーバー設定ガイド

このドキュメントでは、Android App LinksおよびiOS Universal Linksに必要なサーバー側の設定を説明します。

## 必要なファイル

| プラットフォーム | ファイルパス | 
|------------------|--------------|
| Android | `https://time-j.net/.well-known/assetlinks.json` |
| iOS | `https://time-j.net/.well-known/apple-app-site-association` |

---

## 1. Android App Links (`assetlinks.json`)

### ファイル: `/.well-known/assetlinks.json`

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "net.timej.worldtime",
      "sha256_cert_fingerprints": [
        "YOUR_RELEASE_KEY_SHA256_FINGERPRINT"
      ]
    }
  }
]
```

### SHA256フィンガープリントの取得方法

**Google Play App Signingを使用している場合:**
1. Google Play Console → アプリを選択
2. 設定 → アプリの署名
3. 「アプリ署名キー証明書」のSHA-256をコピー

**ローカルキーストアの場合:**
```bash
keytool -list -v -keystore your-release-key.keystore -alias your-alias
```

### Android 15 Dynamic App Links (オプション)

Android 15以降では、`dynamic_app_link_components`を追加して動的にリンク動作を制御できます：

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "net.timej.worldtime",
      "sha256_cert_fingerprints": ["YOUR_SHA256_FINGERPRINT"]
    },
    "dynamic_app_link_components": [
      {
        "comment": "タイムゾーンページはアプリで開く",
        "path_advanced": {
          "paths": ["/timezone/*", "/city/*"]
        }
      },
      {
        "comment": "静的ページはブラウザで開く",
        "exclude": true,
        "path_advanced": {
          "paths": ["/app/privacy.html", "/app/support.html"]
        }
      }
    ]
  }
]
```

---

## 2. iOS Universal Links (`apple-app-site-association`)

### ファイル: `/.well-known/apple-app-site-association`

**注意**: このファイルはJSON形式ですが、`.json`拡張子を付けません。

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "TEAM_ID.net.timej.worldtime",
        "paths": ["*"]
      }
    ]
  }
}
```

### より詳細なパス指定

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "TEAM_ID.net.timej.worldtime",
        "paths": [
          "/timezone/*",
          "/city/*",
          "NOT /app/privacy.html",
          "NOT /app/support.html"
        ]
      }
    ]
  }
}
```

### TEAM_IDの確認方法

1. Apple Developer Portalにログイン
2. Certificates, Identifiers & Profiles → Identifiers
3. App IDを選択
4. Prefix（Team ID）をコピー

---

## 3. サーバー設定

### Content-Type

両ファイルとも `application/json` で配信してください。

### Nginx設定例

```nginx
location /.well-known/assetlinks.json {
    default_type application/json;
}

location /.well-known/apple-app-site-association {
    default_type application/json;
}
```

### Apache設定例 (`.htaccess`)

```apache
<Files "assetlinks.json">
    Header set Content-Type "application/json"
</Files>

<Files "apple-app-site-association">
    Header set Content-Type "application/json"
</Files>
```

---

## 4. 検証方法

### Android

```bash
# App Linksの検証状態を確認
adb shell pm get-app-links net.timej.worldtime

# Digital Asset Links検証ツール
# https://developers.google.com/digital-asset-links/tools/generator
```

### iOS

```bash
# Apple App Site Association検証ツール
# https://search.developer.apple.com/appsearch-validation-tool/
```

---

## 5. チェックリスト

- [ ] `assetlinks.json`を`/.well-known/`に配置
- [ ] `apple-app-site-association`を`/.well-known/`に配置
- [ ] SHA256フィンガープリントを正しく設定
- [ ] TEAM_IDを正しく設定
- [ ] HTTPSでアクセス可能なことを確認
- [ ] Content-Typeが`application/json`であることを確認
- [ ] 検証ツールで確認
