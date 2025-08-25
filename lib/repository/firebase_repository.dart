import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:intl/intl.dart';
import 'package:noise_map/models/tag_model.dart';

import '../models/filter_model.dart';
import '../models/period_model.dart';
import '../models/recording_session_model.dart';
import '../models/reward_model.dart';

const bool enableDummyData = false;

Future<List<DocumentSnapshot<Map<String, dynamic>>>> getNearbyRecordings(GeoFirePoint center, double radius) async {
  final collectionReference = FirebaseFirestore.instance.collection('recordings');
  final GeoCollectionReference<Map<String, dynamic>> geoCollection = GeoCollectionReference(collectionReference);

  final recordingsDocs = geoCollection.fetchWithin(
    center: center,
    radiusInKm: 0.5, //
    field: 'geo', //
    geopointFrom: (data) => data['geo']['geopoint'] as GeoPoint, //
  );

  return recordingsDocs;
}

Future<void> saveRecording(RecordingSessionModel recordingSessionModel) async {
  // Save the recording session to Firestore
  await FirebaseFirestore.instance.collection('recordings').add(recordingSessionModel.toMap());

  // Update user progress after saving the recording
  await updateUserProgressAfterRecording(recordingSessionModel);
}

Future<void> updateUserProgressAfterRecording(RecordingSessionModel recordingSessionModel) async {
  final uid = recordingSessionModel.userID;
  final dateFormat = DateFormat('yyyy-MM-dd');
  final recordingDate = recordingSessionModel.dateTime;
  final period = Period.getPeriodNameFromDateTime(recordingDate);
  final formattedDate = dateFormat.format(recordingDate);
  final todayFormatted = dateFormat.format(DateTime.now());

  if (formattedDate != todayFormatted) {
    // Only update progress for recordings made today
    return;
  }

  final progressRef = FirebaseFirestore.instance.collection('user_progress').doc(uid);
  final progressDoc = await progressRef.get();

  Map<String, dynamic> progressData;
  if (progressDoc.exists) {
    progressData = progressDoc.data()!;
  } else {
    // Initialize progress if not exists
    progressData = {
      'points': 0,
      'claimedToday': {
        'morning': false,
        'afternoon': false,
        'evening': false,
        'night': false,
      },
    };
  }

  // If the period for today hasn't been claimed, update progress
  if (progressData['claimedToday']?[period] == false) {
    progressData['claimedToday'][period] = true;

    // Update total points and weekly points
    progressData['points'] = (progressData['points'] ?? 0) + 1;
    progressData['weeklyPoints'] = (progressData['weeklyPoints'] ?? 0) + 1;

    await progressRef.set(progressData);
  } else {
    // Already claimed, just update claimedToday for consistency
    await progressRef.set(progressData);
  }
}

Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> getDataByFilter(FilterModel filter) async {
  var recordingsDocs = await getRecordingsSnapshot();

  if (filter.showOnlyMyRecordings) {
    recordingsDocs = filterByUserRecordings(recordingsDocs);
  }

  recordingsDocs = filterByDateRange(filter, recordingsDocs);
  recordingsDocs = filterByTimeOfDayRange(filter, recordingsDocs);
  recordingsDocs = filterByTag(filter, recordingsDocs);

  return recordingsDocs;
}

Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> getRecordingsSnapshot() async {
  final snapshot = await FirebaseFirestore.instance.collection('recordings').get();
  if (!enableDummyData) {
    return filterByDummyRecordings(snapshot.docs);
  }
  return snapshot.docs;
}

List<QueryDocumentSnapshot<Map<String, dynamic>>> filterByDummyRecordings(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
  docs = docs.where(
    (doc) {
      final data = doc.data();
      return data['userID'] != 'dummy_user_id';
    },
  ).toList();
  return docs;
}

List<QueryDocumentSnapshot<Map<String, dynamic>>> filterByUserRecordings(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
  docs = docs.where(
    (doc) {
      final data = doc.data();
      return data['userID'] == FirebaseAuth.instance.currentUser!.uid;
    },
  ).toList();
  return docs;
}

