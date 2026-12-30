# 都市ページのリンクをアプリで開く設定

time-j.net の都市ページのリンクを、アプリ（`net.timej.worldtime`）で開くための設定です。
Android は App Links、iOS は Universal Links を使います。

## 対象

| 項目 | 値 |
|---|---|
| ホスト | `time-j.net`、`www.time-j.net`、`app.time-j.net` |
| パス | `/WorldTime/Location/<ID>`、`/WorldTime/Place/<ID>`（旧サイトの形） |
| ID | `Asia/Tokyo`、`America/Indiana/Knox` など |

- アプリにある都市は、都市の詳細画面を開きます。
- アプリに無い都市（`America/Nipigon` など）は、`https://time-j.net/WorldTime/Location/<ID>` をアプリの中の WebView で開きます。外部のブラウザーや Custom Tabs で開くと、リンクがアプリに戻って無限に繰り返します。
- `app.time-j.net` は、都市ページに置く「アプリで開く」ボタンの行き先です。同じドメインの中のリンクは、普通はブラウザーのまま開くためです。

ホストやパスを変えるときは、次のすべてを合わせます。

- `lib/core/services/deep_link_service.dart`
- `android/app/src/main/AndroidManifest.xml`
- `ios/Runner/Runner.entitlements`（ホストだけ）
- サイトに置く下の 2 つのファイル

## サイトに置くファイル

3 つのホストすべてに、同じものを置きます。Android 11 以前では、1 つのホストでも確認できないと、どのホストのリンクもアプリで開きません。

どちらも https、ステータス 200、`Content-Type: application/json` で、転送せずに返します。

### `/.well-known/assetlinks.json`（Android）

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "net.timej.worldtime",
      "sha256_cert_fingerprints": ["7A:26:AA:9D:89:73:F6:D7:62:60:12:BD:81:3C:EA:3E:63:BC:8F:EE:AD:B6:98:D0:65:CA:B5:87:79:FB:33:00"]
    }
  }
]
```

指紋は、Google Play Console のアプリ署名のページにある「アプリ署名鍵の証明書」の SHA-256 です。アップロード鍵のものではありません（上の値は 2026-12-30 に確認）。32 バイト（16 進 2 桁が 32 組）あります。

パスは書きません。Android では `AndroidManifest.xml` の `pathPrefix` で絞ります。

### `/.well-known/apple-app-site-association`（iOS、拡張子なし）

```json
{
  "applinks": {
    "details": [
      {
        "appIDs": ["RLBR69HS9S.net.timej.worldtime"],
        "components": [
          { "/": "/WorldTime/Location/*" },
          { "/": "/WorldTime/Place/*" }
        ]
      }
    ]
  }
}
```

## 公開の順番

1. `app.time-j.net` の DNS とサイトを用意する
2. 2 つのファイルを 3 つのホストに置く
3. アプリの新しい版を公開する
4. 実機で確かめる

2 は、3 の直前にします。1.1.0 以前のアプリは都市の画面を開けず、Android では全ページのリンクを受け取ります。

## 確かめ方（Android）

ドメインの確認の状態を見ます。`verified` なら成功です。

```bash
adb shell pm get-app-links net.timej.worldtime
```

リンクを開いてみます。

```bash
adb shell am start -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d https://time-j.net/WorldTime/Location/Asia/Tokyo
```

## iOS で確かめること

Safari で `time-j.net` のページから `app.time-j.net` のリンクを押したとき、アプリが開くかを実機で確かめます。サブドメインが別のドメインとして扱われるかは、Apple の文書に書かれていません。
