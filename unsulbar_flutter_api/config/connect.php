<?php
    define('HOST', 'localhost'); // serverhost 127.0.0.1
    define('USER', 'root'); // username database
    define('PASS', ''); // password database
    define('DB', 'koleksi_film'); // nama database

    $con = mysqli_connect(HOST,USER,PASS,DB) or die('Koneksi Gagal !');
?>

