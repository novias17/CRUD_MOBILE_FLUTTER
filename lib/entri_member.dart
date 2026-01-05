import "package:flutter/material.dart";
import "package:image_picker/image_picker.dart";
import "package:file_picker/file_picker.dart";
import "package:flutter/foundation.dart";
import "dart:io";
import "dart:convert";
import "globals.dart";
import "member.dart"; 

late String idMemberEdit;

class EntriMember extends StatefulWidget {
  final String? idMember;
  EntriMember({super.key, this.idMember}) {
    idMemberEdit = idMember ?? "";
  }
  @override
  State<EntriMember> createState() => EntriMemberState();
}

class EntriMemberState extends State<EntriMember> {
  final ImagePicker picker = ImagePicker();
  Uint8List? gambarFoto;

  var memberEdit = daftarMember.firstWhere(
    (member) => member.idMember == idMemberEdit,
    orElse: () => Member(),
  );

  final modeEdit = idMemberEdit.isNotEmpty;
  
  late var idMember = !modeEdit ? "" : memberEdit.idMember;
  late var namaMember = !modeEdit ? "" : memberEdit.namaMember;
  late var paketGym = !modeEdit ? "Pilih Paket" : memberEdit.paketGym;
  late var tglDaftar = !modeEdit ? "" : memberEdit.tglDaftar;
  late var noHp = !modeEdit ? "" : memberEdit.noHp;
  late var statusAktif = !modeEdit ? 1 : memberEdit.statusAktif;
  late var strFoto = !modeEdit ? "" : memberEdit.foto;

  late var ctrlTglDaftar = TextEditingController(text: tglDaftar);
  
  var fnTglDaftar = FocusNode();
  var fnNoHp = FocusNode();

  @override
  void initState() {
    super.initState();
    fnTglDaftar.addListener(() {
      if(fnTglDaftar.hasFocus) {
        showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        ).then((value) {
          if(value != null) {
            var tgl = "${value.day}".padLeft(2, '0');
            var bln = "${value.month}".padLeft(2, '0');
            var thn = value.year;
            ctrlTglDaftar.text = "$thn-$bln-$tgl";
          }
          setState(() => tglDaftar = ctrlTglDaftar.text);
          fnNoHp.requestFocus();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          tooltip: "Kembali",
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text("${!modeEdit ? "Entri" : "Edit"} Data Member Gym"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(10.0),
        child: Column(
          children: [
            TextFormField(
              initialValue: idMember,
              readOnly: modeEdit,
              maxLength: 10,
              decoration: InputDecoration(labelText: "ID Member"),
              onChanged: (text) => setState(() => idMember = text),
            ),
            TextFormField(
              initialValue: namaMember,
              maxLength: 30,
              decoration: InputDecoration(labelText: "Nama Member"),
              onChanged: (text) => setState(() => namaMember = text),
            ),
            DropdownButton<String>(
              isExpanded: true,
              value: paketGym,
              items: [
                "Pilih Paket", "Harian", "Bulanan", "Tahunan",
              ].map((x) => DropdownMenuItem(
                enabled: x != "Pilih Paket",
                value: x,
                child: Text(x),
              )).toList(),
              onChanged: (value) => setState(() => paketGym = value!),
            ),
            TextFormField(
              controller: ctrlTglDaftar,
              focusNode: fnTglDaftar,
              readOnly: true,
              decoration: InputDecoration(labelText: "Tanggal Daftar"),
            ),
            TextFormField(
              focusNode: fnNoHp,
              initialValue: noHp,
              maxLength: 13,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Nomor HP"),
              onChanged: (text) => setState(() => noHp = text),
            ),
            // Input Status Aktif (1 atau 0)
            SwitchListTile(
              title: Text("Status Aktif"),
              value: statusAktif == 1,
              onChanged: (bool value) {
                setState(() => statusAktif = value ? 1 : 0);
              },
            ),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if(!kIsWeb) {
                    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                    if(image != null) {
                      var imgFile = File(image.path);
                      var imgBytes = await imgFile.readAsBytes();
                      setState(() {
                        gambarFoto = imgBytes;
                        strFoto = base64Encode(imgBytes);
                      });
                    }
                  } else {
                    final image = await FilePicker.platform.pickFiles(type: FileType.image);
                    if(image != null) {
                      var imgBytes = image.files.first.bytes;
                      setState(() {
                        gambarFoto = imgBytes;
                        strFoto = base64Encode(imgBytes!);
                      });
                    }
                  }
                },
                child: Text("Cari Foto..."),
              ),
            ),
            SizedBox(height: 10.0),
            switch(null) {
              _ when gambarFoto != null => Image.memory(gambarFoto!, width: 210.0, height: 180.0),
              _ when modeEdit => Image.network("$urlGambar$idMemberEdit.jpeg?${DateTime.now().millisecondsSinceEpoch}", width: 210.0, height: 180.0),
              _ => SizedBox(width: 210.0, height: 180.0, child: Placeholder(child: Center(child: Text("Tidak ada foto")))),
            },
            SizedBox(height: 10.0),
            ElevatedButton(
              onPressed: () async {
                if(modeEdit && strFoto.isEmpty) {
                  strFoto = base64Encode(await memberEdit.ambilByteFoto(context, idMember));
                  if (!context.mounted) return;
                }
                
                if(idMember.isNotEmpty && namaMember.isNotEmpty && paketGym != "Pilih Paket" && tglDaftar.isNotEmpty && noHp.isNotEmpty && strFoto.isNotEmpty) {
                  var member = Member(
                    idMember: idMember, namaMember: namaMember, paketGym: paketGym,
                    tglDaftar: tglDaftar, noHp: noHp, statusAktif: statusAktif,
                    foto: strFoto,
                  );
                  
                  if (!context.mounted) return;
                  Navigator.of(context).pop(
                    !modeEdit ? member.simpan(context) : member.ubah(context, idMemberEdit)
                  );
                  
                  setState(() {
                    idMember = ""; namaMember = ""; paketGym = "Pilih Paket";
                    tglDaftar = ""; noHp = ""; statusAktif = 1; gambarFoto = null; strFoto = "";
                  });
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Data member belum lengkap"), duration: Duration(seconds: 1))
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
              ),
              child: Text(!modeEdit ? "Simpan" : "Ubah"),
            ),
          ],
        ),
      ),
    );
  }
}