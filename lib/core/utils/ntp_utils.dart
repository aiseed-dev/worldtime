import 'package:ntp/ntp.dart';

/// NTPチェック結果
class NtpCheckResult {
  final bool success;
  final int offsetMs; // デバイス時刻のずれ（正: 遅れ、負: 進み）
  final int rttMs; // 往復遅延時間（Round Trip Time）
  final DateTime? ntpTime;
  final DateTime? deviceTime;
  final String? errorMessage;
  final String serverUsed;

  NtpCheckResult({
    required this.success,
    required this.offsetMs,
    required this.rttMs,
    this.ntpTime,
    this.deviceTime,
    this.errorMessage,
    required this.serverUsed,
  });

  /// 差分を人間が読める形式に
  String get offsetText {
    if (!success) return errorMessage ?? 'エラー';

    final absMs = offsetMs.abs();

    if (absMs < 100) {
      return '正確です（誤差 ${absMs}ms）';
    } else if (absMs < 1000) {
      return '${offsetMs > 0 ? '遅れています' : '進んでいます'}: ${absMs}ms';
    } else {
      final seconds = (absMs / 1000).toStringAsFixed(1);
      return '${offsetMs > 0 ? '遅れています' : '進んでいます'}: $seconds秒';
    }
  }
}

/// NTPサーバーから時刻を取得し、精度をチェック
Future<NtpCheckResult> checkTimeAccuracy({
  required String timezone,
  int maxRetries = 3,
  int maxAcceptableRttMs = 300,
}) async {
  // タイムゾーンに応じてNTPサーバーを選択
  final servers = _getServersForTimezone(timezone);

  // RTTが大きいものの応答は得られた結果（ベストエフォート用に保持）
  NtpCheckResult? bestResult;

  for (int retry = 0; retry < maxRetries; retry++) {
    for (final server in servers) {
      try {
        final result = await _checkWithServer(server);

        // RTTが許容範囲内なら結果を返す
        if (result.success && result.rttMs <= maxAcceptableRttMs) {
          return result;
        }

        // 応答自体はあったので、最もRTTの小さい結果を記録しておく
        if (result.success &&
            (bestResult == null || result.rttMs < bestResult.rttMs)) {
          bestResult = result;
        }

        // RTTが大きい場合は次のサーバーまたはリトライ
        if (retry < maxRetries - 1) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      } catch (e) {
        // エラーの場合は次のサーバーを試す
        continue;
      }
    }
  }

  // 高精度な結果は得られなかったが応答はあった場合、ベストエフォートで返す
  // （回線が遅いだけで「接続できない」と誤報しない）
  if (bestResult != null) {
    return bestResult;
  }

  // すべて失敗した場合
  return NtpCheckResult(
    success: false,
    offsetMs: 0,
    rttMs: 0,
    errorMessage: 'NTPサーバーに接続できませんでした\n（$maxRetries回リトライしました）',
    serverUsed: '',
  );
}

/// 指定されたサーバーでNTPチェックを実行
Future<NtpCheckResult> _checkWithServer(String server) async {
  final startTime = DateTime.now();

  // NTP時刻を取得
  final ntpTime = await NTP.now(lookUpAddress: server);

  final endTime = DateTime.now();
  final deviceTime = DateTime.now();

  // RTT（往復遅延時間）を計算
  final rttMs = endTime.difference(startTime).inMilliseconds;

  // オフセットを計算（RTTの半分を考慮）
  final rawOffset = deviceTime.difference(ntpTime).inMilliseconds;
  final adjustedOffset = rawOffset - (rttMs ~/ 2);

  return NtpCheckResult(
    success: true,
    offsetMs: adjustedOffset,
    rttMs: rttMs,
    ntpTime: ntpTime,
    deviceTime: deviceTime,
    serverUsed: server,
  );
}

/// タイムゾーンに応じたNTPサーバーリストを返す
List<String> _getServersForTimezone(String timezone) {
  if (timezone == 'Asia/Tokyo') {
    return [
      'ntp.nict.jp',  // 日本の公式NTPサーバー（NICT）
      'time.google.com',
      'pool.ntp.org',
    ];
  }

  // その他のタイムゾーンではグローバルサーバーを使用
  return [
    'time.google.com',
    'pool.ntp.org',
    'time.cloudflare.com',
  ];
}