import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'مدير محل المحاسبة'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// No description provided for @tabTransactions.
  ///
  /// In ar, this message translates to:
  /// **'المعاملات'**
  String get tabTransactions;

  /// No description provided for @tabAccounts.
  ///
  /// In ar, this message translates to:
  /// **'الأجهزة والحسابات'**
  String get tabAccounts;

  /// No description provided for @tabReports.
  ///
  /// In ar, this message translates to:
  /// **'التقارير'**
  String get tabReports;

  /// No description provided for @tabSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get tabSettings;

  /// No description provided for @todayOverview.
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة اليوم'**
  String get todayOverview;

  /// No description provided for @liveAccounts.
  ///
  /// In ar, this message translates to:
  /// **'الأرصدة والأجهزة الحالية'**
  String get liveAccounts;

  /// No description provided for @recentTransactions.
  ///
  /// In ar, this message translates to:
  /// **'أحدث المعاملات'**
  String get recentTransactions;

  /// No description provided for @quickActions.
  ///
  /// In ar, this message translates to:
  /// **'إجراءات سريعة'**
  String get quickActions;

  /// No description provided for @newTransaction.
  ///
  /// In ar, this message translates to:
  /// **'إجراء معاملة جديدة'**
  String get newTransaction;

  /// No description provided for @dailyClosing.
  ///
  /// In ar, this message translates to:
  /// **'تقفيل اليومية'**
  String get dailyClosing;

  /// No description provided for @addAccount.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ماكينة / حساب جديد'**
  String get addAccount;

  /// No description provided for @typeVodafoneWithdrawal.
  ///
  /// In ar, this message translates to:
  /// **'سحب كاش'**
  String get typeVodafoneWithdrawal;

  /// No description provided for @typeVodafoneTransfer.
  ///
  /// In ar, this message translates to:
  /// **'تحويل كاش'**
  String get typeVodafoneTransfer;

  /// No description provided for @cashWithdrawalByProvider.
  ///
  /// In ar, this message translates to:
  /// **'سحب {provider} كاش'**
  String cashWithdrawalByProvider(String provider);

  /// No description provided for @cashTransferByProvider.
  ///
  /// In ar, this message translates to:
  /// **'تحويل {provider} كاش'**
  String cashTransferByProvider(String provider);

  /// No description provided for @typeFawryBill.
  ///
  /// In ar, this message translates to:
  /// **'دفع فاتورة'**
  String get typeFawryBill;

  /// No description provided for @billPaymentByMachine.
  ///
  /// In ar, this message translates to:
  /// **'دفع فاتورة {machine}'**
  String billPaymentByMachine(String machine);

  /// No description provided for @typeSaleCash.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات نقدية'**
  String get typeSaleCash;

  /// No description provided for @typeExpense.
  ///
  /// In ar, this message translates to:
  /// **'مصروفات تشغيلية'**
  String get typeExpense;

  /// No description provided for @typeEmployeeAdvance.
  ///
  /// In ar, this message translates to:
  /// **'سلفة موظف'**
  String get typeEmployeeAdvance;

  /// No description provided for @accountCashDrawer.
  ///
  /// In ar, this message translates to:
  /// **'درج النقدية الرئيسي'**
  String get accountCashDrawer;

  /// No description provided for @accountCashWallet.
  ///
  /// In ar, this message translates to:
  /// **'محفظة إلكترونية'**
  String get accountCashWallet;

  /// No description provided for @accountFawryMachine.
  ///
  /// In ar, this message translates to:
  /// **'ماكينة دفع إلكتروني'**
  String get accountFawryMachine;

  /// No description provided for @accountOther.
  ///
  /// In ar, this message translates to:
  /// **'حساب / جهاز آخر'**
  String get accountOther;

  /// No description provided for @categoryRent.
  ///
  /// In ar, this message translates to:
  /// **'إيجار المحل'**
  String get categoryRent;

  /// No description provided for @categoryElectricity.
  ///
  /// In ar, this message translates to:
  /// **'كهرباء ومرافق'**
  String get categoryElectricity;

  /// No description provided for @categoryBuffet.
  ///
  /// In ar, this message translates to:
  /// **'بوفيه وضيافة'**
  String get categoryBuffet;

  /// No description provided for @categoryMaintenance.
  ///
  /// In ar, this message translates to:
  /// **'صيانة وتجهيزات'**
  String get categoryMaintenance;

  /// No description provided for @categoryOther.
  ///
  /// In ar, this message translates to:
  /// **'مصروفات أخرى'**
  String get categoryOther;

  /// No description provided for @quickAddNewMachine.
  ///
  /// In ar, this message translates to:
  /// **'+ إضافة ماكينة / حساب جديد'**
  String get quickAddNewMachine;

  /// No description provided for @machineName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الماكينة / الجهاز / المحفظة'**
  String get machineName;

  /// No description provided for @machineType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الجهاز / الحساب'**
  String get machineType;

  /// No description provided for @provider.
  ///
  /// In ar, this message translates to:
  /// **'مزود الخدمة'**
  String get provider;

  /// No description provided for @openingBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي (ج.م)'**
  String get openingBalance;

  /// No description provided for @currentBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الحالي'**
  String get currentBalance;

  /// No description provided for @saveMachine.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الماكينة'**
  String get saveMachine;

  /// No description provided for @operationType.
  ///
  /// In ar, this message translates to:
  /// **'نوع العملية'**
  String get operationType;

  /// No description provided for @sourceAccount.
  ///
  /// In ar, this message translates to:
  /// **'الماكينة / المحفظة المصدر'**
  String get sourceAccount;

  /// No description provided for @destinationAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب / الدرج المستلم'**
  String get destinationAccount;

  /// No description provided for @grossAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ الإجمالي (ج.م)'**
  String get grossAmount;

  /// No description provided for @commissionAmount.
  ///
  /// In ar, this message translates to:
  /// **'العمولة (ج.م)'**
  String get commissionAmount;

  /// No description provided for @netAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ الصافي (ج.م)'**
  String get netAmount;

  /// No description provided for @customerName.
  ///
  /// In ar, this message translates to:
  /// **'اسم العميل (اختياري)'**
  String get customerName;

  /// No description provided for @customerPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم هاتف العميل (اختياري)'**
  String get customerPhone;

  /// No description provided for @referenceNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم العملية / المرجعي'**
  String get referenceNumber;

  /// No description provided for @expenseCategory.
  ///
  /// In ar, this message translates to:
  /// **'تصنيف المصروفات'**
  String get expenseCategory;

  /// No description provided for @employeeName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الموظف'**
  String get employeeName;

  /// No description provided for @notes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get notes;

  /// No description provided for @submitTransaction.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل المعاملة'**
  String get submitTransaction;

  /// No description provided for @quickPresets.
  ///
  /// In ar, this message translates to:
  /// **'اختصارات مبالغ سريعة'**
  String get quickPresets;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @filter.
  ///
  /// In ar, this message translates to:
  /// **'تصفية'**
  String get filter;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all;

  /// No description provided for @appLanguage.
  ///
  /// In ar, this message translates to:
  /// **'لغة التطبيق'**
  String get appLanguage;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @cancelTransaction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء المعاملة'**
  String get cancelTransaction;

  /// No description provided for @cancelReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء'**
  String get cancelReason;

  /// No description provided for @noTransactions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد معاملات مسجلة'**
  String get noTransactions;

  /// No description provided for @noAccounts.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أجهزة أو حسابات مضافة'**
  String get noAccounts;

  /// No description provided for @requiredField.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get requiredField;

  /// No description provided for @welcomeBack.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بك مجدداً'**
  String get welcomeBack;

  /// No description provided for @signInSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل الدخول لإدارة نقاط البيع وحسابات المحل'**
  String get signInSubtitle;

  /// No description provided for @username.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم'**
  String get username;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get signIn;

  /// No description provided for @registerStorePrompt.
  ///
  /// In ar, this message translates to:
  /// **'تريد تسجيل محل جديد؟ '**
  String get registerStorePrompt;

  /// No description provided for @registerAsManager.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل كمدير محل'**
  String get registerAsManager;

  /// No description provided for @invalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم أو كلمة المرور غير صحيحة'**
  String get invalidCredentials;

  /// No description provided for @connectionResetError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالخادم الرئيسي، يرجى المحاولة لاحقاً.'**
  String get connectionResetError;

  /// No description provided for @financialReportsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقارير المالية والتحليلات'**
  String get financialReportsTitle;

  /// No description provided for @loadingReports.
  ///
  /// In ar, this message translates to:
  /// **'جاري تحميل التقارير المالية...'**
  String get loadingReports;

  /// No description provided for @reportPeriod.
  ///
  /// In ar, this message translates to:
  /// **'فترة التقرير'**
  String get reportPeriod;

  /// No description provided for @selectReportPeriod.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الفترة'**
  String get selectReportPeriod;

  /// No description provided for @reportDateRange.
  ///
  /// In ar, this message translates to:
  /// **'من {start} إلى {end}'**
  String reportDateRange(String start, String end);

  /// No description provided for @periodSummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الفترة المحددة'**
  String get periodSummary;

  /// No description provided for @reportTotalTransactions.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي العمليات'**
  String get reportTotalTransactions;

  /// No description provided for @reportTotalDays.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأيام'**
  String get reportTotalDays;

  /// No description provided for @dailyBreakdown.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل كل يوم'**
  String get dailyBreakdown;

  /// No description provided for @totalEmployeeAdvances.
  ///
  /// In ar, this message translates to:
  /// **'سلف الموظفين'**
  String get totalEmployeeAdvances;

  /// No description provided for @noDailyBreakdown.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات يومية للفترة المحددة'**
  String get noDailyBreakdown;

  /// No description provided for @noDailyBreakdownMessage.
  ///
  /// In ar, this message translates to:
  /// **'جرّب اختيار فترة زمنية أخرى.'**
  String get noDailyBreakdownMessage;

  /// No description provided for @noChannelTransactionsForPeriod.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عمليات قنوات خلال الفترة المحددة.'**
  String get noChannelTransactionsForPeriod;

  /// No description provided for @grossVolume.
  ///
  /// In ar, this message translates to:
  /// **'حجم المبيعات الإجمالي'**
  String get grossVolume;

  /// No description provided for @commissions.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي العمولات'**
  String get commissions;

  /// No description provided for @expenses.
  ///
  /// In ar, this message translates to:
  /// **'المصروفات التشغيلية'**
  String get expenses;

  /// No description provided for @netProfit.
  ///
  /// In ar, this message translates to:
  /// **'صافي الأرباح'**
  String get netProfit;

  /// No description provided for @channelStatistics.
  ///
  /// In ar, this message translates to:
  /// **'إحصائيات القنوات والماكينات'**
  String get channelStatistics;

  /// No description provided for @noChannelTransactions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عمليات للقنوات'**
  String get noChannelTransactions;

  /// No description provided for @noChannelTransactionsMsg.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تسجيل أي عمليات لقنوات المحل اليوم'**
  String get noChannelTransactionsMsg;

  /// No description provided for @transactionsCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد المعاملات'**
  String get transactionsCount;

  /// No description provided for @gross.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get gross;

  /// No description provided for @commission.
  ///
  /// In ar, this message translates to:
  /// **'العمولة'**
  String get commission;

  /// No description provided for @netProfitTrend.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه صافي الأرباح'**
  String get netProfitTrend;

  /// No description provided for @netProfitTrendSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تحليل صافي الأرباح اليومية من الملخص المالي'**
  String get netProfitTrendSubtitle;

  /// No description provided for @noBreakdownData.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نقاط تحليل'**
  String get noBreakdownData;

  /// No description provided for @noBreakdownDataMsg.
  ///
  /// In ar, this message translates to:
  /// **'لا تتوفر بيانات لاتجاه الأرباح لهذه الفترة'**
  String get noBreakdownDataMsg;

  /// No description provided for @dailyRegisterClosing.
  ///
  /// In ar, this message translates to:
  /// **'تقفيل اليومية والدرج'**
  String get dailyRegisterClosing;

  /// No description provided for @loadingShiftClosing.
  ///
  /// In ar, this message translates to:
  /// **'جاري تحميل معاينة وتاريخ تقفيل الشيفت...'**
  String get loadingShiftClosing;

  /// No description provided for @confirmShiftClosing.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد تقفيل الشيفت'**
  String get confirmShiftClosing;

  /// No description provided for @confirmShiftClosingBody.
  ///
  /// In ar, this message translates to:
  /// **'النقدية المتوقعة بالنظام: {expected}\nالمبلغ الفعلي بالدرج: {actual}\nالفارق / العجز: {variance}\n\nهل تريد تأكيد إغلاق تقفيل الشيفت النهائي؟'**
  String confirmShiftClosingBody(
    String expected,
    String actual,
    String variance,
  );

  /// No description provided for @shiftClosingSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تسليم تقفيل الشيفت بنجاح!'**
  String get shiftClosingSuccess;

  /// No description provided for @dailyExpectedCash.
  ///
  /// In ar, this message translates to:
  /// **'النقدية المتوقعة اليوم بالدرج'**
  String get dailyExpectedCash;

  /// No description provided for @accountsMovementSummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخص حركة الحسابات والماكينات'**
  String get accountsMovementSummary;

  /// No description provided for @accountMovementDetails.
  ///
  /// In ar, this message translates to:
  /// **'افتتاحي: {opening} • وارد: +{cashIn} • منصرف: -{cashOut}'**
  String accountMovementDetails(String opening, String cashIn, String cashOut);

  /// No description provided for @expected.
  ///
  /// In ar, this message translates to:
  /// **'المتوقع'**
  String get expected;

  /// No description provided for @physicalCashCount.
  ///
  /// In ar, this message translates to:
  /// **'الجرد الفعلي ومطابقة الدرج'**
  String get physicalCashCount;

  /// No description provided for @actualCashCounted.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ الفعلي الموجود بالدرج (ج.م)'**
  String get actualCashCounted;

  /// No description provided for @closingNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات التقفيل / الشيفت'**
  String get closingNotes;

  /// No description provided for @closingNotesHint.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات اختيارية حول الفروق أو تسليم الشيفت'**
  String get closingNotesHint;

  /// No description provided for @varianceDiscrepancy.
  ///
  /// In ar, this message translates to:
  /// **'الفارق / العجز في الدرج:'**
  String get varianceDiscrepancy;

  /// No description provided for @submitRegisterClosing.
  ///
  /// In ar, this message translates to:
  /// **'تسليم وتقفيل الشيفت'**
  String get submitRegisterClosing;

  /// No description provided for @shiftClosingHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل تقفيلات الشيفت السابقة'**
  String get shiftClosingHistory;

  /// No description provided for @noShiftHistory.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تسجيل أي تقفيلات شيفت سابقاً'**
  String get noShiftHistory;

  /// No description provided for @shiftHistoryDetails.
  ///
  /// In ar, this message translates to:
  /// **'تم التقفيل بواسطة {closedBy} • المتوقع: {expected} • الفعلي: {actual}'**
  String shiftHistoryDetails(String closedBy, String expected, String actual);

  /// No description provided for @loadingDashboard.
  ///
  /// In ar, this message translates to:
  /// **'جاري تحميل لوحة التحكم...'**
  String get loadingDashboard;

  /// No description provided for @cashDrawerLiveBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الفعلي بالدرج الرئيسي'**
  String get cashDrawerLiveBalance;

  /// No description provided for @todayGross.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي اليوم'**
  String get todayGross;

  /// No description provided for @viewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get viewAll;

  /// No description provided for @noRecentTransactions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد معاملات مسجلة اليوم'**
  String get noRecentTransactions;

  /// No description provided for @transactionHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل المعاملات'**
  String get transactionHistory;

  /// No description provided for @loadingTransactionHistory.
  ///
  /// In ar, this message translates to:
  /// **'جاري تحميل سجل المعاملات...'**
  String get loadingTransactionHistory;

  /// No description provided for @noTransactionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد معاملات'**
  String get noTransactionsTitle;

  /// No description provided for @noTransactionsMsg.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بتسجيل المبيعات اليومية والمصروفات'**
  String get noTransactionsMsg;

  /// No description provided for @newEntry.
  ///
  /// In ar, this message translates to:
  /// **'معاملة جديدة'**
  String get newEntry;

  /// No description provided for @transactionDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المعاملة'**
  String get transactionDetails;

  /// No description provided for @targetAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب المستهدف'**
  String get targetAccount;

  /// No description provided for @treasuryImpact.
  ///
  /// In ar, this message translates to:
  /// **'التأثير على الخزينة'**
  String get treasuryImpact;

  /// No description provided for @incomeSale.
  ///
  /// In ar, this message translates to:
  /// **'إيراد / مبيعات'**
  String get incomeSale;

  /// No description provided for @accountType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحساب'**
  String get accountType;

  /// No description provided for @currentLiveBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الفعلي الحالي'**
  String get currentLiveBalance;

  /// No description provided for @activeStatus.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get activeStatus;

  /// No description provided for @inactiveStatus.
  ///
  /// In ar, this message translates to:
  /// **'غير نشط'**
  String get inactiveStatus;

  /// No description provided for @typeLabel.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get typeLabel;

  /// No description provided for @providerLabel.
  ///
  /// In ar, this message translates to:
  /// **'المزود'**
  String get providerLabel;

  /// No description provided for @addShopAccount.
  ///
  /// In ar, this message translates to:
  /// **'إضافة حساب / ماكينة جديدة'**
  String get addShopAccount;

  /// No description provided for @accountNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: درج النقدية الرئيسي، محفظة فودافون 010...'**
  String get accountNameHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
