class FormattedError {
  final String title;
  final String message;

  const FormattedError({required this.title, required this.message});
}

class ErrorFormatter {
  ErrorFormatter._();

  static FormattedError format(String rawError, bool isArabic) {
    final lower = rawError.toLowerCase();

    if (lower.contains('cannot decommission account') || lower.contains('non-zero balance')) {
      return FormattedError(
        title: isArabic ? 'تعذر حذف الحساب' : 'Cannot Delete Account',
        message: isArabic
            ? 'لا يمكن حذف هذا الحساب لأن رصيده الحالي ليس صفراً. يرجى تحويل أو سحب جميع المبالغ المتبقية ليصبح الرصيد 0.00 ج.م أولاً.'
            : 'This account cannot be deleted because its balance is not zero. Please transfer or clear all remaining funds to 0.00 EGP first.',
      );
    }

    if (lower.contains('selected account must be a pos machine') || lower.contains('must be a pos')) {
      return FormattedError(
        title: isArabic ? 'نوع الحساب غير مطابق' : 'Invalid Account Type',
        message: isArabic
            ? 'الحساب المحدد ليس ماكينة POS معتمدة. يرجى اختيار ماكينة فوري أو أمان معتمدة من الخيارات المتاحة.'
            : 'The selected account is not a valid POS machine. Please select a valid Fawry or Aman machine.',
      );
    }

    if (lower.contains('insufficient balance') || lower.contains('not enough balance') || lower.contains('exceeds balance')) {
      return FormattedError(
        title: isArabic ? 'رصيد غير كافٍ' : 'Insufficient Balance',
        message: isArabic
            ? 'الرصيد المتاح في الحساب المحدد غير كافٍ لإتمام هذه المعاملة. يرجى مراجعة المبلغ المدخل أو تغذية رصيد الحساب.'
            : 'The available balance in the selected account is insufficient for this transaction. Please review the amount or top up the account.',
      );
    }

    if (lower.contains('drawer account required') || lower.contains('invalid drawer')) {
      return FormattedError(
        title: isArabic ? 'حساب الدرج مطلوب' : 'Cash Drawer Required',
        message: isArabic
            ? 'يرجى اختيار درج النقدية المعتمد لإتمام المعاملة المالية.'
            : 'Please select a valid Cash Drawer account to complete this transaction.',
      );
    }

    if (lower.contains('invalid username or password') || lower.contains('unauthorized') || lower.contains('401')) {
      return FormattedError(
        title: isArabic ? 'خطأ في تسجيل الدخول' : 'Authentication Error',
        message: isArabic
            ? 'اسم المستخدم أو كلمة المرور غير صحيحة. يرجى التأكد من البيانات والتحقق من طريقة الكتابة.'
            : 'Invalid username or password. Please verify your credentials and try again.',
      );
    }

    if (lower.contains('already taken') || lower.contains('already exists') || lower.contains('duplicate')) {
      return FormattedError(
        title: isArabic ? 'اسم المستخدم مستخدم بالفعل' : 'Username Taken',
        message: isArabic
            ? 'اسم المستخدم مدخل سابقاً في النظام. يرجى اختيار اسم مستخدم آخر.'
            : 'This username is already taken. Please choose a different username.',
      );
    }

    if (lower.contains('pending platform admin approval') || lower.contains('pending approval')) {
      return FormattedError(
        title: isArabic ? 'في انتظار الموافقة' : 'Pending Approval',
        message: isArabic
            ? 'تم تسجيل طلبك بنجاح، والحساب حالياً في انتظار موافقة إدارة النظام لتفعيله.'
            : 'Your request has been submitted successfully and is currently pending platform admin approval.',
      );
    }

    if (lower.contains('connection reset') ||
        lower.contains('socketexception') ||
        lower.contains('connection error') ||
        lower.contains('timeout') ||
        lower.contains('server connection reset')) {
      return FormattedError(
        title: isArabic ? 'تعذر الاتصال بالخادم' : 'Connection Error',
        message: isArabic
            ? 'تعذر الاتصال بخادم النظام. يرجى التحقق من اتصال الإنترنت والمحاولة مرة أخرى.'
            : 'Unable to connect to the server. Please check your internet connection and try again.',
      );
    }

    String cleanMsg = rawError
        .replaceAll(RegExp(r'^(Exception|Failure|DioException|ServerFailure|ValidationFailure):\s*', caseSensitive: false), '')
        .trim();

    return FormattedError(
      title: isArabic ? 'تنبيه من النظام' : 'System Notice',
      message: cleanMsg.isNotEmpty ? cleanMsg : (isArabic ? 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.' : 'An unexpected error occurred. Please try again.'),
    );
  }
}
