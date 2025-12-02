<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Access-Control-Allow-Methods: POST, OPTIONS");

require "../config/connect.php";

$id    = $_POST["id"] ?? "";
$nama  = $_POST["namaProduk"] ?? "";
$qty   = $_POST["qtyProduk"] ?? "";
$harga = $_POST["hargaProduk"] ?? "";

if ($id == "") {
    echo json_encode(["status" => "error", "message" => "ID tidak boleh kosong"]);
    exit();
}

$sql = "UPDATE produk 
        SET namaProduk='$nama', qty='$qty', harga='$harga'
        WHERE id='$id'";

if (mysqli_query($con, $sql)) {
    echo json_encode(["status" => "success", "message" => "Produk berhasil diupdate"]);
} else {
    echo json_encode(["status" => "error", "message" => mysqli_error($con)]);
}
