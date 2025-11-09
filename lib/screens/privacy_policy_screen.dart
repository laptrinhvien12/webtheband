import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  static const route = '/privacy';
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('privacy_title')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.translate('privacy_title'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              loc.translate('last_updated'),
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            const Text(
              'Thu thập thông tin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Chúng tôi thu thập các thông tin sau khi bạn sử dụng ứng dụng:\n'
              '• Email đăng nhập\n'
              '• Lịch sử xem phim\n'
              '• Danh sách phim yêu thích\n'
              '• Thông tin thiết bị và phiên bản ứng dụng',
            ),
            const SizedBox(height: 24),
            const Text(
              'Sử dụng thông tin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Thông tin được sử dụng để:\n'
              '• Cung cấp và cải thiện dịch vụ\n'
              '• Đề xuất nội dung phù hợp\n'
              '• Phát hiện và ngăn chặn gian lận',
            ),
            const SizedBox(height: 24),
            const Text(
              'Bảo mật thông tin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Chúng tôi cam kết:\n'
              '• Mã hóa dữ liệu người dùng\n'
              '• Không chia sẻ thông tin với bên thứ ba\n'
              '• Cho phép người dùng xóa tài khoản và dữ liệu',
            ),
            const SizedBox(height: 24),
            Text(
              loc.translate('contact'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(loc.translate('contact_support')),
            InkWell(
              onTap: () => launchUrl(Uri.parse('mailto:${loc.translate('support_email')}')),
              child: Text(
                loc.translate('support_email'),
                style: const TextStyle(
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
