<?php
require_once('fonctions.php');
exiger_droit('ordres');

$filtres = ['actifs' => 'En atelier', 'ouvert' => 'Ouverts', 'en_cours' => 'En cours', 'termine' => 'Terminés', 'facture' => 'Facturés', 'annule' => 'Annulés', 'tous' => 'Tous'];
$f = $_GET['statut'] ?? 'actifs';
if (!isset($filtres[$f])) $f = 'actifs';
$q = trim($_GET['q'] ?? '');

$where = [];
$params = [];
if ($f === 'actifs') {
    $where[] = "o.statut_ordre IN ('ouvert','en_cours','termine')";
} elseif ($f !== 'tous') {
    $where[] = 'o.statut_ordre = ?';
    $params[] = $f;
}
if ($q !== '') {
    $where[] = '(o.immatriculation LIKE ? OR o.client_nom LIKE ? OR o.motif LIKE ?)';
    array_push($params, "%$q%", "%$q%", "%$q%");
}
$sql = 'SELECT o.*, mo.main_oeuvre + mo.pieces AS montant_ht FROM v_ordre o JOIN v_montant_ordre mo ON mo.id_ordre = o.id_ordre'
     . ($where ? ' WHERE ' . implode(' AND ', $where) : '')
     . ' ORDER BY o.date_ouverture DESC, o.id_ordre DESC';
$ordres = toutes_lignes($conn, $sql, $params);

$titre = 'Ordres de réparation';
$page_active = 'ordres';
$sur_titre = count($ordres) . ' ordre' . (count($ordres) > 1 ? 's' : '');
$actions = peut('clients') ? '<a class="btn" href="ordre_ajouter">+ Ouvrir un ordre</a>' : '';
require('entete.php');
?>
<div class="filtres">
    <?php foreach ($filtres as $cle => $lib): ?>
        <a href="<?= page_courante() ?>?statut=<?= $cle ?>" class="<?= $f === $cle ? 'actif' : '' ?>"><?= $lib ?></a>
    <?php endforeach; ?>
</div>
<div class="carte">
    <div class="c-tete">
        <form method="get" class="form-ligne recherche" style="flex:1">
            <input type="hidden" name="statut" value="<?= h($f) ?>">
            <div class="champ"><input name="q" value="<?= h($q) ?>" placeholder="Immatriculation, client ou motif"></div>
            <button class="btn sec" type="submit">Rechercher</button>
        </form>
    </div>
    <div class="table-wrap">
    <table>
        <thead><tr><th>N°</th><th>Véhicule</th><th>Client</th><th>Motif</th><th>Statut</th><th>Ouvert le</th><th class="montant">Montant HT</th></tr></thead>
        <tbody>
        <?php foreach ($ordres as $o): ?>
            <tr>
                <td><a class="mono" href="ordre/<?= $o['id_ordre'] ?>"><?= num_ordre($o['id_ordre']) ?></a></td>
                <td><?= plaque($o['immatriculation']) ?><span class="sous"><?= h($o['marque'] . ' ' . $o['nom_modele']) ?></span></td>
                <td><?= h(nom_client($o, 'client_')) ?></td>
                <td><?= h($o['motif']) ?></td>
                <td><?= statut($o['statut_ordre']) ?></td>
                <td class="mono"><?= date_fr($o['date_ouverture']) ?></td>
                <td class="montant"><?= fcfa($o['montant_ht'], false) ?></td>
            </tr>
        <?php endforeach; ?>
        <?php if (!$ordres): ?><tr><td colspan="7" class="vide">Aucun ordre.</td></tr><?php endif; ?>
        </tbody>
    </table>
    </div>
</div>
<?php require('pied.php'); ?>
