import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kullanıcıdan doğru anda Play Store değerlendirmesi ister.
///
/// Neden önemli: Play Store algoritması yüksek puan + çok sayıda yorum alan
/// uygulamaları öne çıkarır. Rastgele zamanda sormak yerine, kullanıcının
/// memnun olduğu anlarda (bir rehberi tamamladıktan sonra, Pro'ya
/// geçtikten sonra, X gün kullanımdan sonra) sormak dönüşüm oranını ciddi
/// yükseltir.
class ReviewService {
  static const _lastPromptKey = 'review_last_prompt_ms';
  static const _promptCountKey = 'review_prompt_count';
  static const _positiveActionsKey = 'review_positive_actions';
  static const int _minDaysBetweenPrompts = 30;
  static const int _maxPromptsEver = 3;
  static const int _positiveActionsNeeded = 3;

  /// Kullanıcı olumlu bir eylem gerçekleştirdiğinde çağır:
  /// - Bir rehberi tamamladığında
  /// - Aile planını tamamladığında
  /// - Pro satın aldığında
  /// - 7 gün üst üste uygulamayı açtığında
  static Future<void> recordPositiveAction() async {
    final prefs = await SharedPreferences.getInstance();
    final count = (prefs.getInt(_positiveActionsKey) ?? 0) + 1;
    await prefs.setInt(_positiveActionsKey, count);
  }

  /// Koşullar uygunsa değerlendirme dialogunu gösterir.
  /// Play Store'un kendi native dialog'unu kullanır (uygulamadan çıkmadan).
  static Future<void> maybeRequestReview() async {
    final prefs = await SharedPreferences.getInstance();

    final promptCount = prefs.getInt(_promptCountKey) ?? 0;
    if (promptCount >= _maxPromptsEver) return;

    final positiveActions = prefs.getInt(_positiveActionsKey) ?? 0;
    if (positiveActions < _positiveActionsNeeded) return;

    final lastPromptMs = prefs.getInt(_lastPromptKey);
    if (lastPromptMs != null) {
      final daysSince =
          DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(lastPromptMs)).inDays;
      if (daysSince < _minDaysBetweenPrompts) return;
    }

    final inAppReview = InAppReview.instance;
    if (await inAppReview.isAvailable()) {
      await inAppReview.requestReview();
      await prefs.setInt(_lastPromptKey, DateTime.now().millisecondsSinceEpoch);
      await prefs.setInt(_promptCountKey, promptCount + 1);
      await prefs.setInt(_positiveActionsKey, 0); // sıfırla
    }
  }

  /// Ayarlar ekranından manuel "Bizi Değerlendir" butonu için.
  /// Uygulama her açıldığında çağır. Her 5. açılışta bir "olumlu eylem"
  /// sayılır — böylece belirli bir aksiyonu tetiklemeyen ama düzenli
  /// kullanan sadık kullanıcılar da değerlendirme fırsatı yakalar.
  static Future<void> recordAppOpen() async {
    final prefs = await SharedPreferences.getInstance();
    final opens = (prefs.getInt('review_session_count') ?? 0) + 1;
    await prefs.setInt('review_session_count', opens);
    if (opens % 5 == 0) {
      await recordPositiveAction();
    }
  }

  static Future<void> openStoreListing() async {
    final inAppReview = InAppReview.instance;
    await inAppReview.openStoreListing();
  }
}
