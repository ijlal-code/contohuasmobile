<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Access-Control-Allow-Methods: POST, OPTIONS");

require "../config/connect.php";

$id        = $_POST["id"] ?? "";
$judulFilm = $_POST["judul_film"] ?? "";
$rating    = $_POST["rating"] ?? "";
$tahun     = $_POST["tahun_rilis"] ?? "";

if ($id == "") {
    echo json_encode(["status" => "error", "message" => "ID tidak boleh kosong"]);
    exit();
}

$sql = "UPDATE film
        SET judul_film='$judulFilm', rating='$rating', tahun_rilis='$tahun'
        WHERE id='$id'";

if (mysqli_query($con, $sql)) {
    echo json_encode(["status" => "success", "message" => "Film berhasil diupdate"]);
} else {
    echo json_encode(["status" => "error", "message" => mysqli_error($con)]);
}
