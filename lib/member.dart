import "dart:typed_data";
import "dart:convert";
import "package:http/http.dart";
import "globals.dart";
import "package:flutter/material.dart";

var daftarMember = <Member>[]; 
var daftarFotoMember = <Uint8List>[]; 

class Member {
  String idMember;
  String namaMember;
  String paketGym;
  String tglDaftar;
  String noHp;
  int statusAktif;
  String foto; 

  Member({
    this.idMember = "",
    this.namaMember = "",
    this.paketGym = "",
    this.tglDaftar = "",
    this.noHp = "",
    this.statusAktif = 1, 
    this.foto = "",
  }); 

  factory Member.fromJson(Map json) => Member(
    idMember: json["id_member"],
    namaMember: json["nama_member"],
    paketGym: json["paket_gym"],
    tglDaftar: json["tgl_daftar"],
    noHp: json["no_hp"],
    statusAktif: int.parse(json["status_aktif"]),
  ); 

  Future tampil(BuildContext context) async {
    await getIp().then((value) => ip = value);
    final response = await post(Uri.parse(urlApi), body: {"aksi": "tampil"});
    
    if (!context.mounted) return;
    daftarMember.clear();
    daftarFotoMember.clear();

    if(response.statusCode == 200) {
      List data = json.decode(response.body); 
      for(var item in data) {
        var member = Member.fromJson(item);
        daftarMember.add(member);
        daftarFotoMember.add(await ambilByteFoto(context, member.idMember)); 
      }
      return daftarMember;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal memuat data member:\n${response.body}"))
      ); 
    }
  }

  Future ambilByteFoto(BuildContext context, String id) async {
    final response = await get(Uri.parse("$urlGambar$id.jpeg")); 
    if (!context.mounted) return;
    if(response.statusCode == 200) {
      return response.bodyBytes; 
    } else {
      return Uint8List(0); 
    }
  }

  Future simpan(BuildContext context) async {
    await getIp().then((value) => ip = value); 
    final response = await post(
      Uri.parse(urlApi),
      body: {
        "aksi": "simpan", 
        "id_member": idMember, 
        "nama_member": namaMember, 
        "paket_gym": paketGym,
        "tgl_daftar": tglDaftar, 
        "no_hp": noHp, 
        "status_aktif": "$statusAktif", 
        "foto": foto,
      },
    ); 
    
    if(response.statusCode == 200) {
      return "Data member ${response.body} disimpan"; 
    } else {
      return "Data member gagal disimpan: ${response.body}"; 
    }
  }

  Future ubah(BuildContext context, String idLama) async {
    final response = await post(
      Uri.parse(urlApi),
      body: {
        "aksi": "ubah", 
        "id_member": idLama, 
        "nama_member": namaMember, 
        "paket_gym": paketGym,
        "tgl_daftar": tglDaftar, 
        "no_hp": noHp, 
        "status_aktif": "$statusAktif", 
        "foto": foto,
      },
    ); 
    
    if(response.statusCode == 200) {
      return "Data member [$idLama] ${response.body} diubah"; 
    } else {
      return "Data member [$idLama] gagal diubah: ${response.body}"; 
    }
  }

  Future hapus(BuildContext context, String id) async {
    final response = await post(
      Uri.parse(urlApi),
      body: {"aksi": "hapus", "id_member": id},
    ); 
    
    if(response.statusCode == 200) {
      return "Data member [$id] ${response.body} dihapus"; 
    } else {
      return "Data member [$id] gagal dihapus: ${response.body}"; 
    }
  }
}