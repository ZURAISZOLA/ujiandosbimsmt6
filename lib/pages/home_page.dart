import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/team_model.dart';

final FirestoreService firestoreService = FirestoreService();

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Variabel untuk menyimpan kata kunci pencarian
  String searchQuery = "";

  // Fungsi untuk menampilkan Dialog Form (Bisa untuk Tambah maupun Edit Data)
  void showTeamDialog(BuildContext context, {TeamModel? team}) {
    final isEdit = team != null;

    final idTimController = TextEditingController(
      text: isEdit ? team.idTim.toString() : '',
    );
    final namaTimController = TextEditingController(
      text: isEdit ? team.namaTim : '',
    );
    final grupController = TextEditingController(text: isEdit ? team.grup : '');
    final poinController = TextEditingController(
      text: isEdit ? team.poin.toString() : '',
    );
    final pelatihController = TextEditingController(
      text: isEdit ? team.pelatih : '',
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            isEdit ? "⚽ Ubah Data Tim" : "⚽ Tambah Data Tim",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: idTimController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "ID Tim (Primary Key / Angka)",
                  ),
                  enabled: !isEdit,
                ),
                TextField(
                  controller: namaTimController,
                  decoration: const InputDecoration(
                    labelText: "Nama Negara / Tim",
                  ),
                ),
                TextField(
                  controller: grupController,
                  maxLength: 1,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: "Grup (Contoh: A, B, C)",
                  ),
                ),
                TextField(
                  controller: poinController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Jumlah Poin"),
                ),
                TextField(
                  controller: pelatihController,
                  decoration: const InputDecoration(labelText: "Nama Pelatih"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff2563EB),
              ),
              onPressed: () async {
                if (idTimController.text.isEmpty ||
                    namaTimController.text.isEmpty ||
                    grupController.text.isEmpty ||
                    poinController.text.isEmpty ||
                    pelatihController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Semua kolom harus diisi!"),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                final inputIdTim = int.parse(idTimController.text);

                if (!isEdit) {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) =>
                        const Center(child: CircularProgressIndicator()),
                  );

                  final cekData = await firestoreService.teamCollection
                      .where("id_tim", isEqualTo: inputIdTim)
                      .get();

                  Navigator.pop(context);

                  if (cekData.docs.isNotEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "ID Tim $inputIdTim sudah digunakan oleh tim lain!",
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                }

                TeamModel dataTim = TeamModel(
                  id: isEdit ? team.id : null,
                  idTim: inputIdTim,
                  namaTim: namaTimController.text,
                  grup: grupController.text,
                  poin: int.parse(poinController.text),
                  pelatih: pelatihController.text,
                );

                try {
                  if (isEdit) {
                    await firestoreService.updateTeam(dataTim);
                  } else {
                    await firestoreService.addTeam(dataTim);
                  }
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isEdit
                            ? "Berhasil memperbarui data!"
                            : "Berhasil menyimpan data!",
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Gagal memproses data: $e"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text(
                isEdit ? "Simpan Perubahan" : "Tambah",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F7FC),
      appBar: AppBar(
        backgroundColor: const Color(0xff2563EB),
        elevation: 0,
        title: const Text(
          "⚽ World Cup Manager",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff2563EB),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => showTeamDialog(context),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            // PERBAIKAN: Hubungkan TextField dengan setState untuk memperbarui pencarian
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value
                        .toLowerCase(); // Update kata kunci pencarian
                  });
                },
                decoration: InputDecoration(
                  hintText: "Cari Tim...",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              searchQuery = "";
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<List<TeamModel>>(
                stream: firestoreService.getTeams(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text("Terjadi Error"));
                  }

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final allTeams = snapshot.data!;

                  // PERBAIKAN LOGIKA: Saring list tim berdasarkan nama_tim atau nama pelatih
                  final filteredTeams = allTeams.where((team) {
                    final matchNama = team.namaTim.toLowerCase().contains(
                      searchQuery,
                    );
                    final matchPelatih = team.pelatih.toLowerCase().contains(
                      searchQuery,
                    );
                    return matchNama || matchPelatih;
                  }).toList();

                  if (filteredTeams.isEmpty) {
                    return const Center(child: Text("Tim tidak ditemukan"));
                  }

                  return ListView.builder(
                    itemCount: filteredTeams.length,
                    itemBuilder: (context, index) {
                      final team = filteredTeams[index];
                      return cardTeam(context, team);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget cardTeam(BuildContext context, TeamModel team) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Color(0xff2563EB),
                  child: Icon(Icons.sports_soccer, color: Colors.white),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        team.namaTim,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      Text(
                        "Grup ${team.grup} (ID: ${team.idTim})",
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "${team.poin} Poin",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              "Pelatih : ${team.pelatih}",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                  onPressed: () => showTeamDialog(context, team: team),
                  icon: const Icon(Icons.edit, color: Colors.white),
                  label: const Text(
                    "Edit",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () async {
                    if (team.id != null) {
                      await firestoreService.deleteTeam(team.id!);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Data tim berhasil dihapus!"),
                          backgroundColor: Colors.blueGrey,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.delete, color: Colors.white),
                  label: const Text(
                    "Delete",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
