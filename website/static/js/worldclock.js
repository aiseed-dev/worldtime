/**
 * WorldTime - World Clock JavaScript
 * 一覧から追加 + 編集画面（並べ替え・削除）
 */

let timezoneData = {};
let locationsData = [];
let userCities = [];
let editMode = false;

// デフォルト都市リスト
const DEFAULT_CITIES = [
    { name: '東京', timezone: 'Asia/Tokyo' },
    { name: 'シンガポール', timezone: 'Asia/Singapore' },
    { name: 'パリ', timezone: 'Europe/Paris' },
    { name: 'ロンドン', timezone: 'Europe/London' },
    { name: 'ニューヨーク', timezone: 'America/New_York' },
    { name: 'ロサンゼルス', timezone: 'America/Los_Angeles' },
    { name: 'ホノルル', timezone: 'Pacific/Honolulu' }
];

document.addEventListener('DOMContentLoaded', async () => {
    await Promise.all([loadTimezoneData(), loadLocationsData()]);
    loadUserCities();
    renderClocks();
    updateAllClocks();
    setInterval(updateAllClocks, 1000);
    setupEventListeners();
});

async function loadTimezoneData() {
    // ユーザーの都市リストに基づいて個別ファイルを読み込み
    const cities = loadUserCitiesSync();
    await loadTimezonesForCities(cities.map(c => c.timezone));
}

// 同期的にuserCitiesを読み込む（ローカルストレージから）
function loadUserCitiesSync() {
    const saved = localStorage.getItem('worldtime_cities');
    if (saved) {
        try {
            return JSON.parse(saved);
        } catch (e) {
            return [...DEFAULT_CITIES];
        }
    }
    return [...DEFAULT_CITIES];
}

// 指定されたタイムゾーンのデータを読み込み
async function loadTimezonesForCities(timezones) {
    const uniqueTimezones = [...new Set(timezones)];
    const fetches = uniqueTimezones
        .filter(tz => !timezoneData[tz])  // 未読み込みのみ
        .map(async tz => {
            try {
                const safeName = tz.replace('/', '_');
                const response = await fetch(`/static/data/tz/${safeName}.json`);
                if (response.ok) {
                    timezoneData[tz] = await response.json();
                }
            } catch (error) {
                console.error(`タイムゾーン ${tz} の読み込みに失敗:`, error);
            }
        });
    await Promise.all(fetches);
}

async function loadLocationsData() {
    try {
        const response = await fetch('/static/data/locations.json');
        locationsData = await response.json();
    } catch (error) {
        console.error('都市データの読み込みに失敗:', error);
    }
}

function loadUserCities() {
    const saved = localStorage.getItem('worldtime_cities');
    if (saved) {
        try {
            userCities = JSON.parse(saved);
        } catch (e) {
            userCities = [...DEFAULT_CITIES];
        }
    } else {
        userCities = [...DEFAULT_CITIES];
    }
}

function saveUserCities() {
    localStorage.setItem('worldtime_cities', JSON.stringify(userCities));
}

// メイン画面の時計をレンダリング（Flutter互換デザイン）
function renderClocks() {
    const container = document.getElementById('clock-list');
    if (!container) return;

    const baseCity = userCities[0];

    container.innerHTML = userCities.map((city, index) => `
        <a href="/WorldTime/Place/${city.timezone}" class="clock-card" data-timezone="${city.timezone}" data-index="${index}" data-base="${baseCity?.timezone || ''}">
            <div class="clock-left">
                <span class="time-diff"></span>
                <span class="city-name">${city.name}</span>
                <span class="tz-info"></span>
            </div>
            <div class="clock-right">
                <span class="digital-time">--:--</span>
            </div>
        </a>
    `).join('');

    updateAllClocks();
}

// 編集画面をレンダリング
function renderEditList() {
    const container = document.getElementById('edit-list');
    if (!container) return;

    container.innerHTML = userCities.map((city, index) => `
        <div class="edit-item" data-index="${index}" draggable="true">
            <span class="drag-handle">☰</span>
            <span class="edit-city-name">${city.name}</span>
            <button class="btn-delete-item" data-index="${index}">削除</button>
        </div>
    `).join('');

    setupDragAndDrop();
}

