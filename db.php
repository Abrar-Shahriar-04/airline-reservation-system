<?php
session_start();

$conn = mysqli_connect("localhost", "root", "", "Airline_Reservation");

if (!$conn) {
    die("Connection failed: " . mysqli_connect_error());
}
?>