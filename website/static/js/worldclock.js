/**
 * WorldTime - World Clock JavaScript
 * Temporal API対応版（Chrome 144+, Firefox）
 */

let locationsData = [];
let userCities = [];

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
    console.log('Temporal API available:', hasTemporalAPI());
    await loadLocationsData();
    loadUserCities();
    renderClocks();
    updateAllClocks();
    setInterval(updateAllClocks, 1000);
    setupEventListeners();
});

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

// メイン画面の時計をレンダリング
function renderClocks() {
    const container = document.getElementById('clock-list');
    if (!container) return;

    const baseCity = userCities[0];

    container.innerHTML = userCities.map((city, index) => `
        <a href="/WorldTime/Location/${city.timezone}" class="clock-card" data-timezone="${city.timezone}" data-index="${index}" data-base="${baseCity?.timezone || ''}">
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
    document.getElementById('show-add-page')?.addEventListener('click', showAddPage);
    document.getElementById('show-edit-page')?.addEventListener('click', showEditPage);
    document.getElementById('back-from-add')?.addEventListener('click', showMainPage);
    document.getElementById('back-from-edit')?.addEventListener('click', showMainPage);

    document.getElementById('add-search')?.addEventListener('input', (e) => {
        renderAddList(e.target.value);
    });

    document.getElementById('add-list')?.addEventListener('click', (e) => {
        const item = e.target.closest('.add-item');
        if (item) {
            addCity(item.dataset.timezone, item.dataset.name);
            renderAddList(document.getElementById('add-search')?.value || '');
        }
    });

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
        item.addEventListener('dragstart', () => {
            draggedItem = item;
            item.classList.add('dragging');
        });

        item.addEventListener('dragend', () => {
            item.classList.remove('dragging');
            draggedItem = null;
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

function addCity(timezone, name) {
    if (userCities.some(c => c.timezone === timezone)) {
        return;
    }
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
    const tzInfo = getTimezoneInfo(timezone);
    if (!tzInfo) return;

    const now = new Date();
    const utcMs = now.getTime() + now.getTimezoneOffset() * 60000;
    const localTime = new Date(utcMs + tzInfo.offsetMs);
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
            const weekdays = ['日', '月', '火', '水', '木', '金', '土'];
            const month = localTime.getUTCMonth() + 1;
            const day = localTime.getUTCDate();
            const wd = weekdays[localTime.getUTCDay()];
            timeDiffEl.textContent = `${month}月${day}日(${wd})`;
        } else {
            const baseTzInfo = getTimezoneInfo(baseTimezone);
            if (baseTzInfo) {
                const diffMs = tzInfo.offsetMs - baseTzInfo.offsetMs;
                const diffHours = diffMs / (1000 * 60 * 60);

                const baseUtcMs = now.getTime() + now.getTimezoneOffset() * 60000;
                const baseTime = new Date(baseUtcMs + baseTzInfo.offsetMs);
                const dayDiff = localTime.getUTCDate() - baseTime.getUTCDate();

                let dayText = '';
                if (dayDiff === 1) dayText = '翌日 ';
                else if (dayDiff === -1) dayText = '前日 ';
                else if (dayDiff !== 0) dayText = `${dayDiff > 0 ? '+' : ''}${dayDiff}日 `;

                const sign = diffHours >= 0 ? '+' : '';
                const diffMinutes = Math.round((diffMs % (1000 * 60 * 60)) / (1000 * 60));
                const diffText = diffMinutes === 0
                    ? `${sign}${Math.round(diffHours)}時間`
                    : `${sign}${Math.floor(diffHours)}時間${Math.abs(diffMinutes)}分`;
                timeDiffEl.textContent = dayText + diffText;
            }
        }
    }

    // タイムゾーン情報（左下）
    const tzInfoEl = card.querySelector('.tz-info');
    if (tzInfoEl) {
        let text = tzInfo.abbreviation;
        if (text && !text.startsWith('GMT') && !text.startsWith('UTC')) {
            text += ' ' + tzInfo.offsetString;
        } else {
            text = tzInfo.offsetString;
        }
        tzInfoEl.textContent = text;
    }
}

// ハッシュによるページ切り替え
window.addEventListener('hashchange', () => {
    const hash = window.location.hash;
    if (hash === '#add') showAddPage();
    else if (hash === '#edit') showEditPage();
    else showMainPage();
});

if (window.location.hash === '#add') showAddPage();
else if (window.location.hash === '#edit') showEditPage();
