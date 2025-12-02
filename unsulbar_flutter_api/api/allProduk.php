<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");

require "../config/connect.php";

$response = array();

$sql = mysqli_query($con, "
    SELECT A.id, A.judul_film, A.rating, A.tahun_rilis,
           A.created_by AS idUser, A.created_date,
           B.nama AS namaUser
    FROM film A
    LEFT JOIN users B ON A.created_by=B.id
");

while ($data = mysqli_fetch_array($sql)) {
    $response[] = [
        "id"           => $data["id"],
        "judul_film"   => $data["judul_film"],
        "rating"       => $data["rating"],
        "tahun_rilis"  => $data["tahun_rilis"],
        "id_user"      => $data["idUser"],
        "nama_user"    => $data["namaUser"],
        "created_date" => $data["created_date"],
    ];
}

echo json_encode($response);
