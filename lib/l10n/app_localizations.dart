import 'package:flutter/widgets.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const _localizedValues = <String, Map<String, String>>{
    'en': {
      'app_title': 'Anime Mobile',
  // Change / Forgot password
  'old_password': 'Old password',
  'enter_old_password': 'Please enter old password',
  'new_password_label': 'New password (≥ 4 chars)',
  'min_4_chars': 'At least 4 characters',
  'confirm_password_label': 'Confirm new password',
  'passwords_not_match': 'Passwords do not match',
  'cancel': 'Cancel',
  'save': 'Save',
  'request_code': 'Request verification code',
  'verification_code_demo': 'Verification code (DEMO):',
  'enter_verification_code': 'Enter verification code (6 digits)',
  'reset_password_button': 'Reset password',
  'no_results': 'No results found',

  // Terms content (short paragraphs)
  'terms_section1_title': '1. General terms',
  'terms_section1_body': 'By using the app you agree to:\n• Comply with laws\n• Not share accounts\n• Not use the app for illegal purposes',
  'terms_section2_title': '2. Limitation of liability',
  'terms_section2_body': 'We are not responsible for:\n• User-uploaded content\n• Damages arising from use\n• Technical issues beyond our control',
  'terms_section3_title': '3. Intellectual property',
  'terms_section3_body': 'All content in the app is owned by us or licensed. Prohibited:\n• Copying or redistributing content\n• Modifying source code\n• Releasing modified versions',

  // Privacy content
  'privacy_collect_title': 'Data collection',
  'privacy_collect_body': 'We collect the following information when you use the app:\n• Login email\n• Watch history\n• Favorite list\n• Device info and app version',
  'privacy_usage_title': 'Data usage',
  'privacy_usage_body': 'Information is used to:\n• Provide and improve service\n• Recommend content\n• Detect and prevent fraud',
  'privacy_security_title': 'Data security',
  'privacy_security_body': 'We commit to:\n• Encrypt user data\n• Not share data with third parties\n• Allow users to delete account and data',
      'activity_title': 'Your activity',
      'activity_subtitle': 'View watch stats and favorite genres',
      'total_watched': 'Total watched anime',
      'total_favorites': 'Total favorite anime',
      'top_genres': 'Top watched genres',
      'no_watched': 'You have not watched any anime yet',
      'about_title': 'About the app',
      'about_description': 'XemPhimVuiii is a demo app to showcase account, library and movie management. It uses local assets and SharedPreferences.',
      'version': 'Version: 1.0.0',
      'author': 'Author: Demo Team',
      'help_title': 'Help & Feedback',
      'contact_support': 'If you have issues or want to send feedback, please contact:',
      'send_feedback': 'Send feedback email',
      'terms_title': 'Terms of Service',
      'last_updated': 'Last updated: 6 Nov, 2025',
      'privacy_title': 'Privacy Policy',
      'contact': 'Contact',
      'support_email': 'support@xemphimvuiii.com',
      'enter_email': 'Please enter email',
      'password_label': 'Password',
      'enter_password': 'Please enter password',
      'login': 'Log in',
      'login_fast': 'Quick login (admin)',
      'no_account': "Don't have an account? Register",
      'forgot_password': 'Forgot password?',
      'home': 'Home',
      'genres': 'Genres',
      'library': 'Library',
      'account': 'Account',
        'dark_mode': 'Dark mode',
        'language': 'Language',
      'change_password': 'Change password',
      'logout': 'Logout',
      'hello': 'Hello, {email}',
      'email_label': 'Email (or admin)',
      'favorites_tab': 'Favorites',
  'watchlist_tab': 'Watchlist',
      'history_tab': 'History',
      'downloads_tab': 'Offline',
      'no_favorites': 'No favorite anime',
  'no_watchlist': 'No items in your watchlist',
      'no_downloads': 'No offline downloads.\n(Use "Download" on details to save DEMO id)',
      'remove_favorite': 'Remove favorite',
      'remove_offline': 'Remove from offline',
  'remove_watchlist': 'Remove from watchlist',
      'add_favorite': 'Add to favorites',
      'favorited_label': 'Favorited',
      'favorite_label': 'Favorite',
      'recently_opened': 'Recently opened',
      'no_history': 'No history yet',
      'clear_history': 'Clear history',
      'watch_trailer': 'Watch trailer',
      'play_trailer': 'Play trailer',
      'overview': 'Overview',
      'download_offline': 'Download for offline',
      'player_favorite_tooltip': 'Favorite',
      'player_download_tooltip': 'Download (DEMO)',
      'player_error': 'Cannot play video. Please try again later.',
      'mute': 'Mute',
      'unmute': 'Unmute',
      'vietnamese': 'Vietnamese',
      'english': 'English',
      'just_now': 'Just now',
      'minutes_ago': '{n} minutes ago',
      'hours_ago': '{n} hours ago',
      'days_ago': '{n} days ago',
      'cannot_send_code': 'Cannot send verification code',
      'cannot_delete_admin': 'Cannot delete admin account',
      'account_not_found': 'Account does not exist',
      'wrong_old_password': 'Incorrect old password',
      'wrong_verification_code': 'Invalid or expired verification code',
    },
    'vi': {
      'app_title': 'Anime Mobile',
  // Change / Forgot password
  'old_password': 'Mật khẩu cũ',
  'enter_old_password': 'Vui lòng nhập mật khẩu cũ',
  'new_password_label': 'Mật khẩu mới (≥ 4 ký tự)',
  'min_4_chars': 'Tối thiểu 4 ký tự',
  'confirm_password_label': 'Nhập lại mật khẩu mới',
  'passwords_not_match': 'Mật khẩu không khớp',
  'cancel': 'Hủy',
  'save': 'Lưu',
  'forgot_password': 'Quên mật khẩu',
  'request_code': 'Lấy mã xác minh',
  'verification_code_demo': 'Mã xác minh (DEMO):',
  'enter_verification_code': 'Nhập mã xác minh (6 số)',
  'reset_password_button': 'Đặt lại mật khẩu',
  'no_results': 'Không tìm thấy anime',

  // Terms content (short paragraphs)
  'terms_section1_title': '1. Điều khoản chung',
  'terms_section1_body': 'Bằng cách sử dụng ứng dụng, bạn đồng ý:\n• Tuân thủ các quy định của pháp luật\n• Không chia sẻ tài khoản với người khác\n• Không sử dụng ứng dụng cho mục đích bất hợp pháp',
  'terms_section2_title': '2. Giới hạn trách nhiệm',
  'terms_section2_body': 'Chúng tôi không chịu trách nhiệm về:\n• Nội dung do người dùng đăng tải\n• Thiệt hại phát sinh từ việc sử dụng ứng dụng\n• Sự cố kỹ thuật ngoài tầm kiểm soát',
  'terms_section3_title': '3. Quyền sở hữu trí tuệ',
  'terms_section3_body': 'Mọi nội dung trong ứng dụng đều thuộc quyền sở hữu của chúng tôi hoặc được cấp phép hợp pháp. Nghiêm cấm:\n• Sao chép, phân phối lại nội dung\n• Thay đổi, sửa đổi mã nguồn\n• Phát hành phiên bản sửa đổi',

  // Privacy content
  'privacy_collect_title': 'Thu thập thông tin',
  'privacy_collect_body': 'Chúng tôi thu thập các thông tin sau khi bạn sử dụng ứng dụng:\n• Email đăng nhập\n• Lịch sử xem phim\n• Danh sách phim yêu thích\n• Thông tin thiết bị và phiên bản ứng dụng',
  'privacy_usage_title': 'Sử dụng thông tin',
  'privacy_usage_body': 'Thông tin được sử dụng để:\n• Cung cấp và cải thiện dịch vụ\n• Đề xuất nội dung phù hợp\n• Phát hiện và ngăn chặn gian lận',
  'privacy_security_title': 'Bảo mật thông tin',
  'privacy_security_body': 'Chúng tôi cam kết:\n• Mã hóa dữ liệu người dùng\n• Không chia sẻ thông tin với bên thứ ba\n• Cho phép người dùng xóa tài khoản và dữ liệu',
      'activity_title': 'Hoạt động của bạn',
      'activity_subtitle': 'Thống kê xem phim và thể loại yêu thích',
      'total_watched': 'Tổng số anime đã xem',
      'total_favorites': 'Tổng số anime yêu thích',
      'top_genres': 'Thể loại xem nhiều nhất',
      'no_watched': 'Bạn chưa xem anime nào',
      'about_title': 'Giới thiệu ứng dụng',
      'about_description': 'XemPhimVuiii là ứng dụng demo để trình diễn tính năng quản lý phim, tài khoản và thư viện người dùng. Ứng dụng này dùng dữ liệu cục bộ (assets) và SharedPreferences để lưu trạng thái.',
      'version': 'Phiên bản: 1.0.0',
      'author': 'Tác giả: Nhóm demo',
      'help_title': 'Trợ giúp & Gửi phản hồi',
      'contact_support': 'Nếu bạn gặp sự cố hoặc muốn gửi phản hồi, vui lòng liên hệ:',
      'send_feedback': 'Gửi email phản hồi',
      'terms_title': 'Điều khoản sử dụng',
      'last_updated': 'Cập nhật lần cuối: 6 tháng 11, 2025',
      'privacy_title': 'Chính sách bảo mật',
      'contact': 'Liên hệ',
      'support_email': 'support@xemphimvuiii.com',
      'enter_email': 'Vui lòng nhập email',
      'password_label': 'Mật khẩu',
      'enter_password': 'Vui lòng nhập mật khẩu',
      'login': 'Đăng nhập',
      'login_fast': 'Đăng nhập nhanh (admin)',
      'no_account': 'Chưa có tài khoản? Đăng ký',
      'home': 'Trang chủ',
      'genres': 'Thể loại',
      'library': 'Thư viện',
      'account': 'Tài khoản',
        'dark_mode': 'Chế độ tối',
        'language': 'Ngôn ngữ',
      'change_password': 'Đổi mật khẩu',
      'logout': 'Đăng xuất',
      'hello': 'Xin chào, {email}',
      'email_label': 'Email (hoặc admin)',
      'favorites_tab': 'Yêu thích',
  'watchlist_tab': 'Danh sách xem',
      'history_tab': 'Lịch sử',
      'downloads_tab': 'Ngoại tuyến',
      'no_favorites': 'Chưa có anime yêu thích',
  'no_watchlist': 'Chưa có mục trong danh sách xem',
      'no_downloads': 'Chưa có anime tải ngoại tuyến.\n(Thêm nút "Tải ngoại tuyến" ở trang chi tiết để lưu DEMO id)',
      'remove_favorite': 'Bỏ yêu thích',
      'remove_offline': 'Xóa khỏi ngoại tuyến',
  'remove_watchlist': 'Xóa khỏi danh sách xem',
      'add_favorite': 'Thêm yêu thích',
      'favorited_label': 'Đã yêu thích',
      'favorite_label': 'Yêu thích',
      'recently_opened': 'Bạn đã mở gần đây',
      'no_history': 'Chưa có lịch sử xem',
      'clear_history': 'Xóa lịch sử',
      'watch_trailer': 'Xem trailer',
      'play_trailer': 'Phát trailer',
      'overview': 'Giới thiệu',
      'download_offline': 'Tải ngoại tuyến',
      'player_favorite_tooltip': 'Yêu thích',
      'player_download_tooltip': 'Tải ngoại tuyến (DEMO)',
      'player_error': 'Không phát được video. Vui lòng thử lại sau.',
      'mute': 'Tắt tiếng',
      'unmute': 'Bật tiếng',
      'vietnamese': 'Tiếng Việt', 
      'english': 'Tiếng Anh',
      'just_now': 'Vừa xong',
      'minutes_ago': '{n} phút trước',
      'hours_ago': '{n} giờ trước',
      'days_ago': '{n} ngày trước',
      'cannot_send_code': 'Không thể gửi mã',
      'cannot_delete_admin': 'Không thể xóa admin',
      'account_not_found': 'Tài khoản không tồn tại',
      'wrong_old_password': 'Mật khẩu cũ không đúng',
      'wrong_verification_code': 'Mã xác minh không đúng hoặc đã hết hạn',
    },
  };

  // A small helper for translating genre names coming from the static data.
  // Many genre entries are in Vietnamese in `lib/data/genres.dart`. When the
  // app locale is English we map common Vietnamese genre names to English
  // equivalents; otherwise we return the original string.
  static const Map<String, String> _genreMapEn = {
    'Anime': 'Anime',
    'Hành động': 'Action',
    'Hài hước': 'Comedy',
    'Tình cảm': 'Romance',
    'Harem': 'Harem',
    'Bí ẩn': 'Mystery',
    'Bi kịch': 'Tragedy',
    'Giả tưởng': 'Fantasy',
    'Học đường': 'School',
    'Đời thường': 'Slice of Life',
    'Võ thuật': 'Martial Arts',
    'Trò chơi': 'Game',
    'Thám tử': 'Detective',
    'Lịch sử': 'History',
    'Siêu năng lực': 'Superpower',
    'Shounen': 'Shounen',
    'Shounen AI': 'Shounen AI',
    'Shoujo': 'Shoujo',
    'Shoujo AI': 'Shoujo AI',
    'Thể thao': 'Sports',
    'Âm nhạc': 'Music',
    'Psychological': 'Psychological',
    'Mecha': 'Mecha',
    'Quân đội': 'Military',
    'Drama': 'Drama',
    'Seinen': 'Seinen',
    'Siêu nhiên': 'Supernatural',
    'Phiêu lưu': 'Adventure',
    'Kinh dị': 'Horror',
    'Ma cà rồng': 'Vampire',
    'Tokusatsu': 'Tokusatsu',
    'Samurai': 'Samurai',
    'Viễn tưởng': 'Sci-Fi',
    'CN Animation': 'CN Animation',
    'Tiên hiệp': 'Xianxia',
    'Kiếm hiệp': 'Wuxia',
    'Xuyên không': 'Time Travel',
    'Trùng sinh': 'Reincarnation',
    'Huyền ảo': 'Mythical',
    '[CNA] Ngôn tình': 'Romance (CNA)',
    'Dị giới': 'Otherworld',
    '[CNA] Hài hước': 'Comedy (CNA)',
    'Đam mỹ': 'Boys Love',
    'Võ hiệp': 'Martial Arts (Wuxia)',
    'Ecchi': 'Ecchi',
    'Demon': 'Demon',
    'Live Action': 'Live Action',
    'Thriller': 'Thriller',
    'Khoa huyễn': 'Science Fantasy',
  };

  String genre(String g) {
    if (locale.languageCode == 'en') {
      return _genreMapEn[g] ?? g;
    }
    return g;
  }

  String translate(String key, [Map<String, String>? vars]) {
    final code = locale.languageCode;
    final map = _localizedValues[code] ?? _localizedValues['vi']!;
    var res = map[key] ?? key;
    if (vars != null) {
      vars.forEach((k, v) => res = res.replaceAll('{$k}', v));
    }
    return res;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['vi', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}

const appLocalizationsDelegate = _AppLocalizationsDelegate();