// 追加画面の都市リストをレンダリング
function renderAddList(filter = '') {
    const container = document.getElementById('add-list');
    if (!container) return;

    let cities = locationsData;

    if (filter) {
        const lowerFilter = filter.toLowerCase();
        cities = locationsData.filter(loc =>
            loc.name.includes(filter) ||
            loc.name_en.toLowerCase().includes(lowerFilter) ||
            loc.country_name.includes(filter)
        );
    }

    // 既に追加済みの都市を除外
    const addedTimezones = new Set(userCities.map(c => c.timezone));
    cities = cities.filter(loc => !addedTimezones.has(loc.id));

    container.innerHTML = cities.slice(0, 50).map(loc => `
        <div class="add-item" data-timezone="${loc.id}" data-name="${loc.name}">
            <span class="add-city-name">${loc.name}</span>
            <span class="add-country">${loc.country_name}</span>
        </div>
    `).join('');
}

function setupEventListeners() {
    // 追加ボタン
    document.getElementById('show-add-page')?.addEventListener('click', showAddPage);

    // 編集ボタン
    document.getElementById('show-edit-page')?.addEventListener('click', showEditPage);

    // 戻るボタン
    document.getElementById('back-from-add')?.addEventListener('click', showMainPage);
    document.getElementById('back-from-edit')?.addEventListener('click', showMainPage);

    // 追加画面の検索
    document.getElementById('add-search')?.addEventListener('input', (e) => {
        renderAddList(e.target.value);
    });

    // 追加画面の都市クリック
    document.getElementById('add-list')?.addEventListener('click', (e) => {
        const item = e.target.closest('.add-item');
        if (item) {
            addCity(item.dataset.timezone, item.dataset.name);
            renderAddList(document.getElementById('add-search')?.value || '');
        }
    });

    // 編集画面の削除ボタン
    document.getElementById('edit-list')?.addEventListener('click', (e) => {
        if (e.target.classList.contains('btn-delete-item')) {
            const index = parseInt(e.target.dataset.index);
            removeCity(index);
            renderEditList();
        }
    });
}

function setupDragAndDrop() {
    const items = document.querySelectorAll('.edit-item');
    let draggedItem = null;

    items.forEach(item => {
        item.addEventListener('dragstart', (e) => {
            draggedItem = item;
            item.classList.add('dragging');
        });

        item.addEventListener('dragend', () => {
            item.classList.remove('dragging');
            draggedItem = null;
            // 順序を保存
            saveOrderFromDOM();
        });

        item.addEventListener('dragover', (e) => {
            e.preventDefault();
            if (draggedItem && draggedItem !== item) {
                const rect = item.getBoundingClientRect();
                const midY = rect.top + rect.height / 2;
                if (e.clientY < midY) {
                    item.parentNode.insertBefore(draggedItem, item);
                } else {
                    item.parentNode.insertBefore(draggedItem, item.nextSibling);
                }
            }
        });
    });
}

function saveOrderFromDOM() {
    const items = document.querySelectorAll('.edit-item');
    const newOrder = [];
    items.forEach(item => {
        const index = parseInt(item.dataset.index);
        newOrder.push(userCities[index]);
    });
    userCities = newOrder;

    // インデックスを更新
    document.querySelectorAll('.edit-item').forEach((item, i) => {
        item.dataset.index = i;
        item.querySelector('.btn-delete-item').dataset.index = i;
    });

    saveUserCities();
}

// ページ切り替え
function showMainPage() {
    document.getElementById('main-page').style.display = 'block';
    document.getElementById('add-page').style.display = 'none';
    document.getElementById('edit-page').style.display = 'none';
    renderClocks();
    window.location.hash = '';
}

function showAddPage() {
    document.getElementById('main-page').style.display = 'none';
    document.getElementById('add-page').style.display = 'block';
    document.getElementById('edit-page').style.display = 'none';
    document.getElementById('add-search').value = '';
    renderAddList();
    window.location.hash = 'add';
}

function showEditPage() {
    document.getElementById('main-page').style.display = 'none';
    document.getElementById('add-page').style.display = 'none';
    document.getElementById('edit-page').style.display = 'block';
    renderEditList();
    window.location.hash = 'edit';
}

