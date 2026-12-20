<?php
require_once('fonctions.php');
exiger_droit('facturation');

$filtres = ['toutes' => 'Toutes', 'impayees' => 'Non soldées', 'soldees' => 'Soldées'];
$f = $_GET['filtre'] ?? 'toutes';
if (!isset($filtres[$f])) $f = 'toutes';
$where = $f === 'impayees' ? 'WHERE s.reste_a_payer > 0' : ($f === 'soldees' ? 'WHERE s.reste_a_payer <= 0' : '');

$factures = toutes_lignes($conn, "SELECT s.*, o.immatriculation, o.id_vehicule, o.client_nom, o.client_prenom, o.id_client
        FROM v_situation_facture s JOIN v_ordre o ON o.id_ordre = s.id_ordre $where
        ORDER BY s.date_emission DESC, s.id_facture DESC");
$a_facturer = toutes_lignes($conn, "SELECT o.*, mo.main_oeuvre + mo.pieces AS montant_ht FROM v_ordre o JOIN v_montant_ordre mo ON mo.id_ordre = o.id_ordre
        WHERE o.statut_ordre = 'termine' ORDER BY o.date_cloture");
$totaux = une_ligne($conn, 'SELECT COALESCE(SUM(montant_ttc),0) AS ttc, COALESCE(SUM(montant_paye),0) AS paye, COALESCE(SUM(reste_a_payer),0) AS reste FROM v_situation_facture');

$titre = 'Factures';
$page_active = 'factures';
$sur_titre = count($factures) . ' facture' . (count($factures) > 1 ? 's' : '');
require('entete.php');
?>
<section class="kpis">
    <div class="kpi"><span class="k-lib">Total facturé TTC</span><span class="k-val"><?= fcfa($totaux['ttc'], false) ?></span><span class="k-sub">FCFA</span></div>
    <div class="kpi"><span class="k-lib">Encaissé sur factures</span><span class="k-val"><?= fcfa($totaux['paye'], false) ?></span><span class="k-sub">FCFA</span></div>
    <div class="kpi<?= $totaux['reste'] > 0 ? ' alerte' : '' ?>"><span class="k-lib">Reste à encaisser</span><span class="k-val"><?= fcfa($totaux['reste'], false) ?></span><span class="k-sub">FCFA</span></div>
</section>

<?php if ($a_facturer): ?>
<div class="carte">
    <div class="c-tete"><h2>Ordres terminés à facturer</h2></div>
    <table>
        <thead><tr><th>N°</th><th>Véhicule</th><th>Client</th><th>Terminé le</th><th class="montant">Montant HT</th><th></th></tr></thead>
        <tbody>
        <?php foreach ($a_facturer as $o): ?>
            <tr>
                <td class="mono"><?= num_ordre($o['id_ordre']) ?></td>
                <td><?= plaque($o['immatriculation'], $o['id_vehicule']) ?></td>
                <td><?= h(nom_client($o, 'client_')) ?></td>
                <td class="mono"><?= date_fr($o['date_cloture']) ?></td>
                <td class="montant"><?= fcfa($o['montant_ht'], false) ?></td>
                <td class="droite"><a class="btn petit" href="ordre.php?id=<?= $o['id_ordre'] ?>">Facturer</a></td>
            </tr>
        <?php endforeach; ?>
        </tbody>
    </table>
</div>
<?php endif; ?>

<div class="filtres">
    <?php foreach ($filtres as $cle => $lib): ?>
        <a href="?filtre=<?= $cle ?>" class="<?= $f === $cle ? 'actif' : '' ?>"><?= $lib ?></a>
    <?php endforeach; ?>
</div>
<div class="carte">
    <div class="table-wrap">
    <table>
        <thead><tr><th>Facture</th><th>Date</th><th>Ordre</th><th>Véhicule</th><th>Client</th><th class="montant">TTC</th><th class="montant">Payé</th><th class="montant">Reste</th><th>État</th></tr></thead>
        <tbody>
        <?php foreach ($factures as $fa): ?>
            <tr>
                <td><a class="mono" href="facture.php?id=<?= $fa['id_facture'] ?>"><?= h($fa['numero_facture']) ?></a></td>
                <td class="mono"><?= date_fr($fa['date_emission']) ?></td>
                <td><a class="mono" href="ordre.php?id=<?= $fa['id_ordre'] ?>"><?= num_ordre($fa['id_ordre']) ?></a></td>
                <td><?= plaque($fa['immatriculation'], $fa['id_vehicule']) ?></td>
                <td><a href="client.php?id=<?= $fa['id_client'] ?>"><?= h(nom_client($fa, 'client_')) ?></a></td>
                <td class="montant"><?= fcfa($fa['montant_ttc'], false) ?></td>
                <td class="montant"><?= fcfa($fa['montant_paye'], false) ?></td>
                <td class="montant"><?= $fa['reste_a_payer'] > 0 ? '<b>' . fcfa($fa['reste_a_payer'], false) . '</b>' : '0' ?></td>
                <td><?= $fa['reste_a_payer'] > 0 ? '<span class="statut s-alerte">À encaisser</span>' : '<span class="statut s-ok">Soldée</span>' ?></td>
            </tr>
        <?php endforeach; ?>
        <?php if (!$factures): ?><tr><td colspan="9" class="vide">Aucune facture.</td></tr><?php endif; ?>
        </tbody>
    </table>
    </div>
</div>
<?php require('pied.php'); ?>
