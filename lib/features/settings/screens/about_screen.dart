// lib/screens/about_screen.dart
import 'package:flutter/material.dart';
import 'package:worldtime/core/constants/app_version.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:worldtime/features/clock/models/clock_type.dart';
import 'package:worldtime/core/services/notification_service.dart';
import 'package:worldtime/core/services/settings_service.dart';
import 'package:worldtime/shared/services/tts_service.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  bool _notificationPermissionGranted = false;
  bool _checkingPermission = true;
  final SettingsService _settingsService = SettingsService.instance;
  final TtsService _ttsService = TtsService.instance;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    setState(() {
      _checkingPermission = true;
    });

    try {
      final hasPermission = await NotificationService.instance
          .checkPermissions();
      if (mounted) {
        setState(() {
          _notificationPermissionGranted = hasPermission; // これに変更
          _checkingPermission = false; // これを追加
        });
      }
    } catch (e) {
      debugPrint('Error checking notification permission: $e');
      if (mounted) {
        setState(() {
          _notificationPermissionGranted = false;
          _checkingPermission = false;
        });
      }
    }
  }

  Future<void> _requestNotificationPermission() async {
    final granted = await NotificationService.instance.requestPermissions();

    if (mounted) {
      if (granted) {
        setState(() {
          _notificationPermissionGranted = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('通知権限が許可されました'),
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('通知権限が拒否されました。\n設定アプリから変更できます。'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _openPrivacyPolicy() async {
    // プライバシーポリシーのURLを指定
    // 公開時に実際のURLに変更してください
    const url = 'https://app.timej.net/privacy';

    final uri = Uri.parse(url);
    // Android 11以降はパッケージ可視性の制限で canLaunchUrl が https に対して
    // false を返すことがあるため、直接 launchUrl を呼んで結果で判定する
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Error launching privacy policy URL: $e');
    }
    if (!launched && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('プライバシーポリシーを開けませんでした')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('About & 設定')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // アプリアイコンとタイトル
          Center(
            child: Column(
              children: [
                // アプリアイコン
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.blue.shade900 : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.public,
                    size: 60,
                    color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
                  ),
                ),
                const SizedBox(height: 16),

                // アプリ名
                Text(
                  '世界時計 - 世界の時間と時差',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // バージョン
                Text(
                  'Version $appVersion',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // 設定セクション
          _buildSettingsSection(context, isDark),

          const SizedBox(height: 16),

          // 通知設定
          _buildNotificationSection(context, isDark),

          const SizedBox(height: 16),

          // 音声読み上げ設定
          _buildTtsSection(context, isDark),

          const SizedBox(height: 16),

          // 説明
          _buildAboutSection(context, isDark),

          const SizedBox(height: 16),

          // プライバシーポリシー
          Card(
            child: ListTile(
              leading: Icon(
                Icons.policy,
                color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
              ),
              title: const Text('プライバシーポリシー'),
              subtitle: const Text('データの取り扱いについて'),
              trailing: const Icon(Icons.open_in_new),
              onTap: _openPrivacyPolicy,
            ),
          ),

          const SizedBox(height: 16),

          // OSSライセンス
          Card(
            child: ListTile(
              leading: Icon(
                Icons.description,
                color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
              ),
              title: const Text('オープンソースライセンス'),
              subtitle: const Text('使用しているOSSパッケージのライセンス'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LicensePage(
                      applicationName: 'World Clock',
                      applicationVersion: appVersion,
                      applicationIcon: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Icon(
                          Icons.public,
                          size: 48,
                          color: isDark
                              ? Colors.blue.shade300
                              : Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 32),

          // フッター - 著作権情報
          Center(
            child: Column(
              children: [
                Text(
                  '© 2025 timej.net',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'All rights reserved.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Made with Flutter',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 設定セクション
  Widget _buildSettingsSection(BuildContext context, bool isDark) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.settings,
                  size: 24,
                  color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
                ),
                const SizedBox(width: 12),
                Text(
                  '表示設定',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // テーマモード設定
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                _settingsService.themeMode == ThemeMode.dark
                    ? Icons.dark_mode
                    : _settingsService.themeMode == ThemeMode.light
                    ? Icons.light_mode
                    : Icons.brightness_auto,
                size: 20,
              ),
              title: const Text('テーマ'),
              subtitle: Text(_getThemeModeLabel(_settingsService.themeMode)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showThemeModeDialog(context),
            ),

            const Divider(height: 1),

            // 時計タイプ設定
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(_settingsService.clockType.icon, size: 20),
              title: const Text('時計の表示'),
              subtitle: Text(_settingsService.clockType.displayName),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showClockTypeDialog(context),
            ),

            const Divider(height: 1),

            // 秒表示設定
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.timelapse, size: 20),
              title: const Text('秒を表示'),
              subtitle: Text(
                _settingsService.showSeconds ? '秒を表示する' : '秒を表示しない',
              ),
              value: _settingsService.showSeconds,
              onChanged: (value) {
                _settingsService.setShowSeconds(value);
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 通知設定セクション
  Widget _buildNotificationSection(BuildContext context, bool isDark) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.notifications_active,
                  size: 24,
                  color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
                ),
                const SizedBox(width: 12),
                Text(
                  '通知設定',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'リマインダーの通知を受け取るには、通知権限が必要です。',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            if (_checkingPermission)
              const Center(child: CircularProgressIndicator())
            else if (_notificationPermissionGranted)
              Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '通知権限が許可されています',
                      style: TextStyle(color: Colors.green),
                    ),
                  ),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.orange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '通知権限が許可されていません',
                          style: TextStyle(color: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _requestNotificationPermission,
                    icon: const Icon(Icons.notifications),
                    label: const Text('通知権限を許可'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// 音声読み上げ設定セクション
  Widget _buildTtsSection(BuildContext context, bool isDark) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.volume_up,
                  size: 24,
                  color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
                ),
                const SizedBox(width: 12),
                Text(
                  '音声読み上げ',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'タイトルをタップすると、お気に入りの都市名と現在時刻を読み上げます。',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                _ttsService.isEnabled
                    ? Icons.record_voice_over
                    : Icons.voice_over_off,
                size: 20,
              ),
              title: const Text('音声読み上げを有効にする'),
              subtitle: Text(
                _ttsService.isEnabled ? '世界時計のタイトルをタップで読み上げ' : '無効',
              ),
              value: _ttsService.isEnabled,
              onChanged: (value) async {
                await _ttsService.setEnabled(value);
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }

  /// このアプリについてセクション
  Widget _buildAboutSection(BuildContext context, bool isDark) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 24,
                  color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
                ),
                const SizedBox(width: 12),
                Text(
                  'このアプリについて',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'World Clockは、世界中の時間を簡単に確認できるアプリです。'
              'お気に入りの都市を登録して時差を一目で確認できます。'
              'リマインダー機能を使えば、異なるタイムゾーンでのイベントも簡単に管理できます。',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            _buildFeature(context, Icons.public, '世界時計', 'お気に入りの都市の現在時刻を表示'),
            const SizedBox(height: 8),
            _buildFeature(
              context,
              Icons.notifications_outlined,
              'リマインダー',
              '複数のタイムゾーンでイベントを管理',
            ),
            const SizedBox(height: 8),
            _buildFeature(context, Icons.storage, 'ローカル保存', 'すべてのデータはデバイス内に保存'),
          ],
        ),
      ),
    );
  }

  Widget _buildFeature(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                description,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// テーマモード選択ダイアログ
  Future<void> _showThemeModeDialog(BuildContext context) async {
    final currentMode = _settingsService.themeMode;
    final result = await showDialog<ThemeMode>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('テーマ'),
        children: [
          _buildThemeModeOption(
            context,
            title: 'システム設定に従う',
            subtitle: '端末の設定に合わせて自動切り替え',
            value: ThemeMode.system,
            currentValue: currentMode,
          ),
          _buildThemeModeOption(
            context,
            title: 'ライトモード',
            subtitle: '常に明るいテーマを使用',
            value: ThemeMode.light,
            currentValue: currentMode,
          ),
          _buildThemeModeOption(
            context,
            title: 'ダークモード',
            subtitle: '常に暗いテーマを使用',
            value: ThemeMode.dark,
            currentValue: currentMode,
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      await _settingsService.setThemeMode(result);
      setState(() {});
    }
  }

  Widget _buildThemeModeOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required ThemeMode value,
    required ThemeMode currentValue,
  }) {
    final isSelected = value == currentValue;
    return SimpleDialogOption(
      onPressed: () => Navigator.pop(context, value),
      child: Row(
        children: [
          Icon(
            isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title),
                Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 時計タイプ選択ダイアログ
  Future<void> _showClockTypeDialog(BuildContext context) async {
    final currentType = _settingsService.clockType;
    final result = await showDialog<ClockType>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('時計の表示'),
        children: [
          _buildClockTypeOption(
            context,
            title: 'デジタル時計',
            subtitle: '数字で時刻を表示',
            icon: Icons.access_time,
            value: ClockType.digital,
            currentValue: currentType,
          ),
          _buildClockTypeOption(
            context,
            title: 'アナログ時計',
            subtitle: '針で時刻を表示',
            icon: Icons.access_time_outlined,
            value: ClockType.analog,
            currentValue: currentType,
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      await _settingsService.setClockType(result);
      setState(() {});
    }
  }

  Widget _buildClockTypeOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required ClockType value,
    required ClockType currentValue,
  }) {
    final isSelected = value == currentValue;
    return SimpleDialogOption(
      onPressed: () => Navigator.pop(context, value),
      child: Row(
        children: [
          Icon(
            isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Icon(icon, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title),
                Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getThemeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'システム設定に従う';
      case ThemeMode.light:
        return 'ライトモード';
      case ThemeMode.dark:
        return 'ダークモード';
    }
  }
}
