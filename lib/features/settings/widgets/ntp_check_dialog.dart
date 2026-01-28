import 'package:flutter/material.dart';
import 'package:worldtime/core/utils/ntp_utils.dart';

/// NTPチェック結果を表示するダイアログ
Future<void> showNtpCheckDialog(BuildContext context, String timezone) async {
  // ローディングダイアログを表示
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const Center(
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('時計の精度を確認中...'),
            ],
          ),
        ),
      ),
    ),
  );

  // NTPチェックを実行
  final result = await checkTimeAccuracy(timezone: timezone);

  // ローディングダイアログを閉じる
  if (context.mounted) {
    Navigator.of(context).pop();
  }

  // 結果ダイアログを表示
  if (context.mounted) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              result.success
                  ? (result.offsetMs.abs() < 100 ? Icons.check_circle : Icons.warning)
                  : Icons.error,
              color: result.success
                  ? (result.offsetMs.abs() < 100 ? Colors.green : Colors.orange)
                  : Colors.red,
            ),
            const SizedBox(width: 8),
            const Text('時計の精度'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              result.offsetText,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (result.success) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              _buildInfoRow('使用サーバー', result.serverUsed),
              _buildInfoRow('応答時間', '${result.rttMs}ms'),
              if (result.ntpTime != null)
                _buildInfoRow(
                  'NTP時刻',
                  '${result.ntpTime!.hour.toString().padLeft(2, '0')}:'
                      '${result.ntpTime!.minute.toString().padLeft(2, '0')}:'
                      '${result.ntpTime!.second.toString().padLeft(2, '0')}',
                ),
              if (result.deviceTime != null)
                _buildInfoRow(
                  'デバイス時刻',
                  '${result.deviceTime!.hour.toString().padLeft(2, '0')}:'
                      '${result.deviceTime!.minute.toString().padLeft(2, '0')}:'
                      '${result.deviceTime!.second.toString().padLeft(2, '0')}',
                ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('閉じる'),
          ),
        ],
      ),
    );
  }
}

Widget _buildInfoRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}