package main

import (
	"encoding/json"
	"fmt"
	"html/template"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"time"
)

var templates *template.Template

// Location はlocations.jsonの構造
type Location struct {
	ID            string `json:"id"`
	Name          string `json:"name"`
	CountryCode   string `json:"country_code"`
	CountryName   string `json:"country_name"`
	NameEn        string `json:"name_en"`
	CountryNameEn string `json:"country_name_en"`
}

// TimezoneAbbr は略称情報
type TimezoneAbbr struct {
	En  *string `json:"en"`
	Ja  *string `json:"ja"`
	Dst *bool   `json:"dst"`
}

// TimezoneData はタイムゾーン詳細データ
type TimezoneData struct {
	RegionEn    *string                 `json:"region_en"`
	RegionJa    *string                 `json:"region_ja"`
	Abbr        map[string]TimezoneAbbr `json:"abbr"`
	HasDst      bool                    `json:"has_dst"`
	HasTzChange bool                    `json:"has_tz_change"`
	Notes       *string                 `json:"notes"`
}

// Transition は遷移データ
type Transition struct {
	Start  int64  `json:"start"`
	End    int64  `json:"end"`
	Offset int    `json:"offset"`
	Abbr   string `json:"abbr"`
	Dst    bool   `json:"dst"`
}

var locations map[string]Location
var timezoneData map[string]TimezoneData

func main() {
	// データ読み込み
	if err := loadData(); err != nil {
		log.Fatal("データ読み込みエラー:", err)
	}

	// テンプレートを読み込み
	var err error
	templates = template.New("")

	// カスタム関数を追加
	templates = templates.Funcs(template.FuncMap{
		"formatOffset": formatOffset,
	})

	templates, err = templates.ParseFiles(
		"templates/layout.html",
		"templates/worldtime/now.html",
		"templates/worldtime/location.html",
		"templates/worldtime/location_index.html",
	)
	if err != nil {
		log.Fatal("テンプレートの読み込みに失敗:", err)
	}

	for _, t := range templates.Templates() {
		log.Printf("テンプレート登録: %s", t.Name())
	}

	// 静的ファイル
	fs := http.FileServer(http.Dir("static"))
	http.Handle("/static/", http.StripPrefix("/static/", cacheControl(fs, 86400)))

	// ルーティング
	http.HandleFunc("/", handleIndex)
	http.HandleFunc("/WorldTime/Now", handleWorldTimeNow)
	http.HandleFunc("/worldtime/now", handleWorldTimeNow)

	// 都市別ページ
	http.HandleFunc("/WorldTime/Location/", handleLocation)

	// 主要都市一覧
	http.HandleFunc("/WorldTime/LocationIndex", handleLocationIndex)

	// TODO: 他のページ
	http.HandleFunc("/WorldTime/ListOfCountries", redirectToTimeJ)

	http.HandleFunc("/WorldTime/Area/", redirectToTimeJ)
	http.HandleFunc("/WorldTime/Country/", redirectToTimeJ)
	http.HandleFunc("/WorldTime/Place/", redirectToTimeJ)

	log.Println("サーバーを起動: http://localhost:8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}

func loadData() error {
	// locations.json読み込み
	locData, err := os.ReadFile("static/data/locations.json")
	if err != nil {
		return fmt.Errorf("locations.json読み込みエラー: %w", err)
	}

	var locList []Location
	if err := json.Unmarshal(locData, &locList); err != nil {
		return fmt.Errorf("locations.jsonパースエラー: %w", err)
	}

	locations = make(map[string]Location)
	for _, loc := range locList {
		locations[loc.ID] = loc
	}
	log.Printf("ロケーション読み込み: %d件", len(locations))

	// timezones_enriched.json読み込み
	tzData, err := os.ReadFile("static/data/timezones_enriched.json")
	if err != nil {
		log.Printf("警告: timezones_enriched.json読み込みエラー: %v", err)
		timezoneData = make(map[string]TimezoneData)
		return nil
	}

	if err := json.Unmarshal(tzData, &timezoneData); err != nil {
		return fmt.Errorf("timezones_enriched.jsonパースエラー: %w", err)
	}
	log.Printf("タイムゾーンデータ読み込み: %d件", len(timezoneData))

	return nil
}

// モバイル判定
func isMobile(r *http.Request) bool {
	ua := strings.ToLower(r.Header.Get("User-Agent"))
	return strings.Contains(ua, "mobile") ||
		strings.Contains(ua, "android") ||
		strings.Contains(ua, "iphone")
}

// オフセットをフォーマット
func formatOffset(offsetSeconds int) string {
	hours := offsetSeconds / 3600
	minutes := (offsetSeconds % 3600) / 60
	if minutes == 0 {
		return fmt.Sprintf("UTC%+d", hours)
	}
	return fmt.Sprintf("UTC%+d:%02d", hours, minutes)
}

// キャッシュコントロールヘッダーを追加
func cacheControl(h http.Handler, maxAge int) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Cache-Control", fmt.Sprintf("public, max-age=%d", maxAge))
		h.ServeHTTP(w, r)
	})
}

