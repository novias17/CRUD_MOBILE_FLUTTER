import 'package:flutter/material.dart';
import 'dart:ui';
import 'globals.dart';
import 'member.dart'; 
import 'entri_member.dart';
import 'cetak_member.dart';

extension on String {
  String toIndonesianDate() {
    var nmBulan = [
      "", "Januari", "Februari", "Maret", "April", "Mei", "Juni",
      "Juli", "Agustus", "September", "Oktober", "November", "Desember",
    ];
    var komponen = split("-");
    var thn = int.parse(komponen[0]);
    var bln = nmBulan[int.parse(komponen[1])];
    var tgl = int.parse(komponen[2]);
    return "$tgl $bln $thn";
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    scrollBehavior: MaterialScrollBehavior().copyWith(
      dragDevices: {
        PointerDeviceKind.mouse,
        PointerDeviceKind.touch,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      },
    ),
    home: const Home(),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State createState() => HomeState();
}

class HomeState extends State<Home> {
  Future inisialisasi() async {
    await getIp().then((value) => ip = value);
  }

  @override
  void initState() {
    super.initState();
    inisialisasi();
  }

  @override
  Widget build(BuildContext context) {
    var memberClass = Member(); 
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Data Member Gym"),
            Row(
              children: [
                IconButton(
                  onPressed: () async {
                    final pesan = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => EntriMember()),
                    );
                    if (context.mounted && pesan != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(pesan), duration: const Duration(seconds: 1)),
                      );
                      setState(() {}); 
                    }
                  },
                  tooltip: "Tambah member baru",
                  icon: const Icon(Icons.person_add),
                ),
                IconButton(
                  onPressed: () => setState(() {}),
                  tooltip: "Refresh data",
                  icon: const Icon(Icons.refresh),
                ),
                IconButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CetakMember()),
                  ),
                  tooltip: "Cetak laporan",
                  icon: const Icon(Icons.print),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: FutureBuilder(
          future: memberClass.tampil(context),
          builder: (_, snapshot) => switch (null) {
            _ when snapshot.hasData && (snapshot.data as List).isNotEmpty => InteractiveViewer(
              constrained: false,
              scaleEnabled: false,
              child: SizedBox(
              // Mengambil lebar layar penuh berdasarkan context
              width: MediaQuery.of(context).size.width,
              child: DataTable(
                showCheckboxColumn: false,
                dataRowMaxHeight: 90.0,
                headingTextStyle: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                columns: [
                  DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text("Aksi", textAlign: TextAlign.center),
                  ),
                  DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text("Foto", textAlign: TextAlign.center),
                  ),
                  DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text("ID Member", textAlign: TextAlign.center),
                  ),
                  DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text("Nama", textAlign: TextAlign.center),
                  ),
                  DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text("Paket", textAlign: TextAlign.center),
                  ),
                  DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text("Tgl Daftar", textAlign: TextAlign.center),
                  ),
                  DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text("No HP", textAlign: TextAlign.center),
                  ),
                  DataColumn(
                    headingRowAlignment: MainAxisAlignment.center,
                    label: Text("Status", textAlign: TextAlign.center),
                  ),
                ],
                rows: daftarMember.map((m) {
                  var bgBaris = switch (m.paketGym) {
                    "Tahunan" => Colors.orange[100],
                    "Bulanan" => Colors.blue[100],
                    "Harian" => Colors.grey[200],
                    _ => Colors.white,
                  };

                  return DataRow(
                    color: WidgetStatePropertyAll(bgBaris),
                    cells: [
                      DataCell(
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              style: ButtonStyle(
                                  backgroundColor: WidgetStatePropertyAll(Colors.orangeAccent),
                                  foregroundColor: WidgetStatePropertyAll(Colors.white),
                                ),
                                icon: Icon(Icons.edit),
                                tooltip: "Ubah",
                              onPressed: () async {
                                final pesan = await Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => EntriMember(idMember: m.idMember)),
                                );
                                if (context.mounted && pesan != null) {
                                  setState(() {});
                                }
                              },
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              style: ButtonStyle(
                                  backgroundColor: WidgetStatePropertyAll(Colors.red),
                                  foregroundColor: WidgetStatePropertyAll(Colors.white),
                                ),
                                icon: Icon(Icons.delete),
                                tooltip: "Hapus",
                              onPressed: () => konfirmasiHapus(context, m, memberClass),
                            ),
                          ],
                        ),
                      ),
                      ),
                      DataCell(
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: SizedBox(
                            width: 60.0, height: 75.0,
                            child: Image.network(
                              "$urlGambar${m.idMember}.jpeg?${DateTime.now().millisecondsSinceEpoch}",
                              width: 60,
                              height: 75,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => 
                                const Icon(Icons.person, size: 40, color: Colors.grey),
                              ),
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        Center(child: Text(m.idMember)),
                      ),
                      DataCell(
                        Center(child: Text(m.namaMember)),
                      ),
                      DataCell(
                        Center(child: Text(m.paketGym)),
                      ),
                      DataCell(
                        Center(child: Text(m.tglDaftar.toIndonesianDate())),
                      ),
                      DataCell(
                        Center(child: Text(m.noHp)),
                      ),
                      DataCell(
                        Center( 
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: m.statusAktif == 1 ? Colors.green : Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              m.statusAktif == 1 ? "Aktif" : "Non-Aktif",
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
            ),
            _ when snapshot.hasError => Text("Terjadi kesalahan: ${snapshot.error}"),
            _ when snapshot.connectionState == ConnectionState.waiting => const CircularProgressIndicator(),
            _ => const Text("Tidak ada data member"),
          },
        ),
      ),
    );
  }

  void konfirmasiHapus(BuildContext context, dynamic m, dynamic memberClass) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: Text("Yakin ingin menghapus member [${m.idMember}]?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              memberClass.hapus(context, m.idMember).then((pesan) {
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
              });
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// FUNGSI UTAMA (MAIN) HARUS ADA DI SINI
void main() => runApp(const MainApp());