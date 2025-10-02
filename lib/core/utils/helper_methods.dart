MapEntry<String, DateTime>? getNextPrayer(Map<String, DateTime> prayerTimes) {
  final now = DateTime.now();
  for (final entry in prayerTimes.entries) {
    if (entry.value.isAfter(now)) {
      return entry; // first prayer after now
    }
  }
  return null; // all prayers done for today
}

String formatDuration(Duration diff) {
  final hours = diff.inHours;
  final minutes = diff.inMinutes % 60;
  if (hours > 0) {
    return "$hours hour${hours > 1 ? 's' : ''} ${minutes > 0 ? '$minutes minute${minutes > 1 ? 's' : ''}' : ''}";
  } else {
    return "$minutes minute${minutes > 1 ? 's' : ''}";
  }
}