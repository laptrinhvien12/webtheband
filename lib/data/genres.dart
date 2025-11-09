import '../services/settings_service.dart';

const genreDisplayNames = {
  'action': 'Hành động',
  'comedy': 'Hài hước', 
  'romance': 'Lãng mạn',
  'harem': 'Harem',
  'mystery': 'Bí ẩn',
  'tragedy': 'Bi kịch',
  'fantasy': 'Viễn tưởng',
  'school': 'Học đường',
  'slice_of_life': 'Đời thường',
  'martial_arts': 'Võ thuật',
  'game': 'Game',
  'detective': 'Trinh thám',
  'historical': 'Lịch sử',
  'super_power': 'Siêu năng lực',
  'shounen': 'Shounen',
  'drama': 'Drama',
  'sci_fi': 'Khoa học viễn tưởng',
  'adventure': 'Phiêu lưu',
  'sports': 'Thể thao',
  'music': 'Âm nhạc',
  'horror': 'Kinh dị',
  'psychological': 'Tâm lý',
  'supernatural': 'Siêu nhiên',
  'mecha': 'Người máy',
  'military': 'Quân sự',
  'magic': 'Phép thuật',
};

class Genres {
  static const List<String> _en = [
  'All',
  'Action',
  'Comedy',
  'Romance', 
  'Harem',
  'Mystery',
  'Tragedy',
  'Fantasy',
  'School',
  'Slice of Life',
  'Martial Arts', 
  'Game',
  'Detective',
  'Historical',
  'Super Power',
  'Shounen',
  'Shounen AI',
  'Shoujo',
  'Shoujo AI',
  'Sports',
  'Music',
  'Psychological',
  'Mecha',
  'Military',
  'Drama',
  'Seinen',
  'Supernatural',
  'Adventure',
  'Horror',
  'Vampire',
  'Tokusatsu',
  'Samurai', 
  'Science Fiction',
  'Chinese Animation',
  'Cultivation',
  'Martial Heroes',
  'Time Travel',
  'Reincarnation', 
  'Magic',
  'Romance Novel',
  'Isekai',
  'Boys Love',
  'Ecchi',
  'Demon',
  'Live Action',
  'Thriller'
  ];

  static const List<String> _vi = [
  'Tất cả',
  'Hành động', 
  'Hài hước',
  'Tình cảm',
  'Harem',
  'Bí ẩn',
  'Bi kịch',
  'Giả tưởng',
  'Học đường',
  'Đời thường',
  'Võ thuật',
  'Trò chơi',
  'Thám tử',
  'Lịch sử',
  'Siêu năng lực',
  'Shounen',
  'Shounen AI',
  'Shoujo',
  'Shoujo AI',
  'Thể thao',
  'Âm nhạc',
  'Tâm lý',
  'Mecha',
  'Quân đội',
  'Drama',
  'Seinen',
  'Siêu nhiên',
  'Phiêu lưu',
  'Kinh dị',
  'Ma cà rồng',
  'Tokusatsu',
  'Samurai',
  'Khoa học viễn tưởng',
  'Hoạt hình Trung Quốc',
  'Tu tiên',
  'Võ hiệp',
  'Xuyên không',
  'Trùng sinh',
  'Phép thuật',
  'Ngôn tình',
  'Dị giới',
  'Đam mỹ',
  'Ecchi',
  'Ác quỷ',
  'Live Action',
  'Giật gân'
  ];

  /// Get current language genres list
  /// Lấy danh sách thể loại theo ngôn ngữ hiện tại
  static List<String> getCurrentGenres() {
    return settings.localeCode == 'en' ? _en : _vi;
  }

  /// Lấy danh sách thể loại tiếng Anh
  static List<String> get englishGenres => _en;
  
  /// Lấy danh sách thể loại tiếng Việt  
  static List<String> get vietnameseGenres => _vi;

  /// Chuyển đổi tên thể loại từ ngôn ngữ này sang ngôn ngữ khác
  static String? translateGenre(String genre, {required bool toEnglish}) {
    // Nếu cần chuyển sang tiếng Anh
    if (toEnglish) {
      // Tìm trong danh sách tiếng Việt
      final index = _vi.indexOf(genre);
      if (index >= 0) {
        return _en[index];
      }
      // Nếu không tìm thấy trong tiếng Việt, có thể đã là tiếng Anh
      if (_en.contains(genre)) {
        return genre;
      }
    } 
    // Nếu cần chuyển sang tiếng Việt
    else {
      // Tìm trong danh sách tiếng Anh
      final index = _en.indexOf(genre);
      if (index >= 0) {
        return _vi[index];
      }
      // Nếu không tìm thấy trong tiếng Anh, có thể đã là tiếng Việt
      if (_vi.contains(genre)) {
        return genre;
      }
    }
    return null;
  }

  /// Chuyển đổi tên thể loại sang ngôn ngữ hiện tại
  static String? getGenreInCurrentLanguage(String genre) {
    return translateGenre(genre, toEnglish: settings.localeCode == 'en');
  }
}