List<QueryDocumentSnapshot<Map<String, dynamic>>> filterByDateRange(
  FilterModel filter,
  List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
) {
  DateTime now = DateTime.now();
  switch (filter.dateRange) {
    case DateRangeEnum.pastDay:
      docs = docs.where(
        (doc) {
          final data = doc.data();
          final recordingDate = (data['dateTime'] as Timestamp).toDate();
          return now.difference(recordingDate).inHours <= 24;
        },
      ).toList();
      break;
    case DateRangeEnum.pastWeek:
      docs = docs.where(
        (doc) {
          final data = doc.data();
          final recordingDate = (data['dateTime'] as Timestamp).toDate();
          return now.difference(recordingDate).inDays <= 7;
        },
      ).toList();
      break;
    case DateRangeEnum.pastMonth:
      docs = docs.where(
        (doc) {
          final data = doc.data();
          final recordingDate = (data['dateTime'] as Timestamp).toDate();
          return now.difference(recordingDate).inDays <= 30;
        },
      ).toList();
      break;
    case DateRangeEnum.allTime:
      break;
  }
  return docs;
}

List<QueryDocumentSnapshot<Map<String, dynamic>>> filterByTimeOfDayRange(
  FilterModel filter,
  List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
) {
  switch (filter.timeOfDayRange) {
    case TimeOfDayRangeEnum.morning:
      docs = docs.where(
        (doc) {
          final data = doc.data();
          final recordingDate = (data['dateTime'] as Timestamp).toDate();
          return recordingDate.hour >= 6 && recordingDate.hour < 12;
        },
      ).toList();
      break;
    case TimeOfDayRangeEnum.afternoon:
      docs = docs.where(
        (doc) {
          final data = doc.data();
          final recordingDate = (data['dateTime'] as Timestamp).toDate();
          return recordingDate.hour >= 12 && recordingDate.hour < 18;
        },
      ).toList();
      break;
    case TimeOfDayRangeEnum.evening:
      docs = docs.where(
        (doc) {
          final data = doc.data();
          final recordingDate = (data['dateTime'] as Timestamp).toDate();
          return recordingDate.hour >= 18 && recordingDate.hour < 24;
        },
      ).toList();
      break;
    case TimeOfDayRangeEnum.night:
      docs = docs.where(
        (doc) {
          final data = doc.data();
          final recordingDate = (data['dateTime'] as Timestamp).toDate();
          return recordingDate.hour >= 0 && recordingDate.hour < 6;
        },
      ).toList();
      break;
    case TimeOfDayRangeEnum.wholeDay:
      break;
    default:
      break;
  }
  return docs;
}

List<QueryDocumentSnapshot<Map<String, dynamic>>> filterByTag(
  FilterModel filter,
  List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
) {
  if (filter.tag.toStringReadable() == '' || filter.tag.toStringReadable() == 'any') {
    return docs;
  }

  docs = docs.where(
    (doc) {
      final data = doc.data();
      final String tag = ((data['tag'] ?? '') as String?) ?? '';
      return tag == filter.tag.toStringReadable();
    },
  ).toList();
  return docs;
}

int calculateUserProgressPointsForRecordings(List<QueryDocumentSnapshot<Map<String, dynamic>>> recordingsDocs) {
  if (recordingsDocs.isEmpty) {
    return 0;
  }

  final DateFormat dateFormat = DateFormat('yyyy-MM-dd');
  final Map<String, Set<String>> pointsByDay = {};

  for (var recordingDoc in recordingsDocs) {
    final DateTime recordingDate = recordingDoc['dateTime'].toDate();
    final String period = Period.getPeriodNameFromDateTime(recordingDate);
    final String formattedDate = dateFormat.format(recordingDate);
    pointsByDay.putIfAbsent(formattedDate, () => {});
    pointsByDay[formattedDate]!.add(period);
  }

  return pointsByDay.values.fold<int>(0, (result, periods) => result + periods.length);
}

