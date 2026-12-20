<?php
require_once('fonctions.php');
exiger_droit();

$jours = ['dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi'];
$mois  = ['', 'janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];
$aujourdhui = ucfirst($jours[date('w')]) . ' ' . date('j') . ' ' . $mois[(int)date('n')] . ' ' . date('Y');

// Indicateurs
$nb_en_cours  = une_valeur($conn, "SELECT COUNT(*) FROM ordre_reparation WHERE statut_ordre IN ('ouvert','en_cours')");
$nb_ouverts   = une_valeur($conn, "SELECT COUNT(*) FROM ordre_reparation WHERE statut_ordre = 'ouvert'");
$nb_termines  = une_valeur($conn, "SELECT COUNT(*) FROM ordre_reparation WHERE statut_ordre = 'termine'");
$encaisse     = une_valeur($conn, "SELECT COALESCE(SUM(montant),0) FROM paiement WHERE DATE_FORMAT(date_paiement,'%Y-%m') = DATE_FORMAT(CURRENT_DATE,'%Y-%m')");
$impayes      = une_ligne($conn, "SELECT COUNT(*) AS nb, COALESCE(SUM(reste_a_payer),0) AS total FROM v_situation_facture WHERE reste_a_payer > 0");
$nb_alertes   = une_valeur($conn, "SELECT COUNT(*) FROM v_alerte_stock");

// Ordres en cours ou terminés à facturer
$ordres = toutes_lignes($conn, "SELECT * FROM v_ordre WHERE statut_ordre IN ('ouvert','en_cours','termine')
                                ORDER BY FIELD(statut_ordre,'termine','en_cours','ouvert'), date_ouverture DESC LIMIT 10");
$alertes = toutes_lignes($conn, "SELECT * FROM v_alerte_stock ORDER BY manque DESC, designation LIMIT 6");

$titre = 'Tableau de bord';
$page_active = 'index';
$sur_titre = h($aujourdhui);
$actions = '';
if (peut('clients')) $actions .= '<a class="btn sec" href="clients.php?ajout#ajout">Nouveau client</a>';
if (peut('clients')) $actions .= '<a class="btn" href="ordre_ajouter.php">+ Ouvrir un ordre</a>';
require('entete.php');
?>
<section class="kpis">
    <div class="kpi"><span class="k-lib">Ordres en cours</span><span class="k-val"><?= $nb_en_cours ?></span><span class="k-sub">dont <?= $nb_ouverts ?> pas encore commencé<?= $nb_ouverts > 1 ? 's' : '' ?></span></div>
    <div class="kpi"><span class="k-lib">Terminés à facturer</span><span class="k-val"><?= $nb_termines ?></span><span class="k-sub">véhicules prêts</span></div>
    <?php if (peut('facturation')): ?>
    <div class="kpi"><span class="k-lib">Encaissé ce mois</span><span class="k-val"><?= fcfa($encaisse, false) ?></span><span class="k-sub">FCFA</span></div>
    <div class="kpi"><span class="k-lib">Reste à encaisser</span><span class="k-val"><?= fcfa($impayes['total'], false) ?></span><span class="k-sub"><?= $impayes['nb'] ?> facture<?= $impayes['nb'] > 1 ? 's' : '' ?> non soldée<?= $impayes['nb'] > 1 ? 's' : '' ?></span></div>
    <?php endif; ?>
    <div class="kpi<?= $nb_alertes ? ' alerte' : '' ?>"><span class="k-lib">Pièces sous seuil</span><span class="k-val"><?= $nb_alertes ?></span><span class="k-sub">à réapprovisionner</span></div>
</section>

<section class="grille">
    <div class="carte">
        <div class="c-tete"><h2>Ordres de réparation ouverts</h2><a href="ordres.php">Tout voir</a></div>
        <div class="table-wrap">
        <table>
            <thead><tr><th>N°</th><th>Véhicule</th><th>Client</th><th>Motif</th><th>Statut</th><th>Ouvert le</th></tr></thead>
            <tbody>
            <?php foreach ($ordres as $o): ?>
                <tr>
                    <td><a class="mono" href="ordre.php?id=<?= $o['id_ordre'] ?>"><?= num_ordre($o['id_ordre']) ?></a></td>
                    <td><?= plaque($o['immatriculation'], $o['id_vehicule']) ?><span class="sous"><?= h($o['marque'] . ' ' . $o['nom_modele']) ?></span></td>
                    <td><?= h(nom_client($o, 'client_')) ?></td>
                    <td><?= h($o['motif']) ?></td>
                    <td><?= statut($o['statut_ordre']) ?></td>
                    <td class="mono"><?= date_fr($o['date_ouverture']) ?></td>
                </tr>
            <?php endforeach; ?>
            <?php if (!$ordres): ?><tr><td colspan="6" class="vide">Aucun ordre en cours.</td></tr><?php endif; ?>
            </tbody>
        </table>
        </div>
    </div>

    <div class="carte">
        <div class="c-tete"><h2>Stock à réapprovisionner</h2><?php if (peut('achats')): ?><a href="achats.php">Commander</a><?php endif; ?></div>
        <table>
            <tbody>
            <?php foreach ($alertes as $p): ?>
                <tr>
                    <td><b><?= h($p['designation']) ?></b><span class="sous mono"><?= h($p['reference']) ?></span></td>
                    <td class="montant <?= $p['quantite_stock'] == 0 ? 'nowrap' : '' ?>" style="<?= $p['quantite_stock'] == 0 ? 'color:var(--orange-fonce)' : '' ?>"><?= $p['quantite_stock'] ?> / <?= $p['seuil_alerte'] ?></td>
                </tr>
            <?php endforeach; ?>
            <?php if (!$alertes): ?><tr><td class="vide">Aucune pièce sous le seuil.</td></tr><?php endif; ?>
            </tbody>
        </table>
    </div>
</section>
<?php require('pied.php'); ?>
