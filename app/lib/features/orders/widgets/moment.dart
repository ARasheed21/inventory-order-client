import 'package:flutter/material.dart';

import 'package:core/core.dart';

/// The date and time of [moment] in the phone's time zone and clock format.
String formatMoment(BuildContext context, DateTime moment) {
  final MaterialLocalizations format = MaterialLocalizations.of(context);
  final DateTime local = moment.toLocal();
  return AppStrings.orders.moment(
    format.formatShortDate(local),
    format.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    ),
  );
}
