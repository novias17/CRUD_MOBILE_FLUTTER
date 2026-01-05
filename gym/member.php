<?php
$koneksi = mysqli_connect("localhost", "root", "", "member_gym"); 
$aksi = $_POST["aksi"]; 

if($aksi != "tampil") {
    $id = $_POST["id_member"];
    if($aksi != "hapus") {
        $nama = $_POST["nama_member"];
        $paket = $_POST["paket_gym"];
        $tgl = $_POST["tgl_daftar"];
        $hp = $_POST["no_hp"];
        $status = $_POST["status_aktif"];
        $foto = $_POST["foto"]; 
    }
}

switch($aksi) {
    case "tampil":
        $sql = "SELECT * FROM member ORDER BY nama_member"; 
        $result = mysqli_query($koneksi, $sql);
        $data = [];
        while($row = mysqli_fetch_assoc($result)) $data[] = $row;
        echo json_encode($data); 
        break;

    case "simpan":
        $sql = "INSERT INTO member VALUES ('$id', '$nama', '$paket', '$tgl', '$hp', '$status')"; 
        $result = mysqli_query($koneksi, $sql);
        if($result) {
            file_put_contents("foto/$id.jpeg", base64_decode($foto));
            echo "berhasil";
        } else {
            echo "gagal";
        }
        break;

    case "ubah":
        $sql = "UPDATE member SET nama_member='$nama', paket_gym='$paket', tgl_daftar='$tgl', 
                no_hp='$hp', status_aktif='$status' WHERE id_member='$id'";
        $result = mysqli_query($koneksi, $sql);
        if($result) {
            file_put_contents("foto/$id.jpeg", base64_decode($foto));
            echo "berhasil";
        } else {
            echo "gagal";
        }
        break;

    case "hapus":
        $sql = "DELETE FROM member WHERE id_member = '$id'";
        $result = mysqli_query($koneksi, $sql);
        echo ($result && unlink("foto/$id.jpeg")) ? "berhasil" : "gagal";
        break;
}
?>