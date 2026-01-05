package main

import (
	"fmt"
	"html/template"
	"log"
	"net/http"
	"path/filepath"
)

var templates *template.Template

func main() {
	// テンプレートを読み込み
	var err error
	templates = template.New("")

	// layout.htmlを先に読み込み
	templates, err = templates.ParseFiles(
		"templates/layout.html",
		"templates/worldtime/now.html",
	)
	if err != nil {
		log.Fatal("テンプレートの読み込みに失敗:", err)
	}

	// デバッグ: 登録されたテンプレート一覧
	for _, t := range templates.Templates() {
		log.Printf("テンプレート登録: %s", t.Name())
	}

	// 静的ファイル
	fs := http.FileServer(http.Dir("static"))
	http.Handle("/static/", http.StripPrefix("/static/", cacheControl(fs, 86400)))

	// ルーティング（time-j.net互換）
	http.HandleFunc("/", handleIndex)

	// 世界の現在時刻
	http.HandleFunc("/WorldTime/Now", handleWorldTimeNow)
	http.HandleFunc("/worldtime/now", handleWorldTimeNow) // 小文字も対応

	// TODO: 今後実装するページ（現時点ではtime-j.netへリダイレクト）
	http.HandleFunc("/WorldTime/ListOfCountries", redirectToTimeJ)
	http.HandleFunc("/WorldTime/LocationIndex", redirectToTimeJ)
	http.HandleFunc("/WorldTime/Area/", redirectToTimeJ)
	http.HandleFunc("/WorldTime/Country/", redirectToTimeJ)
	http.HandleFunc("/WorldTime/Place/", redirectToTimeJ)

	log.Println("サーバーを起動: http://localhost:8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}

// キャッシュコントロールヘッダーを追加
func cacheControl(h http.Handler, maxAge int) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Cache-Control", fmt.Sprintf("public, max-age=%d", maxAge))
		h.ServeHTTP(w, r)
	})
}

// time-j.netへリダイレクト（未実装ページ用）
func redirectToTimeJ(w http.ResponseWriter, r *http.Request) {
	target := "https://time-j.net" + r.URL.Path
	http.Redirect(w, r, target, http.StatusFound)
}

// トップページ
func handleIndex(w http.ResponseWriter, r *http.Request) {
	if r.URL.Path != "/" {
		http.NotFound(w, r)
		return
	}
	http.Redirect(w, r, "/WorldTime/Now", http.StatusFound)
}

// 世界の現在時刻ページ
func handleWorldTimeNow(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Cache-Control", "public, max-age=3600")
	w.Header().Set("Content-Type", "text/html; charset=utf-8")

	data := map[string]interface{}{
		"Title":       "世界の現在時刻",
		"Description": "世界各地の現在時刻をリアルタイムで表示。東京、ニューヨーク、ロンドン、パリなど主要都市の時刻を確認できます。",
	}

	// layout.htmlをベースにレンダリング
	err := templates.ExecuteTemplate(w, filepath.Base("templates/layout.html"), data)
	if err != nil {
		log.Printf("テンプレート実行エラー: %v", err)
		http.Error(w, "Internal Server Error", http.StatusInternalServerError)
	}
}
