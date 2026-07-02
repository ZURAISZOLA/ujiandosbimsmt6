class TeamModel {
  String? id;
  int idTim;
  String namaTim;
  String grup;
  int poin;
  String pelatih;

  TeamModel({
    this.id,
    required this.idTim,
    required this.namaTim,
    required this.grup,
    required this.poin,
    required this.pelatih,
  });

  Map<String, dynamic> toJson() {
    return {
      "id_tim": idTim,
      "nama_tim": namaTim,
      "grup": grup,
      "poin": poin,
      "pelatih": pelatih,
    };
  }

  factory TeamModel.fromJson(Map<String, dynamic> json, String id) {
    return TeamModel(
      id: id,
      idTim: json["id_tim"] ?? 0,
      namaTim: json["nama_tim"] ?? '',
      grup: json["grup"] ?? '',
      poin: json["poin"] ?? 0,
      pelatih: json["pelatih"] ?? '',
    );
  }
}