// time-j.netへリダイレクト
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

	err := templates.ExecuteTemplate(w, filepath.Base("templates/layout.html"), data)
	if err != nil {
		log.Printf("テンプレート実行エラー: %v", err)
		http.Error(w, "Internal Server Error", http.StatusInternalServerError)
	}
}

// 都市別ページ
func handleLocation(w http.ResponseWriter, r *http.Request) {
	// パスからタイムゾーンIDを抽出: /WorldTime/Location/America/New_York -> America/New_York
	path := strings.TrimPrefix(r.URL.Path, "/WorldTime/Location/")
	if path == "" || path == "/" {
		http.NotFound(w, r)
		return
	}

	// ロケーション検索
	loc, ok := locations[path]
	if !ok {
		// タイムゾーンとしても検索
		if _, tzOk := timezoneData[path]; !tzOk {
			http.NotFound(w, r)
			return
		}
		// タイムゾーンのみ存在する場合は基本情報のみ
		loc = Location{
			ID:   path,
			Name: path,
		}
	}

	// タイムゾーンデータ取得
	tzData := timezoneData[path]

	// 現在のオフセットと略称を計算
	currentOffset := 0
	currentAbbr := ""
	now := time.Now().UTC()

	// transitionsから現在のオフセットを取得
	transitions, err := loadTransitions(path)
	if err == nil && len(transitions) > 0 {
		nowMs := now.UnixMilli()
		for _, t := range transitions {
			if nowMs >= t.Start && nowMs < t.End {
				currentOffset = t.Offset
				currentAbbr = t.Abbr
				break
			}
		}
	}

	// モバイル判定
	mobile := isMobile(r)

	data := map[string]interface{}{
		"Title":         loc.Name + "の現在時刻",
		"Description":   loc.Name + "（" + loc.CountryName + "）の現在時刻。タイムゾーン、UTC差を表示。",
		"Location":      loc,
		"TimezoneData":  tzData,
		"CurrentOffset": currentOffset,
		"CurrentAbbr":   currentAbbr,
		"OffsetString":  formatOffset(currentOffset),
		"IsMobile":      mobile,
		"Transitions":   transitions,
	}

	w.Header().Set("Cache-Control", "public, max-age=60")
	w.Header().Set("Content-Type", "text/html; charset=utf-8")

	err = templates.ExecuteTemplate(w, "location.html", data)
	if err != nil {
		log.Printf("テンプレート実行エラー: %v", err)
		http.Error(w, "Internal Server Error", http.StatusInternalServerError)
	}
}

// transitionsデータを読み込み
func loadTransitions(tzID string) ([]Transition, error) {
	path := filepath.Join("static", "data", "transitions", tzID+".json")
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}

	var result map[string][]Transition
	if err := json.Unmarshal(data, &result); err != nil {
		return nil, err
	}

	return result[tzID], nil
}

// 主要都市一覧ページ
func handleLocationIndex(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Cache-Control", "public, max-age=3600")
	w.Header().Set("Content-Type", "text/html; charset=utf-8")

	// あいうえお順でグループ化
	grouped := make(map[string][]SearchLocation)
	for _, loc := range searchLocations {
		if len(loc.Name) == 0 {
			continue
		}
		// 最初の文字を取得
		runes := []rune(loc.Name)
		initial := string(runes[0])
		grouped[initial] = append(grouped[initial], loc)
	}

	data := map[string]interface{}{
		"Title":            "世界の主要な都市の一覧",
		"Description":      "世界の主要な都市をあいうえお順に表示。都市名をクリックして現在時刻を確認できます。",
		"GroupedLocations": grouped,
	}

	err := templates.ExecuteTemplate(w, "location_index.html", data)
	if err != nil {
		log.Printf("テンプレート実行エラー: %v", err)
		http.Error(w, "Internal Server Error", http.StatusInternalServerError)
	}
}
