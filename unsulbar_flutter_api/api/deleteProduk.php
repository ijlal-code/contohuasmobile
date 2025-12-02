<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Access-Control-Allow-Methods: POST, OPTIONS");

require "../config/connect.php";

$id = $_POST["id"] ?? "";

if ($id == "") {
    echo json_encode(["status" => "error", "message" => "ID tidak boleh kosong"]);
    exit();
}

$sql = "DELETE FROM produk WHERE id='$id'";

if (mysqli_query($con, $sql)) {
    echo json_encode(["status" => "success", "message" => "Produk berhasil dihapus"]);
} else {
    echo json_encode(["status" => "error", "message" => mysqli_error($con)]);
}
