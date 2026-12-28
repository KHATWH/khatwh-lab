<?php
// Two bookings for one slot, episode 1: 20 people press "book" on the same slot at the same moment.
// A real MySQL (InnoDB), 20 separate PHP processes, each with its own connection, released together.
//   php booking.php            (needs a MySQL on 127.0.0.1:33999, see README.md)

const PEOPLE = 20;

function db(string $schema = 'booking'): PDO
{
    return new PDO("mysql:host=127.0.0.1;port=33999;dbname=$schema", 'root', '', [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
}

/** ❌ Look, then book. */
function checkThenInsert(PDO $db, int $person): string
{
    $taken = $db->query("SELECT COUNT(*) FROM bookings WHERE slot = '2027-01-10 17:00'")->fetchColumn();
    if ($taken > 0) return 'taken';
    $db->exec("INSERT INTO bookings (slot, person) VALUES ('2027-01-10 17:00', $person)");
    return 'booked';
}

/** ❌ The same two steps inside a transaction. */
function insideTransaction(PDO $db, int $person): string
{
    $db->beginTransaction();
    $result = checkThenInsert($db, $person);
    $db->commit();
    return $result;
}

/** ✅ Lock the slot's own row first; the others wait their turn, then look. */
function lockThenCheck(PDO $db, int $person): string
{
    $db->beginTransaction();
    $db->query("SELECT slot FROM slots WHERE slot = '2027-01-10 17:00' FOR UPDATE")->fetch();
    $result = checkThenInsert($db, $person);
    $db->commit();
    return $result;
}

/** ✅ The table itself refuses a second booking (UNIQUE on slot). */
function uniqueIndex(PDO $db, int $person): string
{
    try {
        $db->exec("INSERT INTO bookings_unique (slot, person) VALUES ('2027-01-10 17:00', $person)");
        return 'booked';
    } catch (PDOException $e) {
        if ($e->errorInfo[1] === 1062) return 'taken'; // duplicate key
        throw $e;
    }
}

if (($argv[1] ?? '') === 'person') { // one of the 20
    [, , $way, $person, $startAt] = $argv;
    $db = db();
    while (microtime(true) < (float) $startAt) usleep(200);
    echo $way($db, (int) $person);
    exit;
}

$root = db('mysql');
$root->exec('CREATE DATABASE IF NOT EXISTS booking');
$db = db();
$db->exec('DROP TABLE IF EXISTS bookings, bookings_unique, slots');
$db->exec('CREATE TABLE slots (slot DATETIME PRIMARY KEY)');
$db->exec("INSERT INTO slots VALUES ('2027-01-10 17:00')");
$db->exec('CREATE TABLE bookings (id INT AUTO_INCREMENT PRIMARY KEY, slot DATETIME, person INT, KEY (slot))');
$db->exec('CREATE TABLE bookings_unique (id INT AUTO_INCREMENT PRIMARY KEY, slot DATETIME, person INT, UNIQUE KEY (slot))');

$rounds = (int) ($argv[1] ?? 10);
foreach (['checkThenInsert', 'insideTransaction', 'lockThenCheck', 'uniqueIndex'] as $way) {
    $table = $way === 'uniqueIndex' ? 'bookings_unique' : 'bookings';
    $perRound = [];
    for ($r = 0; $r < $rounds; $r++) {
        $db->exec("TRUNCATE $table");
        $startAt = microtime(true) + 1.5;
        $people = [];
        for ($p = 1; $p <= PEOPLE; $p++) {
            $proc = proc_open([PHP_BINARY, __FILE__, 'person', $way, (string) $p, (string) $startAt], [1 => ['pipe', 'w'], 2 => ['pipe', 'w']], $pipes);
            $people[] = [$proc, $pipes];
        }
        foreach ($people as [$proc, $pipes]) {
            $out = stream_get_contents($pipes[1]);
            $err = stream_get_contents($pipes[2]);
            if (! in_array($out, ['booked', 'taken'], true)) fwrite(STDERR, "$way: $out $err\n");
            proc_close($proc);
        }
        $perRound[] = (int) $db->query("SELECT COUNT(*) FROM $table")->fetchColumn();
    }
    printf("%-18s bookings for one slot, per round: %s\n", $way, implode(' ', $perRound));
}