Future<UserProgress> calculateUserProgress() async {
  // custom code trace
  final Trace trace = FirebasePerformance.instance.newTrace('calculateUserProgress');
  trace.start();

  UserProgress userProgress = UserProgress(
    points: 0,
    claimedToday: {
      'morning': false,
      'afternoon': false,
      'evening': false,
      'night': false,
    },
  );

  // If anonymous user, return empty progress
  if (FirebaseAuth.instance.currentUser == null) {
    return userProgress;
  }

  if (FirebaseAuth.instance.currentUser!.isAnonymous) {
    return userProgress;
  }

  final String uid = FirebaseAuth.instance.currentUser!.uid;
  final progressDoc = await FirebaseFirestore.instance.collection('user_progress').doc(uid).get();
  if (progressDoc.exists) {
    final data = progressDoc.data();
    if (data != null) {
      trace.stop();
      return UserProgress.fromMap(data);
    }
  }

  // Get recordings of the current user
  var recordingsDocs = await getRecordingsSnapshot();
  recordingsDocs = filterByUserRecordings(recordingsDocs);

  // Calculate points for each period per day
  userProgress.points = calculateUserProgressPointsForRecordings(recordingsDocs);

  // Mark claimed periods for today
  final DateFormat dateFormat = DateFormat('yyyy-MM-dd');
  for (var recordingDoc in recordingsDocs) {
    final DateTime recordingDate = recordingDoc['dateTime'].toDate();
    final String period = Period.getPeriodNameFromDateTime(recordingDate);
    final String formattedDate = dateFormat.format(recordingDate);
    if (formattedDate == dateFormat.format(DateTime.now())) {
      userProgress.claimedToday[period] = true;
    }
  }

  bool isTester = FirebaseAuth.instance.currentUser?.email == 'bogdanpielemail@gmail.com';
  if (isTester) {
    userProgress.points += 0;
  }

  // Save calculated progress to Firestore
  await FirebaseFirestore.instance.collection('user_progress').doc(uid).set(userProgress.toMap());

  trace.stop();
  return userProgress;
}

Future<int> calculateWeeklyProgress() async {
  // If anonymous user, return 0
  if (FirebaseAuth.instance.currentUser == null || FirebaseAuth.instance.currentUser!.isAnonymous) {
    return 0;
  }

  // Check if weekly points are already stored in Firestore
  final Trace trace = FirebasePerformance.instance.newTrace('calculateWeeklyProgress');
  trace.start();
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  final progressDoc = await FirebaseFirestore.instance.collection('user_progress').doc(uid).get();
  if (progressDoc.exists) {
    final data = progressDoc.data();
    if (data != null && data.containsKey('weeklyPoints')) {
      final weeklyPoints = data['weeklyPoints'];
      if (weeklyPoints is int) {
        trace.stop();
        return weeklyPoints;
      }
    }
  }

  // Fallback: calculate weekly points as before
  var recordingsDocs = await getRecordingsSnapshot();
  recordingsDocs = filterByUserRecordings(recordingsDocs);

  // Find the most recent Monday
  final DateTime now = DateTime.now();
  final int daysSinceMonday = now.weekday == DateTime.monday ? 0 : (now.weekday - DateTime.monday);
  final DateTime monday = DateTime(now.year, now.month, now.day - daysSinceMonday);

  // Filter recordings from this Monday up to today (inclusive)
  List<QueryDocumentSnapshot<Map<String, dynamic>>> weeklyRecordings = recordingsDocs.where((doc) {
    final DateTime recordingDate = doc['dateTime'].toDate();
    return
        // Is from this Monday
        recordingDate.isAtSameMomentAs(monday) ||
            // Or is between Tuesday and today (inclusive)
            (recordingDate.isAfter(monday) && recordingDate.isBefore(now.add(const Duration(days: 1))));
  }).toList();

  // Calculate weekly points using the shared logic
  int result = calculateUserProgressPointsForRecordings(weeklyRecordings);

  // Save the calculated weekly points to Firestore (since it didn't exist before)
  await FirebaseFirestore.instance.collection('user_progress').doc(uid).set({
    'weeklyPoints': result,
  }, SetOptions(merge: true));

  trace.stop();
  return result;
}
