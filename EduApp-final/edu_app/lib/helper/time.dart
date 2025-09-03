import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

String formatTimestamp(Timestamp timestamp) {
  DateTime dateTime = timestamp.toDate();
  DateTime now = DateTime.now();
  Duration diff = now.difference(dateTime);

  if (diff.inSeconds < 60) {
    return 'Few seconds ago';
  } else if (diff.inMinutes < 60) {
    return '${diff.inMinutes} min ago';
  } else if (diff.inHours < 24) {
    return '${diff.inHours}h ago';
  } else {
    return DateFormat('d. M. y.').format(dateTime);
  }
}
