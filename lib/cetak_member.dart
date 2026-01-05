import "package:flutter/material.dart";
import "package:pdf/pdf.dart";
import "package:pdf/widgets.dart" as pw;
import "package:printing/printing.dart";
import "member.dart"; 

// Extension untuk membagi list menjadi potongan data per halaman
extension on List {
  List chunked(int size) {
    if (size <= 0) throw ArgumentError("Chunk size must be greater than 0.");
    var chunks = [];
    for (var i = 0; i < length; i += size) {
      int endIndex = (i + size > length) ? length : i + size;
      chunks.add(sublist(i, endIndex));
    }
    return chunks;
  }
}

// Extension untuk konversi format tanggal yyyy-mm-dd ke format Indonesia
extension on String {
  String toIndonesianDate() {
    var nmBulan = [
      "", "Januari", "Februari", "Maret", "April", "Mei", "Juni",
      "Juli", "Agustus", "September", "Oktober", "November", "Desember"
    ];
    var komponen = split("-");
    var thn = int.parse(komponen[0]);
    var bln = nmBulan[int.parse(komponen[1])];
    var tgl = int.parse(komponen[2]);
    return "$tgl $bln $thn";
  }
}

class CetakMember extends StatelessWidget {
  CetakMember({super.key});

  // Membagi daftar member menjadi 6 data per halaman sesuai permintaan
  final daftarMemberPerHalaman = daftarMember.chunked(6);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      foregroundColor: Colors.white,
      backgroundColor: Colors.blueGrey[900], // Warna tema aplikasi gym
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        tooltip: "Kembali",
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: const Text("Cetak Laporan Member"),
    ),
    body: PdfPreview(
      initialPageFormat: PdfPageFormat.a4,
      build: (_) async {
        final pdf = pw.Document();
        
        pdf.addPage(
          pw.MultiPage(
            maxPages: daftarMemberPerHalaman.length,
            pageFormat: PdfPageFormat.a4,
            build: (pw.Context context) => List.generate(daftarMemberPerHalaman.length, (i) {
              return pw.Column(
                children: [
                  pw.Align(
                    alignment: pw.Alignment.topCenter,
                    child: (i > 0) 
                        ? pw.SizedBox() 
                        : pw.Text("DAFTAR MEMBER GYM", style: pw.TextStyle(fontSize: 18.0, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.SizedBox(height: 20.0),
                  pw.Table(
                    columnWidths: {
                      0: const pw.FixedColumnWidth(100.0), // Lebar tetap untuk kolom foto
                      1: const pw.FlexColumnWidth(),       // Kolom data fleksibel
                    },
                    children: List.generate(daftarMemberPerHalaman[i].length, (j) {
                      var member = daftarMemberPerHalaman[i][j];
                      var indexGlobal = daftarMember.indexOf(member);
                      var fotoBytes = daftarFotoMember[indexGlobal];

                      return pw.TableRow(
                        children: [
                          // Menggunakan kontainer terpisah tapi dengan padding yang seragam
                          // Garis diletakkan di bawah Row dengan membungkus kontennya
                          pw.Container(
                            height: 125.0,
                            padding: const pw.EdgeInsets.symmetric(vertical: 8.0),
                            decoration: const pw.BoxDecoration(
                              border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 0.5))
                            ),
                            child: pw.Center(
                              child: fotoBytes.isNotEmpty 
                                ? pw.Image(pw.MemoryImage(fotoBytes), width: 80.0, height: 100.0, fit: pw.BoxFit.cover)
                                : pw.Container(width: 80.0, height: 100.0, color: PdfColors.grey300),
                            ),
                          ),
                          pw.Container(
                            height: 125.0,
                            padding: const pw.EdgeInsets.only(left: 20.0, top: 12.0, bottom: 8.0),
                            decoration: const pw.BoxDecoration(
                              border: pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 0.5))
                            ),
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              mainAxisAlignment: pw.MainAxisAlignment.start,
                              children: [
                                pw.Text("ID Member: ${member.idMember}", style: const pw.TextStyle(fontSize: 11)),
                                pw.Text("Nama Member: ${member.namaMember}", style: const pw.TextStyle(fontSize: 11)),
                                pw.Text("Paket Gym: ${member.paketGym}", style: const pw.TextStyle(fontSize: 11)),
                                pw.Text("Tanggal Daftar: ${(member.tglDaftar as String).toIndonesianDate()}", style: const pw.TextStyle(fontSize: 11)),
                                pw.Text("Nomor HP: ${member.noHp}", style: const pw.TextStyle(fontSize: 11)),
                                pw.Text("Status Aktif: ${member.statusAktif == 1 ? 'Aktif' : 'Non-Aktif'}", style: const pw.TextStyle(fontSize: 11)),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                  pw.SizedBox(height: 10.0),
                ],
              );
            }),
          ),
        );
        return pdf.save();
      },
    ),
  );
}