<?php
include "db.php";

if (!isset($_SESSION['username'])) {
    header("Location: login.php");
    exit();
}

$msg = "";

if (isset($_POST['add_flight'])) {
    $flight_number = $_POST['flight_number'];
    $dep_id = $_POST['departure_airport_id'];
    $arr_id = $_POST['arrival_airport_id'];
    $dep_time = str_replace("T", " ", $_POST['departure_time']) . ":00";
    $arr_time = str_replace("T", " ", $_POST['arrival_time']) . ":00";
    $status = $_POST['flight_status'];
    $aircraft_id = $_POST['aircraft_id'];

    $sql = "INSERT INTO FLIGHT (flight_number, departure_airport_id, arrival_airport_id, departure_time, arrival_time, flight_status, aircraft_id)
            VALUES ('$flight_number', '$dep_id', '$arr_id', '$dep_time', '$arr_time', '$status', '$aircraft_id')";
    if (mysqli_query($conn, $sql)) {
        $msg = "Flight added!";
    } else {
        $msg = "Error: " . mysqli_error($conn);
    }
}

if (isset($_GET['delete'])) {
    $id = $_GET['delete'];
    $sql = "DELETE FROM FLIGHT WHERE flight_id = $id";
    if (mysqli_query($conn, $sql)) {
        $msg = "Flight deleted!";
    } else {
        $msg = "Error (flight has bookings/crew): " . mysqli_error($conn);
    }
}

if (isset($_POST['update_flight'])) {
    $id = $_POST['flight_id'];
    $flight_number = $_POST['flight_number'];
    $dep_id = $_POST['departure_airport_id'];
    $arr_id = $_POST['arrival_airport_id'];
    $dep_time = str_replace("T", " ", $_POST['departure_time']);
    $arr_time = str_replace("T", " ", $_POST['arrival_time']);
    $status = $_POST['flight_status'];
    $aircraft_id = $_POST['aircraft_id'];

    $sql = "UPDATE FLIGHT SET
            flight_number='$flight_number',
            departure_airport_id='$dep_id',
            arrival_airport_id='$arr_id',
            departure_time='$dep_time',
            arrival_time='$arr_time',
            flight_status='$status',
            aircraft_id='$aircraft_id'
            WHERE flight_id=$id";
    if (mysqli_query($conn, $sql)) {
        header("Location: flights.php");
        exit();
    } else {
        $msg = "Error: " . mysqli_error($conn);
    }
}

$edit_data = null;
if (isset($_GET['edit'])) {
    $id = $_GET['edit'];
    $res = mysqli_query($conn, "SELECT * FROM FLIGHT WHERE flight_id = $id");
    $edit_data = mysqli_fetch_assoc($res);
}

