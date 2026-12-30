import '../domain/models.dart';

String formatFareAmount(double amount) {
  return amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toString();
}

String formatFareDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String formatRecordedFare(Fare fare) {
  return 'ETB ${formatFareAmount(fare.amountEtb)} · '
      'Recorded fare · '
      'Recorded ${formatFareDate(fare.checkedOn)}';
}
