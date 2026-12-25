import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:compscitrail/models/app_user.dart';

class UserService{
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Future<void>upadteOwnProfile(AppUser user )async{
    await _db.collection('users').doc(user.uid).update(user.toProfileUpdate());
  }
  Stream<List<AppUser>> watchAllUsers({String query = ''}) {
    final q = query.trim().toLowerCase();
    return _db.collection('users').orderBy('email').snapshots().map((snap) {
      return snap.docs
          .map((d) => AppUser.fromMap(d.id, d.data()))
          .where((u) =>
      q.isEmpty ||
          u.email.toLowerCase().contains(q) ||
          u.displayName.toLowerCase().contains(q) ||
          u.role.name.contains(q))
          .toList();
    });
  }
  Future<void>setAccountStatus(String uid , AccountStatus status)async{
    await _db.collection('users').doc(uid).update({'status' : status.name});
  }
}