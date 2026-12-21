<?php
// Fonctions communes à toutes les pages
require_once('connexion.php');

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Libellés lisibles des valeurs stockées en base
const LIBELLES = [
    // statuts des ordres
    'ouvert' => 'Ouvert', 'en_cours' => 'En cours', 'termine' => 'Terminé', 'facture' => 'Facturé', 'annule' => 'Annulé',
    // statuts des achats
    'commande' => 'Commandé', 'recu_partiellement' => 'Reçu partiellement', 'recu' => 'Reçu',
    // paiements
    'especes' => 'Espèces', 'wave' => 'Wave', 'orange_money' => 'Orange Money', 'cheque' => 'Chèque', 'virement' => 'Virement',
    'acompte' => 'Acompte', 'partiel' => 'Partiel', 'solde' => 'Solde',
    // clients
    'particulier' => 'Particulier', 'transport' => 'Transport', 'entreprise' => 'Entreprise',
    // employés
    'gerant' => 'Gérant', 'receptionniste' => 'Réceptionniste', 'mecanicien' => 'Mécanicien', 'apprenti' => 'Apprenti', 'magasinier' => 'Magasinier',
    // véhicules et pièces
    'essence' => 'Essence', 'diesel' => 'Diesel', 'hybride' => 'Hybride', 'electrique' => 'Électrique', 'gaz' => 'Gaz',
    'neuve' => 'Neuve', 'occasion' => 'Occasion',
    'filtration' => 'Filtration', 'freinage' => 'Freinage', 'moteur' => 'Moteur', 'electricite' => 'Électricité',
    'suspension' => 'Suspension', 'transmission' => 'Transmission', 'refroidissement' => 'Refroidissement',
    'consommable' => 'Consommable', 'carrosserie' => 'Carrosserie',
];

// Listes de valeurs autorisées (identiques aux contraintes CHECK du schéma)
const TYPES_CLIENT  = ['particulier', 'transport', 'entreprise'];
const CARBURANTS    = ['essence', 'diesel', 'hybride', 'electrique', 'gaz'];
const FONCTIONS     = ['gerant', 'receptionniste', 'mecanicien', 'apprenti', 'magasinier'];
const CATEGORIES_PIECE = ['filtration', 'freinage', 'moteur', 'electricite', 'suspension', 'transmission', 'refroidissement', 'consommable', 'carrosserie'];
const MODES_PAIEMENT = ['especes', 'wave', 'orange_money', 'cheque', 'virement'];
const NATURES_PAIEMENT = ['acompte', 'partiel', 'solde'];

function h($texte) {
    return htmlspecialchars((string)$texte, ENT_QUOTES, 'UTF-8');
}

function libelle($valeur) {
    return LIBELLES[$valeur] ?? $valeur;
}

// Liste [valeur => libellé] pour un <select>
function choix($valeurs) {
    $res = [];
    foreach ($valeurs as $v) $res[$v] = libelle($v);
    return $res;
}

function statut($valeur) {
    return '<span class="statut s-' . h($valeur) . '">' . h(libelle($valeur)) . '</span>';
}

function plaque($immat, $id_vehicule = null) {
    $p = '<span class="plaque">' . h($immat) . '</span>';
    return $id_vehicule ? '<a href="vehicule/' . (int)$id_vehicule . '">' . $p . '</a>' : $p;
}

function fcfa($montant, $avec_unite = true) {
    return number_format((float)$montant, 0, ',', ' ') . ($avec_unite ? ' FCFA' : '');
}

function date_fr($date) {
    return $date ? date('d/m/Y', strtotime($date)) : '';
}

function nom_client($c, $prefixe = '') {
    return trim(($c[$prefixe . 'prenom'] ?? '') . ' ' . $c[$prefixe . 'nom']);
}

function num_ordre($id) {
    return 'OR-' . str_pad($id, 4, '0', STR_PAD_LEFT);
}

// Exécute une requête préparée et renvoie le résultat (SELECT) ou true.
// Exemple : requete($conn, 'SELECT * FROM client WHERE id_client = ?', [5])
function requete($conn, $sql, $params = []) {
    $stmt = mysqli_prepare($conn, $sql);
    if ($params) {
        $types = '';
        foreach ($params as $p) {
            $types .= is_int($p) ? 'i' : (is_float($p) ? 'd' : 's');
        }
        mysqli_stmt_bind_param($stmt, $types, ...$params);
    }
    mysqli_stmt_execute($stmt);
    $res = mysqli_stmt_get_result($stmt);
    return $res === false ? true : $res;
}

function toutes_lignes($conn, $sql, $params = []) {
    return mysqli_fetch_all(requete($conn, $sql, $params), MYSQLI_ASSOC);
}

function une_ligne($conn, $sql, $params = []) {
    return mysqli_fetch_assoc(requete($conn, $sql, $params));
}

function une_valeur($conn, $sql, $params = []) {
    $ligne = mysqli_fetch_row(requete($conn, $sql, $params));
    return $ligne ? $ligne[0] : null;
}