async function addCity(timezone, name) {
    if (userCities.some(c => c.timezone === timezone)) {
        return;
    }
    // 新しい都市のタイムゾーンデータを読み込み
    await loadTimezonesForCities([timezone]);
    userCities.push({ name, timezone });
    saveUserCities();
}

function removeCity(index) {
    if (userCities.length <= 1) {
        alert('最低1つの都市が必要です');
        return;
    }
    userCities.splice(index, 1);
    saveUserCities();
}

function updateAllClocks() {
    document.querySelectorAll('.clock-card').forEach(card => {
        const timezone = card.dataset.timezone;
        if (timezone) updateClock(card, timezone);
    });
}

function updateClock(card, timezone) {
    const now = Date.now();
    const tzInfo = getTimezoneInfo(timezone, now);
    if (!tzInfo) return;

    const localTime = new Date(now + tzInfo.offset * 1000);
    const baseTimezone = card.dataset.base;

    // デジタル時計（右側）
    const digitalTimeEl = card.querySelector('.digital-time');
    if (digitalTimeEl) {
        const h = String(localTime.getUTCHours()).padStart(2, '0');
        const m = String(localTime.getUTCMinutes()).padStart(2, '0');
        digitalTimeEl.textContent = `${h}:${m}`;
    }

    // 時差表示（左上）
    const timeDiffEl = card.querySelector('.time-diff');
    if (timeDiffEl) {
        if (!baseTimezone || baseTimezone === timezone) {
            // 基準都市: 日付を表示
            const weekdays = ['日', '月', '火', '水', '木', '金', '土'];
            const month = localTime.getUTCMonth() + 1;
            const day = localTime.getUTCDate();
            const wd = weekdays[localTime.getUTCDay()];
            timeDiffEl.textContent = `${month}月${day}日(${wd})`;
        } else {
            // 時差を計算
            const baseTzInfo = getTimezoneInfo(baseTimezone, now);
            if (baseTzInfo) {
                const diffSeconds = tzInfo.offset - baseTzInfo.offset;
                const diffHours = diffSeconds / 3600;
                const baseTime = new Date(now + baseTzInfo.offset * 1000);
                const dayDiff = localTime.getUTCDate() - baseTime.getUTCDate();

                let dayText = '';
                if (dayDiff === 1) dayText = '翌日 ';
                else if (dayDiff === -1) dayText = '前日 ';
                else if (dayDiff !== 0) dayText = `${dayDiff > 0 ? '+' : ''}${dayDiff}日 `;

                const sign = diffHours >= 0 ? '+' : '';
                const diffText = diffHours % 1 === 0
                    ? `${sign}${diffHours}時間`
                    : `${sign}${Math.floor(diffHours)}時間${Math.abs(diffSeconds % 3600) / 60}分`;
                timeDiffEl.textContent = dayText + diffText;
            }
        }
    }

    // タイムゾーン情報（左下）
    const tzInfoEl = card.querySelector('.tz-info');
    if (tzInfoEl) {
        let text = formatUtcOffset(tzInfo.offset);
        if (tzInfo.dst) {
            text += ' ☀️';  // DSTアイコン
        }
        tzInfoEl.textContent = text;
    }
}

function getTimezoneInfo(timezone, timestamp) {
    const transitions = timezoneData[timezone];
    if (!transitions) return null;

    for (const t of transitions) {
        if (timestamp >= t.start && timestamp < t.end) {
            return { offset: t.offset, abbr: t.abbr, dst: t.dst };
        }
    }
    const last = transitions[transitions.length - 1];
    return { offset: last.offset, abbr: last.abbr, dst: last.dst };
}

function formatUtcOffset(sec) {
    const h = Math.floor(Math.abs(sec) / 3600);
    const m = Math.floor((Math.abs(sec) % 3600) / 60);
    const sign = sec >= 0 ? '+' : '-';
    return m === 0 ? `UTC${sign}${h}` : `UTC${sign}${h}:${String(m).padStart(2, '0')}`;
}

// ハッシュによるページ切り替え
window.addEventListener('hashchange', () => {
    const hash = window.location.hash;
    if (hash === '#add') showAddPage();
    else if (hash === '#edit') showEditPage();
    else showMainPage();
});

// 初期ハッシュチェック
if (window.location.hash === '#add') showAddPage();
else if (window.location.hash === '#edit') showEditPage();
