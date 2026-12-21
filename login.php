<?php
require_once('fonctions.php');

if (utilisateur()) {
    rediriger('./');
}

$erreur = '';
$info = isset($_GET['deconnecte']) ? 'Vous êtes déconnecté.' : '';
$login_saisi = '';

if (est_post()) {
    $login_saisi = trim($_POST['login'] ?? '');
    $mot_de_passe = $_POST['mot_de_passe'] ?? '';

    $employe = une_ligne($conn,
        'SELECT id_employe, nom, prenom, fonction, actif, mot_de_passe_hash
           FROM employe WHERE login = ?', [$login_saisi]);

    if ($employe && password_verify($mot_de_passe, $employe['mot_de_passe_hash'])) {
        if (!$employe['actif']) {
            // Bon mot de passe mais compte désactivé par le gérant
            $erreur = 'Ce compte est désactivé. Contactez le gérant.';
        } else {
            session_regenerate_id(true);
            unset($employe['mot_de_passe_hash'], $employe['actif']);
            $_SESSION['utilisateur'] = $employe;
            rediriger('./');
        }
    } else {
        $erreur = 'Identifiant ou mot de passe incorrect.';
    }
    $info = '';
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <base href="<?= h(base_url()) ?>">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Connexion · Garage Manager</title>
    <link rel="icon" href="img/favicon.ico" sizes="any">
    <link rel="icon" type="image/png" sizes="32x32" href="img/icone-32.png">
    <link rel="apple-touch-icon" href="img/icone-192.png">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600&display=swap">
    <link rel="stylesheet" href="css/style.css">
</head>
<body class="page-login">
<div class="login">
    <!-- Panneau de gauche : le formulaire -->
    <main class="login-form">
        <div class="login-entete"><img src="img/symbole_transparent.png" alt="" class="login-symbole"><span class="login-nom">Garage <b>Manager</b></span></div>

        <div class="login-contenu">
            <h1>Connectez-vous à votre compte</h1>
            <p class="login-sous-titre">Veuillez saisir l'identifiant fourni par le gérant.</p>

            <?php if ($erreur): ?><div class="alerte-msg erreur"><?= h($erreur) ?></div><?php endif; ?>
            <?php if ($info): ?><div class="alerte-msg info"><?= h($info) ?></div><?php endif; ?>

            <form method="post">
                <div class="champ">
                    <label for="login">Identifiant</label>
                    <div class="champ-icone">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.4 3.6-7 8-7s8 2.6 8 7"/></svg>
                        <input type="text" name="login" id="login" placeholder="ex. mdiop" autocomplete="username"
                               value="<?= h($login_saisi) ?>" required <?= $login_saisi === '' ? 'autofocus' : '' ?>>
                    </div>
                </div>
                <div class="champ">
                    <label for="mot_de_passe">Mot de passe</label>
                    <div class="champ-icone">
                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="8" cy="15" r="4"/><path d="M11 12l9-9M17 6l3 3M15 8l2 2"/></svg>
                        <input type="password" name="mot_de_passe" id="mot_de_passe" autocomplete="current-password"
                               required <?= $login_saisi !== '' ? 'autofocus' : '' ?>>
                        <button type="button" class="voir-mdp" data-voir="mot_de_passe" aria-label="Afficher le mot de passe" title="Afficher le mot de passe">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>
                        </button>
                    </div>
                    <p class="mdp-oublie">Mot de passe oublié ? <span>Contactez le gérant.</span></p>
                </div>
                <button class="btn btn-login" type="submit">Se connecter</button>
            </form>
        </div>

        <footer class="login-pied">
            Accès réservé au personnel du garage · Garage Manager © 2026
        </footer>
    </main>

    <!-- Panneau de droite : présentation de l'application -->
    <aside class="login-vitrine" aria-hidden="true">
        <h2>Pilotez votre atelier, de l'accueil à la facture.</h2>
        <p>Ordres de réparation, stock de pièces et facturation, au même endroit.</p>
        <ul>
            <li><svg viewBox="0 0 24 24"><path d="M14.7 6.3a4 4 0 0 0-5.4 5.4L3 18l3 3 6.3-6.3a4 4 0 0 0 5.4-5.4l-2.5 2.5-2.4-.6-.6-2.4z"/></svg>Suivi des véhicules et des réparations</li>
            <li><svg viewBox="0 0 24 24"><path d="M21 8l-9-5-9 5v8l9 5 9-5z"/><path d="M3 8l9 5 9-5M12 13v8"/></svg>Stock et alertes de réapprovisionnement</li>
            <li><svg viewBox="0 0 24 24"><path d="M6 2h9l5 5v15H6z"/><path d="M14 2v6h6M9 13h8M9 17h6"/></svg>Factures et paiements en FCFA</li>
        </ul>
        <div class="zone-tablette">
            <div class="tablette"><img src="img/apercu_tableau_de_bord.jpg" alt=""></div>
        </div>
    </aside>
</div>
<script src="js/script.js"></script>
</body>
</html>
