<?php
    define('HOST', 'localhost'); // serverhost 127.0.0.1
    define('USER', 'root'); // username database
    define('PASS', 'bacobecce123'); // password database
    define('DB', 'unsulbar_flutter'); // nama database

    $con = mysqli_connect(HOST,USER,PASS,DB) or die('Koneksi Gagal !');
?>

