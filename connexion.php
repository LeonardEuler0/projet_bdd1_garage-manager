<?php
// Connexion à la base de données.
// En ligne (Render), les paramètres viennent des variables d'environnement.
// En local (XAMPP), les valeurs par défaut s'appliquent : root sans mot de passe.
$hote  = getenv('DB_HOST') ?: 'localhost';
$login = getenv('DB_USER') ?: 'root';
$mdp   = getenv('DB_PASSWORD') !== false ? getenv('DB_PASSWORD') : '';
$base  = getenv('DB_NAME') ?: 'garage';
$port  = getenv('DB_PORT') ?: 3306;

// Les erreurs SQL (dont les messages des déclencheurs) sont levées comme exceptions
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

try {
    $conn = mysqli_connect($hote, $login, $mdp, $base, (int)$port);
    mysqli_set_charset($conn, 'utf8mb4');
} catch (mysqli_sql_exception $e) {
    error_log('Erreur de connexion à la base de données : ' . $e->getMessage());
    die('Désolé, la base de données est inaccessible. Vérifiez que MySQL est démarré dans XAMPP.');
}