// Valeur d'un champ POST nettoyée ; chaîne vide => null
function champ($nom) {
    $v = isset($_POST[$nom]) ? trim($_POST[$nom]) : '';
    return $v === '' ? null : $v;
}

function entier($nom) {
    $v = champ($nom);
    return $v === null ? null : (int)$v;
}

function decimal($nom) {
    $v = champ($nom);
    return $v === null ? null : (float)str_replace([',', ' '], ['.', ''], $v);
}

// Messages affichés une fois, après une redirection
function flash($type, $message) {
    $_SESSION['flash'][] = [$type, $message];
}

function afficher_flash() {
    foreach ($_SESSION['flash'] ?? [] as [$type, $message]) {
        echo '<div class="alerte-msg ' . h($type) . '">' . h($message) . '</div>';
    }
    unset($_SESSION['flash']);
}

// ---------------------------------------------------------------------
// Adresses propres (sans .php) : voir .htaccess
// base_url() : dossier de l'application, « / » sur Render, « /garage/ » sous XAMPP.
// Toutes les pages déclarent <base href="base_url()">, donc les liens relatifs
// (« ordres », « ordre/12 ») partent toujours de ce dossier.
// ---------------------------------------------------------------------
function base_url() {
    $dossier = rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'])), '/');
    return $dossier . '/';
}

// Nom de la page courante sans .php (ex. « stock »), pour les liens de filtre
function page_courante() {
    return basename($_SERVER['SCRIPT_NAME'], '.php');
}

// Redirection vers une adresse relative au dossier de l'application (ex. 'ordre/12')
function rediriger($url) {
    if (!preg_match('#^(https?:)?/#', $url)) {
        $url = base_url() . preg_replace('#^\./#', '', $url);
    }
    header('Location: ' . $url);
    exit;
}

// ---------------------------------------------------------------------
// Connexion et droits par fonction
// Chaque employé qui utilise l'application a un compte (login + mot de passe
// chiffré) dans la table EMPLOYE ; seul un employé actif peut se connecter.
// ---------------------------------------------------------------------
const DROITS = [
    'clients'      => ['gerant', 'receptionniste'],
    'ordres'       => ['gerant', 'receptionniste', 'mecanicien', 'apprenti', 'magasinier'],
    'travaux'      => ['gerant', 'receptionniste', 'mecanicien', 'apprenti'],
    'pieces_ordre' => ['gerant', 'receptionniste', 'mecanicien', 'apprenti', 'magasinier'],
    'facturation'  => ['gerant', 'receptionniste'],
    'stock'        => ['gerant', 'magasinier', 'mecanicien', 'apprenti', 'receptionniste'],
    'stock_modif'  => ['gerant', 'magasinier'],
    'achats'       => ['gerant', 'magasinier'],
    'catalogue'    => ['gerant'],
    'employes'     => ['gerant'],
    'statistiques' => ['gerant'],
];

function utilisateur() {
    return $_SESSION['utilisateur'] ?? null;
}

function peut($droit) {
    $u = utilisateur();
    return $u && in_array($u['fonction'], DROITS[$droit], true);
}

// À appeler en haut de chaque page protégée
function exiger_droit($droit = null) {
    if (!utilisateur()) {
        rediriger('login');
    }
    if ($droit !== null && !peut($droit)) {
        flash('erreur', 'Accès refusé : cette page n\'est pas ouverte à votre fonction.');
        rediriger('./');
    }
}

// Exécute une écriture ; les erreurs SQL (dont les messages des déclencheurs) deviennent des messages
function tenter($fonction, $message_succes = null) {
    global $conn;
    try {
        $fonction();
        if ($message_succes) flash('succes', $message_succes);
        return true;
    } catch (mysqli_sql_exception $e) {
        flash('erreur', message_erreur($e));
        return false;
    }
}

function message_erreur(mysqli_sql_exception $e) {
    switch ($e->getCode()) {
        case 1062: return 'Cette valeur existe déjà (doublon refusé).';
        case 1451: return 'Suppression impossible : cet élément est utilisé ailleurs.';
        case 1452: return 'Référence invalide : l\'élément lié n\'existe pas.';
        case 1048: return 'Un champ obligatoire est vide.';
        case 3819:
        case 4025: return 'Valeur refusée par une contrainte de la base.';
        default:   return $e->getMessage();  // messages des déclencheurs (SIGNAL)
    }
}

// Liste <option> à partir d'un tableau [valeur => libellé]
function options($valeurs, $selection = null, $vide = null) {
    $html = $vide !== null ? '<option value="">' . h($vide) . '</option>' : '';
    foreach ($valeurs as $valeur => $texte) {
        $sel = ((string)$valeur === (string)$selection) ? ' selected' : '';
        $html .= '<option value="' . h($valeur) . '"' . $sel . '>' . h($texte) . '</option>';
    }
    return $html;
}

// Méthode POST obligatoire pour les écritures
function est_post() {
    return $_SERVER['REQUEST_METHOD'] === 'POST';
}
