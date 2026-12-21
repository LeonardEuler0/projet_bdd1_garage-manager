<?php
require_once('fonctions.php');
exiger_droit('facturation');

$mois = $_GET['mois'] ?? date('Y-m');
if (!preg_match('/^\d{4}-\d{2}$/', $mois)) $mois = date('Y-m');

$paiements = toutes_lignes($conn, "SELECT p.*, o.immatriculation, o.id_vehicule, o.client_nom, o.client_prenom, f.numero_facture, f.id_facture
        FROM paiement p JOIN v_ordre o ON o.id_ordre = p.id_ordre LEFT JOIN facture f ON f.id_ordre = p.id_ordre
        WHERE DATE_FORMAT(p.date_paiement, '%Y-%m') = ? ORDER BY p.date_paiement DESC, p.id_paiement DESC", [$mois]);
$par_mode = toutes_lignes($conn, "SELECT mode_paiement, COUNT(*) AS nb, SUM(montant) AS total FROM paiement
        WHERE DATE_FORMAT(date_paiement, '%Y-%m') = ? GROUP BY mode_paiement ORDER BY total DESC", [$mois]);
$total = array_sum(array_column($paiements, 'montant'));
$liste_mois = array_column(toutes_lignes($conn, "SELECT DISTINCT DATE_FORMAT(date_paiement, '%Y-%m') AS m FROM paiement ORDER BY m DESC"), 'm');

$titre = 'Paiements';
$page_active = 'paiements';
$sur_titre = 'Encaissements de ' . h($mois) . ' · ' . fcfa($total);
require('entete.php');
?>
<div class="filtres">
    <?php foreach ($liste_mois as $m): ?><a href="<?= page_courante() ?>?mois=<?= $m ?>" class="<?= $m === $mois ? 'actif' : '' ?>"><?= $m ?></a><?php endforeach; ?>
</div>
<section class="grille">
    <div class="carte">
        <div class="table-wrap">
        <table>
            <thead><tr><th>Date</th><th>Ordre</th><th>Client</th><th>Nature</th><th>Mode</th><th>Référence</th><th class="montant">Montant</th></tr></thead>
            <tbody>
            <?php foreach ($paiements as $p): ?>
                <tr>
                    <td class="mono"><?= date_fr($p['date_paiement']) ?></td>
                    <td><a class="mono" href="ordre/<?= $p['id_ordre'] ?>"><?= num_ordre($p['id_ordre']) ?></a><?php if ($p['numero_facture']): ?><span class="sous mono"><?= h($p['numero_facture']) ?></span><?php endif; ?></td>
                    <td><?= h(nom_client($p, 'client_')) ?><span class="sous"><?= h($p['immatriculation']) ?></span></td>
                    <td><?= h(libelle($p['nature'])) ?></td>
                    <td><?= h(libelle($p['mode_paiement'])) ?></td>
                    <td class="mono"><?= h($p['reference_transaction']) ?></td>
                    <td class="montant"><?= fcfa($p['montant'], false) ?></td>
                </tr>
            <?php endforeach; ?>
            <?php if (!$paiements): ?><tr><td colspan="7" class="vide">Aucun paiement ce mois-ci.</td></tr><?php endif; ?>
            </tbody>
            <?php if ($paiements): ?><tfoot><tr><td colspan="6">Total</td><td class="montant"><?= fcfa($total, false) ?></td></tr></tfoot><?php endif; ?>
        </table>
        </div>
    </div>
    <div class="carte">
        <div class="c-tete"><h2>Par mode de paiement</h2></div>
        <table>
            <tbody>
            <?php foreach ($par_mode as $m): ?>
                <tr><td><?= h(libelle($m['mode_paiement'])) ?><span class="sous"><?= $m['nb'] ?> paiement<?= $m['nb'] > 1 ? 's' : '' ?></span></td><td class="montant"><?= fcfa($m['total'], false) ?></td></tr>
            <?php endforeach; ?>
            </tbody>
        </table>
        <p class="muted" style="font-size:12px;margin-top:10px">Un paiement s'enregistre depuis la page de l'ordre.</p>
    </div>
</section>
<?php require('pied.php'); ?>
