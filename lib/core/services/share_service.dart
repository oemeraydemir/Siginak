import 'package:share_plus/share_plus.dart';

/// Uygulama paylaşımı — ücretsiz kullanıcı kazanım kanalı.
///
/// Neden önemli: Bu bir "kriz/afet hazırlığı" uygulaması — doğası gereği
/// kullanıcılar aile üyelerinin de hazırlıklı olmasını ister. Bu psikolojik
/// motivasyonu kullanarak organik, ücretsiz kullanıcı kazanımı sağlanır.
/// Her yeni kullanıcı = potansiyel yeni Pro satışı.
class ShareService {
  static const String _playStoreUrl =
      'https://play.google.com/store/apps/details?id=org.shelterapp.siginak';

  static Future<void> shareApp({String? customMessage}) async {
    final message = customMessage ??
        'Ailenle birlikte afet ve kriz anlarına hazır ol. '
            'Sığınak — internetsiz çalışan, şifreli, offline hayatta kalma '
            'asistanı. Ücretsiz indir:\n$_playStoreUrl';

    await Share.share(message, subject: 'Sığınak — Afet Hazırlık Uygulaması');
  }

  /// Aile planı ekranından paylaşım — bağlamsal, daha yüksek dönüşüm
  static Future<void> shareFamilyInvite() async {
    const message =
        'Seni Sığınak ailemin acil durum planına davet ediyorum. '
        'Afet anında hepimizin aynı bilgilere erişebilmesi için '
        'bu uygulamayı indirir misin?\n$_playStoreUrl';
    await Share.share(message, subject: 'Sığınak\'a Katıl');
  }
}
