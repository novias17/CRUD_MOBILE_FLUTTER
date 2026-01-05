import "package:flutter/services.dart";

Future getIp() async => await rootBundle.loadString("assets/ip.txt");
late String ip;
final urlApi = "http://$ip/gym/member.php";
final urlGambar = "http://$ip/gym/foto/";