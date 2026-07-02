import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/team_model.dart';

class FirestoreService {
  final CollectionReference teamCollection = FirebaseFirestore.instance
      .collection("piala_dunia");

  // Mengambil stream data tim (Realtime)
  Stream<List<TeamModel>> getTeams() {
    return teamCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return TeamModel.fromJson(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Menambah data tim baru
  Future<void> addTeam(TeamModel team) async {
    await teamCollection.add(team.toJson());
  }

  // Memperbarui data tim yang sudah ada
  Future<void> updateTeam(TeamModel team) async {
    await teamCollection.doc(team.id).update(team.toJson());
  }

  // Menghapus data tim berdasarkan ID
  Future<void> deleteTeam(String id) async {
    await teamCollection.doc(id).delete();
  }
}
