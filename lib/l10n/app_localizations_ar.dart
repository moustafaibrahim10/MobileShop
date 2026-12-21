// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مدير محل المحاسبة';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabTransactions => 'المعاملات';

  @override
  String get tabAccounts => 'الأجهزة والحسابات';

  @override
  String get tabReports => 'التقارير';

  @override
  String get tabSettings => 'الإعدادات';

  @override
  String get todayOverview => 'نظرة عامة اليوم';

  @override
  String get liveAccounts => 'الأرصدة والأجهزة الحالية';

  @override
  String get recentTransactions => 'أحدث المعاملات';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get newTransaction => 'إجراء معاملة جديدة';

  @override
  String get dailyClosing => 'تقفيل اليومية';

  @override
  String get addAccount => 'إضافة ماكينة / حساب جديد';

  @override
  String get typeVodafoneWithdrawal => 'سحب كاش';

  @override
  String get typeVodafoneTransfer => 'تحويل كاش';

  @override
  String cashWithdrawalByProvider(String provider) {
    return 'سحب $provider كاش';
  }

  @override
  String cashTransferByProvider(String provider) {
    return 'تحويل $provider كاش';
  }

  @override
  String get typeFawryBill => 'دفع فاتورة';

  @override
  String billPaymentByMachine(String machine) {
    return 'دفع فاتورة $machine';
  }

  @override
  String get typeSaleCash => 'مبيعات نقدية';

  @override
  String get typeExpense => 'مصروفات تشغيلية';

  @override
  String get typeEmployeeAdvance => 'سلفة موظف';

  @override
  String get accountCashDrawer => 'درج النقدية الرئيسي';

  @override
  String get accountCashWallet => 'محفظة إلكترونية';

  @override
  String get accountFawryMachine => 'ماكينة دفع إلكتروني';

  @override
  String get accountOther => 'حساب / جهاز آخر';

  @override
  String get categoryRent => 'إيجار المحل';

  @override
  String get categoryElectricity => 'كهرباء ومرافق';

  @override
  String get categoryBuffet => 'بوفيه وضيافة';

  @override
  String get categoryMaintenance => 'صيانة وتجهيزات';

  @override
  String get categoryOther => 'مصروفات أخرى';

  @override
  String get quickAddNewMachine => '+ إضافة ماكينة / حساب جديد';

  @override
  String get machineName => 'اسم الماكينة / الجهاز / المحفظة';

  @override
  String get machineType => 'نوع الجهاز / الحساب';

  @override
  String get provider => 'مزود الخدمة';

  @override
  String get openingBalance => 'الرصيد الافتتاحي (ج.م)';

  @override
  String get currentBalance => 'الرصيد الحالي';

  @override
  String get saveMachine => 'حفظ الماكينة';

  @override
  String get operationType => 'نوع العملية';

  @override
  String get sourceAccount => 'الماكينة / المحفظة المصدر';

  @override
  String get destinationAccount => 'الحساب / الدرج المستلم';

  @override
  String get grossAmount => 'المبلغ الإجمالي (ج.م)';

  @override
  String get commissionAmount => 'العمولة (ج.م)';

  @override
  String get netAmount => 'المبلغ الصافي (ج.م)';

  @override
  String get customerName => 'اسم العميل (اختياري)';

  @override
  String get customerPhone => 'رقم هاتف العميل (اختياري)';

  @override
  String get referenceNumber => 'رقم العملية / المرجعي';

  @override
  String get expenseCategory => 'تصنيف المصروفات';

  @override
  String get employeeName => 'اسم الموظف';

  @override
  String get notes => 'ملاحظات';

  @override
  String get submitTransaction => 'تسجيل المعاملة';

  @override
  String get quickPresets => 'اختصارات مبالغ سريعة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get confirm => 'تأكيد';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get filter => 'تصفية';

  @override
  String get all => 'الكل';

  @override
  String get appLanguage => 'لغة التطبيق';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get cancelTransaction => 'إلغاء المعاملة';

  @override
  String get cancelReason => 'سبب الإلغاء';

  @override
  String get noTransactions => 'لا توجد معاملات مسجلة';

  @override
  String get noAccounts => 'لا توجد أجهزة أو حسابات مضافة';

  @override
  String get requiredField => 'هذا الحقل مطلوب';

  @override
  String get welcomeBack => 'مرحباً بك مجدداً';

  @override
  String get signInSubtitle => 'سجل الدخول لإدارة نقاط البيع وحسابات المحل';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get registerStorePrompt => 'تريد تسجيل محل جديد؟ ';

  @override
  String get registerAsManager => 'تسجيل كمدير محل';

  @override
  String get invalidCredentials => 'اسم المستخدم أو كلمة المرور غير صحيحة';

  @override
  String get connectionResetError =>
      'تعذر الاتصال بالخادم الرئيسي، يرجى المحاولة لاحقاً.';

  @override
  String get financialReportsTitle => 'التقارير المالية والتحليلات';

  @override
  String get loadingReports => 'جاري تحميل التقارير المالية...';

  @override
  String get reportPeriod => 'فترة التقرير';

  @override
  String get selectReportPeriod => 'اختيار الفترة';

  @override
  String reportDateRange(String start, String end) {
    return 'من $start إلى $end';
  }

  @override
  String get periodSummary => 'ملخص الفترة المحددة';

  @override
  String get reportTotalTransactions => 'إجمالي العمليات';

  @override
  String get reportTotalDays => 'عدد الأيام';

  @override
  String get dailyBreakdown => 'تفاصيل كل يوم';

  @override
  String get totalEmployeeAdvances => 'سلف الموظفين';

  @override
  String get noDailyBreakdown => 'لا توجد بيانات يومية للفترة المحددة';

  @override
  String get noDailyBreakdownMessage => 'جرّب اختيار فترة زمنية أخرى.';

  @override
  String get noChannelTransactionsForPeriod =>
      'لا توجد عمليات قنوات خلال الفترة المحددة.';

  @override
  String get grossVolume => 'حجم المبيعات الإجمالي';

  @override
  String get commissions => 'إجمالي العمولات';

  @override
  String get expenses => 'المصروفات التشغيلية';

  @override
  String get netProfit => 'صافي الأرباح';

  @override
  String get channelStatistics => 'إحصائيات القنوات والماكينات';

  @override
  String get noChannelTransactions => 'لا توجد عمليات للقنوات';

  @override
  String get noChannelTransactionsMsg =>
      'لم يتم تسجيل أي عمليات لقنوات المحل اليوم';

  @override
  String get transactionsCount => 'عدد المعاملات';

  @override
  String get gross => 'الإجمالي';

  @override
  String get commission => 'العمولة';

  @override
  String get netProfitTrend => 'اتجاه صافي الأرباح';

  @override
  String get netProfitTrendSubtitle =>
      'تحليل صافي الأرباح اليومية من الملخص المالي';

  @override
  String get noBreakdownData => 'لا توجد نقاط تحليل';

  @override
  String get noBreakdownDataMsg => 'لا تتوفر بيانات لاتجاه الأرباح لهذه الفترة';

  @override
  String get dailyRegisterClosing => 'تقفيل اليومية والدرج';

  @override
  String get loadingShiftClosing => 'جاري تحميل معاينة وتاريخ تقفيل الشيفت...';

  @override
  String get confirmShiftClosing => 'تأكيد تقفيل الشيفت';

  @override
  String confirmShiftClosingBody(
    String expected,
    String actual,
    String variance,
  ) {
    return 'النقدية المتوقعة بالنظام: $expected\nالمبلغ الفعلي بالدرج: $actual\nالفارق / العجز: $variance\n\nهل تريد تأكيد إغلاق تقفيل الشيفت النهائي؟';
  }

  @override
  String get shiftClosingSuccess => 'تم تسليم تقفيل الشيفت بنجاح!';

  @override
  String get dailyExpectedCash => 'النقدية المتوقعة اليوم بالدرج';

  @override
  String get accountsMovementSummary => 'ملخص حركة الحسابات والماكينات';

  @override
  String accountMovementDetails(String opening, String cashIn, String cashOut) {
    return 'افتتاحي: $opening • وارد: +$cashIn • منصرف: -$cashOut';
  }

  @override
  String get expected => 'المتوقع';

  @override
  String get physicalCashCount => 'الجرد الفعلي ومطابقة الدرج';

  @override
  String get actualCashCounted => 'المبلغ الفعلي الموجود بالدرج (ج.م)';

  @override
  String get closingNotes => 'ملاحظات التقفيل / الشيفت';

  @override
  String get closingNotesHint => 'ملاحظات اختيارية حول الفروق أو تسليم الشيفت';

  @override
  String get varianceDiscrepancy => 'الفارق / العجز في الدرج:';

  @override
  String get submitRegisterClosing => 'تسليم وتقفيل الشيفت';

  @override
  String get shiftClosingHistory => 'سجل تقفيلات الشيفت السابقة';

  @override
  String get noShiftHistory => 'لم يتم تسجيل أي تقفيلات شيفت سابقاً';

  @override
  String shiftHistoryDetails(String closedBy, String expected, String actual) {
    return 'تم التقفيل بواسطة $closedBy • المتوقع: $expected • الفعلي: $actual';
  }

  @override
  String get loadingDashboard => 'جاري تحميل لوحة التحكم...';

  @override
  String get cashDrawerLiveBalance => 'الرصيد الفعلي بالدرج الرئيسي';

  @override
  String get todayGross => 'إجمالي اليوم';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get noRecentTransactions => 'لا توجد معاملات مسجلة اليوم';

  @override
  String get transactionHistory => 'سجل المعاملات';

  @override
  String get loadingTransactionHistory => 'جاري تحميل سجل المعاملات...';

  @override
  String get noTransactionsTitle => 'لا توجد معاملات';

  @override
  String get noTransactionsMsg => 'ابدأ بتسجيل المبيعات اليومية والمصروفات';

  @override
  String get newEntry => 'معاملة جديدة';

  @override
  String get transactionDetails => 'تفاصيل المعاملة';

  @override
  String get targetAccount => 'الحساب المستهدف';

  @override
  String get treasuryImpact => 'التأثير على الخزينة';

  @override
  String get incomeSale => 'إيراد / مبيعات';

  @override
  String get accountType => 'نوع الحساب';

  @override
  String get currentLiveBalance => 'الرصيد الفعلي الحالي';

  @override
  String get activeStatus => 'نشط';

  @override
  String get inactiveStatus => 'غير نشط';

  @override
  String get typeLabel => 'النوع';

  @override
  String get providerLabel => 'المزود';

  @override
  String get addShopAccount => 'إضافة حساب / ماكينة جديدة';

  @override
  String get accountNameHint =>
      'مثال: درج النقدية الرئيسي، محفظة فودافون 010...';
}
