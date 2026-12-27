import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'settings_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => SettingsPage(
        title: 'Giới thiệu ứng dụng',
        children: [
          GlassCard(children: [
            const SizedBox(height: 16),
            Image.asset('assets/images/logo.png', height: 96),
            const SizedBox(height: 8),
            const Text('Readscape',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Ứng dụng quản lý việc đọc truyện, ưu tiên lưu dữ liệu trên máy.',
                  textAlign: TextAlign.center),
            ),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snap) => ListTile(
                title: const Text('Phiên bản'),
                trailing: Text(snap.data?.version ?? '...'),
              ),
            ),
          ]),
        ],
      );
}