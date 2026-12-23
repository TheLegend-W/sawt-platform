import 'package:flutter/foundation.dart';

/// Arabic is the default. Toggling flips the whole admin UI between RTL and LTR.
final ValueNotifier<bool> isArabic = ValueNotifier<bool>(true);

const _strings = <String, List<String>>{
  // key: [Arabic, English]
  'appTitle': ['لوحة إدارة صوت', 'SAWT Admin'],
  'login': ['تسجيل الدخول', 'Log in'],
  'email': ['البريد الإلكتروني', 'Email'],
  'password': ['كلمة المرور', 'Password'],
  'loginFailed': ['بيانات الدخول غير صحيحة', 'Invalid credentials'],
  'notAdmin': ['هذا الحساب لا يملك صلاحية الإدارة', 'This account does not have admin access'],
  'logout': ['تسجيل الخروج', 'Log out'],
  'overview': ['نظرة عامة', 'Overview'],
  'review': ['مراجعة التسجيلات', 'Review queue'],
  'users': ['المستخدمون', 'Users'],
  'categories': ['الفئات', 'Categories'],
  'settings': ['الإعدادات', 'Settings'],
  'reports': ['البلاغات', 'Reports'],
  'audit': ['سجل التدقيق', 'Audit log'],
  'pending': ['بانتظار المراجعة', 'Pending review'],
  'approved': ['منشورة', 'Approved'],
  'users_count': ['المستخدمون', 'Users'],
  'openReports': ['بلاغات مفتوحة', 'Open reports'],
  'approve': ['اعتماد', 'Approve'],
  'reject': ['رفض', 'Reject'],
  'rejectReason': ['سبب الرفض (مطلوب)', 'Rejection reason (required)'],
  'cancel': ['إلغاء', 'Cancel'],
  'confirm': ['تأكيد', 'Confirm'],
  'preview': ['استماع', 'Listen'],
  'noItems': ['لا توجد عناصر', 'Nothing here'],
  'search': ['ابحث باسم المستخدم', 'Search by username'],
  'suspend': ['تعليق', 'Suspend'],
  'unsuspend': ['رفع التعليق', 'Unsuspend'],
  'suspendReason': ['سبب التعليق', 'Suspension reason'],
  'trackLimit': ['حد الأعمال للمطرب (فارغ = الافتراضي)', 'Track limit (empty = default)'],
  'save': ['حفظ', 'Save'],
  'verified': ['موثّق', 'Verified'],
  'addCategory': ['إضافة فئة', 'Add category'],
  'slug': ['المعرّف (بالإنجليزية)', 'Slug (lowercase English)'],
  'nameAr': ['الاسم بالعربية', 'Arabic name'],
  'nameEn': ['الاسم بالإنجليزية', 'English name'],
  'active': ['نشطة', 'Active'],
  'freeLimit': ['حد الأعمال المجانية', 'Free track limit'],
  'maxBytes': ['الحد الأقصى لحجم الملف (بايت)', 'Max upload size (bytes)'],
  'markReviewing': ['قيد المراجعة', 'Reviewing'],
  'markResolved': ['تم الحل', 'Resolved'],
  'markDismissed': ['رفض البلاغ', 'Dismissed'],
  'failed': ['تعذّر تنفيذ العملية', 'Action failed'],
  'done': ['تم', 'Done'],
  'retry': ['إعادة المحاولة', 'Retry'],
  'analytics': ['التحليلات', 'Analytics'],
  'lastDays': ['آخر 7 أيام', 'Last 7 days'],
  'newUsers': ['مستخدمون جدد', 'New users'],
  'submissions': ['تسجيلات مرسلة', 'Submissions'],
  'approvals': ['اعتمادات', 'Approvals'],
  'rejections': ['رفض', 'Rejections'],
  'plays': ['مرات الاستماع', 'Plays'],
  'topTracks': ['أكثر التسجيلات استماعًا', 'Top recordings'],
};

String tr(String key) {
  final pair = _strings[key];
  if (pair == null) return key;
  return isArabic.value ? pair[0] : pair[1];
}
