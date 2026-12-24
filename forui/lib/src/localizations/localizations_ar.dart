// dart format off
// coverage:ignore-file


// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class FLocalizationsAr extends FLocalizations {
  FLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get barrierLabel => 'خلفية';

  @override
  String barrierOnTapHint(String modalRouteContentName) {
    return 'إغلاق \"$modalRouteContentName\"';
  }

  @override
  String get autocompleteNoResults => 'لم يتم العثور على أي تطابقات.';

  @override
  String autocompleteResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة متوفرة',
      few: '$count نتائج متوفرة',
      two: 'نتيجتان متوفرتان',
      one: 'نتيجة واحدة متوفرة',
    );
    return '$_temp0';
  }

  @override
  String autocompleteSuggestion(String suggestion) {
    return 'اقتراح: $suggestion';
  }

  @override
  String bottomNavigationBarTabSemanticsLabel(int tabIndex, int tabCount) {
    return 'علامة التبويب $tabIndex من $tabCount';
  }

  @override
  String get breadcrumbCollapsedSemanticsLabel => 'المزيد';

  @override
  String get calendarNextMonthSemanticsLabel => 'الشهر التالي';

  @override
  String get calendarNextYearSemanticsLabel => 'السنة التالية';

  @override
  String get calendarNextYearsSemanticsLabel => 'السنوات التالية';

  @override
  String get calendarPreviousMonthSemanticsLabel => 'الشهر السابق';

  @override
  String get calendarPreviousYearSemanticsLabel => 'السنة السابقة';

  @override
  String get calendarPreviousYearsSemanticsLabel => 'السنوات السابقة';

  @override
  String get calendarShowDaysSemanticsHint => 'إظهار الأيام';

  @override
  String get calendarShowMonthPickerSemanticsHint => 'إظهار أداة اختيار الشهر';

  @override
  String get calendarShowMonthYearPickerSemanticsHint => 'إظهار أداة اختيار الشهر والسنة';

  @override
  String get calendarShowYearPickerSemanticsHint => 'إظهار أداة اختيار السنة';

  @override
  String get calendarTodaySemanticsLabel => 'اليوم';

  @override
  String get contextMenuSemanticsLabel => 'قائمة السياق';

  @override
  String get dateFieldHint => 'اختر تاريخًا';

  @override
  String get dateFieldInvalidDateError => 'تاريخ غير صالح.';

  @override
  String get shortDateSeparator => '‏/';

  @override
  String get shortDateSuffix => '';

  @override
  String get dateTimePickerToday => 'اليوم';

  @override
  String get dialogSemanticsLabel => 'مربع حوار';

  @override
  String get headerBackSemanticsLabel => 'رجوع';

  @override
  String get headerCloseSemanticsLabel => 'إغلاق';

  @override
  String paginationPageSemanticsLabel(int page) {
    return 'الصفحة $page';
  }

  @override
  String get paginationPreviousSemanticsLabel => 'الصفحة السابقة';

  @override
  String get paginationNextSemanticsLabel => 'الصفحة التالية';

  @override
  String get popoverSemanticsLabel => 'نافذة منبثقة';

  @override
  String get progressSemanticsLabel => 'جاري التحميل';

  @override
  String get multiSelectHint => 'حدد العناصر';

  @override
  String get multiSelectTagSemanticsLabel => 'إزالة';

  @override
  String get selectHint => 'حدد عنصرًا';

  @override
  String get selectSearchHint => 'بحث';

  @override
  String get selectNoResults => 'لا توجد نتائج مطابقة.';

  @override
  String selectResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة متوفرة',
      few: '$count نتائج متوفرة',
      two: 'نتيجتان متوفرتان',
      one: 'نتيجة واحدة متوفرة',
    );
    return '$_temp0';
  }

  @override
  String get selectScrollUpSemanticsLabel => 'التمرير لأعلى';

  @override
  String get selectScrollDownSemanticsLabel => 'التمرير لأسفل';

  @override
  String get sheetSemanticsLabel => 'بطاقة';

  @override
  String get sliderSwitchThumbsSemanticsHint => 'انقر نقرًا مزدوجًا للتبديل بين المقبضين';

  @override
  String get sliderSelectMinThumbSemanticsLabel => 'تحديد مقبض الحد الأدنى';

  @override
  String get sliderSelectMaxThumbSemanticsLabel => 'تحديد مقبض الحد الأقصى';

  @override
  String sliderMinSemanticsValue(String value) {
    return 'الحد الأدنى، $value';
  }

  @override
  String sliderMaxSemanticsValue(String value) {
    return 'الحد الأقصى، $value';
  }

  @override
  String get textFieldEmailLabel => 'البريد الإلكتروني';

  @override
  String get textFieldClearButtonSemanticsLabel => 'مسح';

  @override
  String get passwordFieldLabel => 'كلمة المرور';

  @override
  String get passwordFieldObscureTextButtonSemanticsLabel => 'إخفاء كلمة المرور';

  @override
  String get passwordFieldUnobscureTextButtonSemanticsLabel => 'إظهار كلمة المرور';

  @override
  String get timeFieldTimeSeparator => ':';

  @override
  String get timeFieldPeriodSeparator => ' ';

  @override
  String get timeFieldSuffix => '';

  @override
  String get timeFieldHint => 'اختر وقتًا';

  @override
  String get timeFieldInvalidDateError => 'وقت غير صالح.';

  @override
  String get timePickerHourSemanticsLabel => 'ساعة';

  @override
  String get timePickerMinuteSemanticsLabel => 'دقيقة';
}
