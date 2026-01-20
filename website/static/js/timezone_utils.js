/**
 * timezone_utils.js
 * タイムゾーンユーティリティ - Temporal API対応版
 * Chrome 144+, Firefox等のTemporal API対応ブラウザで動作
 * 
 * Temporal APIが利用できる場合、transitionデータ不要
 */

/**
 * タイムゾーン情報
 * @typedef {Object} TimezoneInfo
 * @property {number} offsetMs - UTCオフセット（ミリ秒）
 * @property {number} offsetMinutes - UTCオフセット（分）
 * @property {string} offsetString - オフセット文字列（例: "UTC+9"）
 * @property {string} abbreviation - 略称（例: "JST"）- Temporal未サポートの場合は空
 */

/**
 * Temporal APIが利用可能かチェック
 * @returns {boolean}
 */
function hasTemporalAPI() {
    return typeof Temporal !== 'undefined' && Temporal.ZonedDateTime;
}

/**
 * タイムゾーン情報を取得
 * @param {string} timezone - タイムゾーンID（例: "Asia/Tokyo"）
 * @param {Date} [at] - 時刻（省略時は現在）
 * @returns {TimezoneInfo|null}
 */
function getTimezoneInfo(timezone, at) {
    try {
        if (hasTemporalAPI()) {
            return getTimezoneInfoTemporal(timezone, at);
        } else {
            return getTimezoneInfoIntl(timezone, at);
        }
    } catch (e) {
        console.error('getTimezoneInfo error:', e);
        return null;
    }
}

/**
 * Temporal API使用版
 */
function getTimezoneInfoTemporal(timezone, at) {
    const instant = at
        ? Temporal.Instant.fromEpochMilliseconds(at.getTime())
        : Temporal.Now.instant();

    const zdt = instant.toZonedDateTimeISO(timezone);
    const offsetNs = zdt.offsetNanoseconds;
    const offsetMs = Math.floor(offsetNs / 1_000_000);

    return {
        offsetMs,
        offsetMinutes: offsetMs / (1000 * 60),
        offsetString: formatOffset(offsetMs),
        // Temporal APIは略称を直接提供しないので、
        // Intl.DateTimeFormatを併用
        abbreviation: getAbbreviationIntl(timezone, at),
    };
}

/**
 * Intl.DateTimeFormat使用版（Temporal非対応ブラウザ用）
 */
function getTimezoneInfoIntl(timezone, at) {
    const date = at || new Date();

    // オフセットを計算
    const formatter = new Intl.DateTimeFormat('en-US', {
        timeZone: timezone,
        timeZoneName: 'longOffset',
    });
    const parts = formatter.formatToParts(date);
    const tzPart = parts.find(p => p.type === 'timeZoneName');
    const offsetStr = tzPart ? tzPart.value : 'GMT';

    // "GMT+9:00" や "GMT-05:00" をパース
    const offsetMs = parseOffsetString(offsetStr);

    return {
        offsetMs,
        offsetMinutes: offsetMs / (1000 * 60),
        offsetString: formatOffset(offsetMs),
        abbreviation: getAbbreviationIntl(timezone, date),
    };
}

/**
 * タイムゾーン略称を取得（Intl使用）
 */
function getAbbreviationIntl(timezone, at) {
    try {
        const date = at || new Date();
        const formatter = new Intl.DateTimeFormat('en-US', {
            timeZone: timezone,
            timeZoneName: 'short',
        });
        const parts = formatter.formatToParts(date);
        const tzPart = parts.find(p => p.type === 'timeZoneName');
        return tzPart ? tzPart.value : '';
    } catch (e) {
        return '';
    }
}

/**
 * オフセット文字列をミリ秒に変換
 * @param {string} str - "GMT+9:00" 形式
 * @returns {number}
 */
function parseOffsetString(str) {
    const match = str.match(/GMT([+-])(\d{1,2}):?(\d{2})?/);
    if (!match) return 0;

    const sign = match[1] === '+' ? 1 : -1;
    const hours = parseInt(match[2], 10);
    const minutes = match[3] ? parseInt(match[3], 10) : 0;

    return sign * (hours * 60 + minutes) * 60 * 1000;
}

/**
 * オフセット（ミリ秒）を文字列に変換
 * @param {number} offsetMs
 * @returns {string}
 */
function formatOffset(offsetMs) {
    if (offsetMs === 0) return 'UTC±0';

    const sign = offsetMs > 0 ? '+' : '-';
    const absMinutes = Math.abs(offsetMs) / (1000 * 60);
    const hours = Math.floor(absMinutes / 60);
    const minutes = Math.floor(absMinutes % 60);

    return minutes === 0
        ? `UTC${sign}${hours}`
        : `UTC${sign}${hours}:${String(minutes).padStart(2, '0')}`;
}

/**
 * 指定タイムゾーンの現在時刻を取得
 * @param {string} timezone
 * @returns {Date}
 */
function getCurrentTimeInTimezone(timezone) {
    const now = new Date();
    const info = getTimezoneInfo(timezone, now);
    if (!info) return now;

    // UTC時刻にオフセットを加算
    const utcMs = now.getTime() + now.getTimezoneOffset() * 60 * 1000;
    return new Date(utcMs + info.offsetMs);
}

/**
 * 2つのタイムゾーン間の時差を取得（ミリ秒）
 * @param {string} timezone1
 * @param {string} timezone2
 * @param {Date} [at]
 * @returns {number|null}
 */
function getTimeDifferenceMs(timezone1, timezone2, at) {
    const info1 = getTimezoneInfo(timezone1, at);
    const info2 = getTimezoneInfo(timezone2, at);
    if (!info1 || !info2) return null;
    return info1.offsetMs - info2.offsetMs;
}

/**
 * 時差の表示文字列を取得
 * @param {string} timezone1
 * @param {string} location1Name
 * @param {string} timezone2
 * @param {string} location2Name
 * @returns {string|null}
 */
function getTimeDifferenceText(timezone1, location1Name, timezone2, location2Name) {
    const diffMs = getTimeDifferenceMs(timezone1, timezone2);
    if (diffMs === null || diffMs === 0) return null;

    const isAhead = diffMs > 0;
    const absMs = Math.abs(diffMs);
    const hours = Math.floor(absMs / (1000 * 60 * 60));
    const minutes = Math.floor((absMs % (1000 * 60 * 60)) / (1000 * 60));

    let timeDiff;
    if (hours > 0 && minutes > 0) {
        timeDiff = `${hours}時間${minutes}分`;
    } else if (hours > 0) {
        timeDiff = `${hours}時間`;
    } else {
        timeDiff = `${minutes}分`;
    }

    return `${location2Name}の方が${location1Name}より${timeDiff}${isAhead ? '進んで' : '遅れて'}います`;
}

/**
 * 日差テキスト
 * @param {number} dayDiff
 * @returns {string}
 */
function getDayDiffText(dayDiff) {
    switch (dayDiff) {
        case 0: return '今日';
        case -1: return '昨日';
        case 1: return '明日';
        default: return `${dayDiff}日差`;
    }
}

// エクスポート（モジュール使用時）
if (typeof module !== 'undefined' && module.exports) {
    module.exports = {
        hasTemporalAPI,
        getTimezoneInfo,
        formatOffset,
        getCurrentTimeInTimezone,
        getTimeDifferenceMs,
        getTimeDifferenceText,
        getDayDiffText,
    };
}
