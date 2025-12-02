<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");

require "../config/connect.php";

if ($_SERVER['REQUEST_METHOD'] == "POST") {

    $response = array();
    $judulFilm = $_POST['judul_film'];
    $rating = $_POST['rating'];
    $tahunRilis = $_POST['tahun_rilis'];
    $idUser = $_POST['idUser'];

    $sql = "INSERT INTO film VALUE(NULL, '$judulFilm', '$rating', '$tahunRilis', '$idUser', NOW())";
    $insert = mysqli_query($con, $sql);
    if ($insert) {
        $response['flag'] = 1;
        $response['message'] = "Film berhasil ditambahkan";
        echo json_encode($response);
    } else {
        $response['flag'] = 0;
        $response['message'] = "Gagal menambah film";
        echo json_encode($response);
    }
}
?>