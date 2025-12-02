<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");

require "../config/connect.php";

if ($_SERVER['REQUEST_METHOD'] == "POST") {

    $response = array();
    $namaProduk = $_POST['namaProduk'];
    $qtyProduk = $_POST['qtyProduk'];
    $hargaProduk = $_POST['hargaProduk'];
    $idUser = $_POST['idUser'];

    $sql = "INSERT INTO produk VALUE(NULL, '$namaProduk', '$qtyProduk', '$hargaProduk', '$idUser', NOW())";
    $insert = mysqli_query($con, $sql);
    if ($insert) {
        $response['flag'] = 1;
        $response['message'] = "Produk Berhasil ditambahkan";
        echo json_encode($response); 
    } else {
        $response['flag'] = 0;
        $response['message'] = "Gagal menambah produk";
        echo json_encode($response);
    }
}
?>