<?php
// Recherche globale : véhicules, clients, ordres, factures et pièces
// Chaque rubrique n'apparaît que si la fonction de l'employé y donne accès.
require_once('fonctions.php');
exiger_droit();

$q = trim($_GET['q'] ?? '');
$like = '%' . $q . '%';
$r = ['vehicules' => [], 'clients' => [], 'ordres' => [], 'factures' => [], 'pieces' => []];

if ($q !== '') {
    if (peut('clients')) {
        // Les plaques s'écrivent avec ou sans tirets : on compare sans eux
        $plaque = '%' . str_replace(['-', ' '], '', $q) . '%';
        $r['vehicules'] = toutes_lignes($conn, "SELECT v.id_vehicule, v.immatriculation, m.marque, m.nom_modele, c.id_client, c.nom, c.prenom
                FROM vehicule v JOIN modele m ON m.id_modele = v.id_modele JOIN client c ON c.id_client = v.id_client
                WHERE REPLACE(REPLACE(v.immatriculation, '-', ''), ' ', '') LIKE ? OR v.numero_chassis LIKE ?
                   OR CONCAT(m.marque, ' ', m.nom_modele) LIKE ?
                ORDER BY v.immatriculation LIMIT 20", [$plaque, $like, $like]);
        $r['clients'] = toutes_lignes($conn, "SELECT id_client, nom, prenom, telephone, type_client FROM client
                WHERE nom LIKE ? OR prenom LIKE ? OR CONCAT(COALESCE(prenom, ''), ' ', nom) LIKE ? OR REPLACE(telephone, ' ', '') LIKE ?
                ORDER BY nom, prenom LIMIT 20", [$like, $like, $like, '%' . str_replace(' ', '', $q) . '%']);
    }
    if (peut('ordres')) {
        // « OR-0056 », « 0056 » ou « 56 » retrouvent l'ordre n° 56
        $num = preg_match('/^(?:OR-?)?0*(\d+)$/i', $q, $m) ? (int)$m[1] : 0;
        $r['ordres'] = toutes_lignes($conn, 'SELECT * FROM v_ordre WHERE id_ordre = ? OR motif LIKE ?
                ORDER BY id_ordre = ? DESC, date_ouverture DESC LIMIT 20', [$num, $like, $num]);
    }
    if (peut('facturation')) {
        $r['factures'] = toutes_lignes($conn, 'SELECT s.*, o.client_nom, o.client_prenom, o.immatriculation FROM v_situation_facture s
                JOIN v_ordre o ON o.id_ordre = s.id_ordre WHERE s.numero_facture LIKE ? ORDER BY s.date_emission DESC LIMIT 20', [$like]);
    }
    if (peut('stock')) {
        $r['pieces'] = toutes_lignes($conn, 'SELECT * FROM piece WHERE reference LIKE ? OR designation LIKE ? ORDER BY designation LIMIT 20', [$like, $like]);
    }
}

// Un seul résultat : on ouvre directement la fiche
$total = array_sum(array_map('count', $r));
if ($total === 1) {
    if ($r['vehicules']) rediriger('vehicule.php?id=' . $r['vehicules'][0]['id_vehicule']);
    if ($r['clients'])   rediriger('client.php?id=' . $r['clients'][0]['id_client']);
    if ($r['ordres'])    rediriger('ordre.php?id=' . $r['ordres'][0]['id_ordre']);
    if ($r['factures'])  rediriger('facture.php?id=' . $r['factures'][0]['id_facture']);
}

$titre = 'Recherche';
$page_active = '';
$sur_titre = $q === '' ? 'Tapez une plaque, un nom, un téléphone, un n° d\'ordre ou de facture' : $total . ' résultat' . ($total > 1 ? 's' : '') . ' pour « ' . h($q) . ' »';
require('entete.php');
?>
<?php if ($q !== '' && $total === 0): ?>
    <div class="carte resultats-vide">Aucun résultat pour « <?= h($q) ?> ».</div>
<?php endif; ?>

<?php if ($r['vehicules']): ?>
<div class="carte">
    <div class="c-tete"><h2>Véhicules</h2><span class="muted"><?= count($r['vehicules']) ?></span></div>
    <table><tbody>
    <?php foreach ($r['vehicules'] as $v): ?>
        <tr><td style="width:160px"><?= plaque($v['immatriculation'], $v['id_vehicule']) ?></td><td><?= h($v['marque'] . ' ' . $v['nom_modele']) ?></td>
            <td><a href="client.php?id=<?= $v['id_client'] ?>"><?= h(nom_client($v)) ?></a></td></tr>
    <?php endforeach; ?>
    </tbody></table>
</div>
<?php endif; ?>

<?php if ($r['clients']): ?>
<div class="carte">
    <div class="c-tete"><h2>Clients</h2><span class="muted"><?= count($r['clients']) ?></span></div>
    <table><tbody>
    <?php foreach ($r['clients'] as $c): ?>
        <tr><td><a href="client.php?id=<?= $c['id_client'] ?>"><b><?= h(nom_client($c)) ?></b></a></td><td><?= h(libelle($c['type_client'])) ?></td><td class="mono"><?= h($c['telephone']) ?></td></tr>
    <?php endforeach; ?>
    </tbody></table>
</div>
<?php endif; ?>

<?php if ($r['ordres']): ?>
<div class="carte">
    <div class="c-tete"><h2>Ordres de réparation</h2><span class="muted"><?= count($r['ordres']) ?></span></div>
    <table><tbody>
    <?php foreach ($r['ordres'] as $o): ?>
        <tr><td style="width:100px"><a class="mono" href="ordre.php?id=<?= $o['id_ordre'] ?>"><?= num_ordre($o['id_ordre']) ?></a></td><td><?= plaque($o['immatriculation']) ?></td>
            <td><?= h(nom_client($o, 'client_')) ?></td><td><?= h($o['motif']) ?></td><td><?= statut($o['statut_ordre']) ?></td><td class="mono"><?= date_fr($o['date_ouverture']) ?></td></tr>
    <?php endforeach; ?>
    </tbody></table>
</div>
<?php endif; ?>

<?php if ($r['factures']): ?>
<div class="carte">
    <div class="c-tete"><h2>Factures</h2><span class="muted"><?= count($r['factures']) ?></span></div>
    <table><tbody>
    <?php foreach ($r['factures'] as $f): ?>
        <tr><td><a class="mono" href="facture.php?id=<?= $f['id_facture'] ?>"><?= h($f['numero_facture']) ?></a></td><td class="mono"><?= date_fr($f['date_emission']) ?></td>
            <td><?= h(nom_client($f, 'client_')) ?></td><td class="montant"><?= fcfa($f['montant_ttc'], false) ?></td>
            <td><?= $f['reste_a_payer'] > 0 ? '<span class="statut s-alerte">À encaisser</span>' : '<span class="statut s-ok">Soldée</span>' ?></td></tr>
    <?php endforeach; ?>
    </tbody></table>
</div>
<?php endif; ?>

<?php if ($r['pieces']): ?>
<div class="carte">
    <div class="c-tete"><h2>Pièces</h2><span class="muted"><?= count($r['pieces']) ?></span></div>
    <table><tbody>
    <?php foreach ($r['pieces'] as $p): ?>
        <tr><td class="mono" style="width:140px"><?= h($p['reference']) ?></td><td><?= h($p['designation']) ?></td><td class="montant"><?= fcfa($p['prix_vente'], false) ?></td>
            <td class="montant"<?= $p['quantite_stock'] <= $p['seuil_alerte'] ? ' style="color:var(--orange-fonce)"' : '' ?>>stock <?= $p['quantite_stock'] ?></td></tr>
    <?php endforeach; ?>
    </tbody></table>
</div>
<?php endif; ?>
<?php require('pied.php'); ?>
