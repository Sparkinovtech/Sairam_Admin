import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sairam_main_admin/test/model/night_stay_student.dart';

class NightStayProvider {
  // Single source of truth: the Firestore collection stream
  Stream<List<NightStayStudent>> get studentsStream {
    return FirebaseFirestore.instance
        .collection('night_stay_requests')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NightStayStudent.fromFirestore(doc.data()))
              .toList(),
        );
  }
}
