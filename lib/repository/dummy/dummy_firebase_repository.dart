import 'package:cloud_firestore/cloud_firestore.dart';

import '../../helpers/location_helper.dart';
import '../../models/recording_session_model.dart';

Future<void> deleteDummyRecordingSessions() async {
  QuerySnapshot querySnapshot =
      await FirebaseFirestore.instance.collection('recordings').where('userID', isEqualTo: 'dummy_user_id').get();
  for (var doc in querySnapshot.docs) {
    doc.reference.delete();
  }
}

Future<void> generateAndAddDummyRecordingSessions(int noSessions) async {
  List<RecordingSessionModel> sessions = generateDummyRecordingSessions(noSessions);
  for (var session in sessions) {
    FirebaseFirestore.instance.collection('recordings').add(session.toMap());
  }
}
