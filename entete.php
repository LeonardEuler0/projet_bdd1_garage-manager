<?php
// En-tête commun : à inclure après avoir défini $titre et $page_active.
// Variables optionnelles : $sur_titre (petite ligne au-dessus du titre),
// $actions (HTML des boutons à droite du titre), $avec_graphiques.
$u = utilisateur();
$nb_alertes = (int)une_valeur($conn, 'SELECT COUNT(*) FROM v_alerte_stock');
// Icônes au trait (SVG), une par entrée du menu
const ICONES = [
    'index' => '<rect x="3" y="3" width="7" height="9" rx="1"/><rect x="14" y="3" width="7" height="5" rx="1"/><rect x="14" y="12" width="7" height="9" rx="1"/><rect x="3" y="16" width="7" height="5" rx="1"/>',
    'ordres' => '<path d="M14.7 6.3a4 4 0 0 0-5.4 5.4L3 18l3 3 6.3-6.3a4 4 0 0 0 5.4-5.4l-2.5 2.5-2.4-.6-.6-2.4z"/>',
    'clients' => '<circle cx="9" cy="8" r="4"/><path d="M2 21c0-4 3-7 7-7s7 3 7 7"/><path d="M16 4a4 4 0 0 1 0 8M22 21c0-3-1.5-5.5-4-6.5"/>',
    'vehicules' => '<path d="M5 17h14M3 13l2-6h14l2 6v4h-2M5 17H3v-4"/><circle cx="7.5" cy="17" r="2"/><circle cx="16.5" cy="17" r="2"/>',
    'factures' => '<path d="M6 2h9l5 5v15H6z"/><path d="M14 2v6h6M9 13h8M9 17h6"/>',
    'paiements' => '<rect x="2" y="6" width="20" height="13" rx="2"/><path d="M2 10h20M6 15h4"/>',
    'stock' => '<path d="M21 8l-9-5-9 5v8l9 5 9-5z"/><path d="M3 8l9 5 9-5M12 13v8"/>',
    'achats' => '<circle cx="9" cy="20" r="1.5"/><circle cx="18" cy="20" r="1.5"/><path d="M2 3h3l2.5 12h12L22 7H6.2"/>',
    'fournisseurs' => '<path d="M1 7h13v10H1zM14 11h4l3 3v3h-7"/><circle cx="5" cy="18" r="2"/><circle cx="17" cy="18" r="2"/>',
    'catalogue' => '<path d="M4 4h16v4H4zM4 10h16v4H4zM4 16h16v4H4z"/>',
    'employes' => '<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.4 3.6-8 8-8s8 3.6 8 8"/>',
    'statistiques' => '<path d="M3 21h18M6 17V10M11 17V5M16 17v-5M21 17V8"/>',
];
function icone($cle) {
    return '<svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">' . (ICONES[$cle] ?? '') . '</svg>';
}
$menu = [
    'Atelier' => [
        'index'     => ['Tableau de bord', 'index.php', null],
        'ordres'    => ['Ordres de réparation', 'ordres.php', 'ordres'],
        'clients'   => ['Clients', 'clients.php', 'clients'],
        'vehicules' => ['Véhicules', 'vehicules.php', 'clients'],
    ],
    'Caisse' => [
        'factures'  => ['Factures', 'factures.php', 'facturation'],
        'paiements' => ['Paiements', 'paiements.php', 'facturation'],
    ],
    'Magasin' => [
        'stock'        => ['Pièces & stock', 'stock.php', 'stock'],
        'achats'       => ['Achats', 'achats.php', 'achats'],
        'fournisseurs' => ['Fournisseurs', 'fournisseurs.php', 'achats'],
    ],
    'Gestion' => [
        'catalogue'    => ['Prestations & modèles', 'catalogue.php', 'catalogue'],
        'employes'     => ['Employés', 'employes.php', 'employes'],
        'statistiques' => ['Statistiques', 'statistiques.php', 'statistiques'],
    ],
];
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= h($titre) ?> · Garage Manager</title>
    <link rel="icon" href="img/favicon.ico" sizes="any">
    <link rel="icon" type="image/png" sizes="32x32" href="img/icone-32.png">
    <link rel="apple-touch-icon" href="img/icone-192.png">
    <link rel="stylesheet" href="css/style.css">
    <?php if (!empty($avec_graphiques)): ?>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4"></script>
    <?php endif; ?>
</head>
<body>
<div class="app">
    <aside class="side">
        <a href="index.php" class="logo logo-menu"><img src="img/logo_complet_sombre_transparent.png" alt="Garage Manager"></a>
        <nav>
            <?php foreach ($menu as $groupe => $liens):
                $visibles = array_filter($liens, fn($l) => $l[2] === null || peut($l[2]));
                if (!$visibles) continue; ?>
                <span class="groupe"><?= h($groupe) ?></span>
                <?php foreach ($visibles as $cle => [$libelle, $lien, $droit]): ?>
                    <a href="<?= $lien ?>" class="<?= $page_active === $cle ? 'actif' : '' ?>"><?= icone($cle) ?><?= h($libelle) ?>
                        <?php if ($cle === 'stock' && $nb_alertes > 0): ?><span class="compteur"><?= $nb_alertes ?></span><?php endif; ?>
                    </a>
                <?php endforeach; ?>
            <?php endforeach; ?>
        </nav>
        <div class="user">
            <span class="av"><?= h(mb_substr($u['prenom'], 0, 1) . mb_substr($u['nom'], 0, 1)) ?></span>
            <div><b><?= h($u['prenom'] . ' ' . $u['nom']) ?></b><small><?= h(libelle($u['fonction'])) ?> · <a href="logout.php">Déconnexion</a></small></div>
        </div>
    </aside>
    <main>
        <div class="barre-haut">
            <form action="recherche.php" method="get" class="recherche-globale" role="search">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
                <input name="q" id="recherche-globale" value="<?= basename($_SERVER['SCRIPT_NAME']) === 'recherche.php' ? h($_GET['q'] ?? '') : '' ?>" placeholder="Plaque, client, n° d'ordre ou de facture…" autocomplete="off" aria-label="Recherche globale">
                <kbd>/</kbd>
            </form>
        </div>
        <header class="titre">
            <div>
                <?php if (!empty($sur_titre)): ?><p class="sur"><?= $sur_titre ?></p><?php endif; ?>
                <h1><?= h($titre) ?></h1>
            </div>
            <?php if (!empty($actions)): ?><div class="actions"><?= $actions ?></div><?php endif; ?>
        </header>
        <?php afficher_flash(); ?>