$airport_list = mysqli_fetch_all(mysqli_query($conn, "SELECT airport_id, airport_code, city FROM AIRPORT"), MYSQLI_ASSOC);
$aircraft_list = mysqli_fetch_all(mysqli_query($conn, "SELECT aircraft_id, model FROM AIRCRAFT"), MYSQLI_ASSOC);
?>
<!DOCTYPE html>
<html>
<head><title>Flights</title></head>
<body>
    <h2>Flight Management</h2>
    <p>User: <b><?php echo $_SESSION['username']; ?></b> | <a href="logout.php">Logout</a></p>
    <p><?php echo $msg; ?></p>

    <h3><?php echo $edit_data ? "Edit Flight" : "Add Flight"; ?></h3>
    <form method="POST">
        <?php if ($edit_data): ?>
            <input type="hidden" name="flight_id" value="<?php echo $edit_data['flight_id']; ?>">
        <?php endif; ?>

        Flight Number: <input type="text" name="flight_number" value="<?php echo $edit_data['flight_number'] ?? ''; ?>" required><br><br>

        Departure Airport:
        <select name="departure_airport_id" required>
            <?php foreach ($airport_list as $a): ?>
                <option value="<?php echo $a['airport_id']; ?>" <?php if (($edit_data['departure_airport_id'] ?? '') == $a['airport_id']) echo 'selected'; ?>>
                    <?php echo $a['airport_code'] . " - " . $a['city']; ?>
                </option>
            <?php endforeach; ?>
        </select><br><br>

        Arrival Airport:
        <select name="arrival_airport_id" required>
            <?php foreach ($airport_list as $a): ?>
                <option value="<?php echo $a['airport_id']; ?>" <?php if (($edit_data['arrival_airport_id'] ?? '') == $a['airport_id']) echo 'selected'; ?>>
                    <?php echo $a['airport_code'] . " - " . $a['city']; ?>
                </option>
            <?php endforeach; ?>
        </select><br><br>

        Departure Time: <input type="datetime-local" name="departure_time" value="<?php echo isset($edit_data['departure_time']) ? date('Y-m-d\TH:i', strtotime($edit_data['departure_time'])) : ''; ?>" required><br><br>

        Arrival Time: <input type="datetime-local" name="arrival_time" value="<?php echo isset($edit_data['arrival_time']) ? date('Y-m-d\TH:i', strtotime($edit_data['arrival_time'])) : ''; ?>" required><br><br>

        Status:
        <select name="flight_status">
            <option value="Scheduled" <?php if (($edit_data['flight_status'] ?? '') == 'Scheduled') echo 'selected'; ?>>Scheduled</option>
            <option value="Delayed" <?php if (($edit_data['flight_status'] ?? '') == 'Delayed') echo 'selected'; ?>>Delayed</option>
            <option value="Cancelled" <?php if (($edit_data['flight_status'] ?? '') == 'Cancelled') echo 'selected'; ?>>Cancelled</option>
        </select><br><br>

        Aircraft:
        <select name="aircraft_id" required>
            <?php foreach ($aircraft_list as $ac): ?>
                <option value="<?php echo $ac['aircraft_id']; ?>" <?php if (($edit_data['aircraft_id'] ?? '') == $ac['aircraft_id']) echo 'selected'; ?>>
                    <?php echo $ac['model']; ?>
                </option>
            <?php endforeach; ?>
        </select><br><br>

        <?php if ($edit_data): ?>
            <button type="submit" name="update_flight">Update</button>
            <a href="flights.php">Cancel</a>
        <?php else: ?>
            <button type="submit" name="add_flight">Add Flight</button>
        <?php endif; ?>
    </form>

    <hr>
    <h3>Flight List</h3>
    <table border="1" cellpadding="6">
        <tr>
            <th>ID</th><th>Flight No</th><th>From</th><th>To</th><th>Departure</th><th>Arrival</th><th>Status</th><th>Aircraft</th><th>Action</th>
        </tr>
        <?php
        $flights = mysqli_query($conn, "SELECT f.*, dep.airport_code AS dep_code, arr.airport_code AS arr_code, ac.model
                                        FROM FLIGHT f
                                        JOIN AIRPORT dep ON f.departure_airport_id = dep.airport_id
                                        JOIN AIRPORT arr ON f.arrival_airport_id = arr.airport_id
                                        JOIN AIRCRAFT ac ON f.aircraft_id = ac.aircraft_id
                                        ORDER BY f.flight_id ASC");
        while ($row = mysqli_fetch_assoc($flights)):
        ?>
        <tr>
            <td><?php echo $row['flight_id']; ?></td>
            <td><?php echo $row['flight_number']; ?></td>
            <td><?php echo $row['dep_code']; ?></td>
            <td><?php echo $row['arr_code']; ?></td>
            <td><?php echo $row['departure_time']; ?></td>
            <td><?php echo $row['arrival_time']; ?></td>
            <td><?php echo $row['flight_status']; ?></td>
            <td><?php echo $row['model']; ?></td>
            <td>
                <a href="flights.php?edit=<?php echo $row['flight_id']; ?>">Edit</a> |
                <a href="flights.php?delete=<?php echo $row['flight_id']; ?>" onclick="return confirm('Delete?');">Delete</a>
            </td>
        </tr>
        <?php endwhile; ?>
    </table>
</body>
</html>