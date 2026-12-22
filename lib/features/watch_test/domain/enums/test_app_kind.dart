enum TestAppKind {
  whatsApp(packageName: 'com.whatsapp', appName: 'WhatsApp'),
  sms(
    packageName: 'com.google.android.apps.messaging',
    appName: 'Messages',
    isSmsApp: true,
  ),
  messenger(packageName: 'com.facebook.orca', appName: 'Messenger'),
  other(packageName: 'com.android.shell', appName: 'Shell');

  const TestAppKind({
    required this.packageName,
    required this.appName,
    this.isSmsApp = false,
  });

  final String packageName;
  final String appName;
  final bool isSmsApp;
}
