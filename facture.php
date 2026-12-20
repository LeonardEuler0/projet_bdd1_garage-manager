<?php
require_once('fonctions.php');
exiger_droit('facturation');

$id = (int)($_GET['id'] ?? 0);
$f = une_ligne($conn, 'SELECT s.*, o.*, c.adresse AS client_adresse FROM v_situation_facture s JOIN v_ordre o ON o.id_ordre = s.id_ordre
                       JOIN client c ON c.id_client = o.id_client WHERE s.id_facture = ?', [$id]);
if (!$f) { flash('erreur', 'Facture introuvable.'); rediriger('factures.php'); }

$lignes = toutes_lignes($conn, "SELECT p.libelle_prestation AS libelle, SUM(r.heures_passees) AS quantite, 'h' AS unite, SUM(r.prix_applique) AS total
        FROM realiser r JOIN prestation p ON p.id_prestation = r.id_prestation WHERE r.id_ordre = ? GROUP BY p.id_prestation, p.libelle_prestation", [$f['id_ordre']]);
$pieces = toutes_lignes($conn, "SELECT CONCAT(p.designation, ' (', p.reference, ')') AS libelle, u.quantite, u.prix_unitaire, u.quantite * u.prix_unitaire AS total
        FROM utiliser u JOIN piece p ON p.id_piece = u.id_piece WHERE u.id_ordre = ?", [$f['id_ordre']]);
$paiements = toutes_lignes($conn, 'SELECT * FROM paiement WHERE id_ordre = ? ORDER BY date_paiement', [$f['id_ordre']]);

$titre = 'Facture ' . $f['numero_facture'];
$page_active = 'factures';
$sur_titre = '<a href="factures.php">Factures</a> · <a href="ordre.php?id=' . $f['id_ordre'] . '">' . num_ordre($f['id_ordre']) . '</a>';
$actions = '<button class="btn sec" type="button" onclick="window.print()">Imprimer</button>';
require('entete.php');
?>
<div class="facture-doc">
    <div class="entete">
        <div>
            <img src="img/logo_complet_transparent.png" alt="Garage Manager" class="logo-facture">
        </div>
        <div class="droite">
            <h2 style="font-size:20px">FACTURE</h2>
            <p class="mono"><?= h($f['numero_facture']) ?></p>
            <p class="muted">Émise le <?= date_fr($f['date_emission']) ?></p>
        </div>
    </div>

    <div class="grille-2" style="margin-bottom:24px">
        <div>
            <h3 class="muted">Client</h3>
            <p><b><?= h(nom_client($f, 'client_')) ?></b></p>
            <p><?= h($f['client_adresse']) ?></p>
            <p class="mono"><?= h($f['client_telephone']) ?></p>
        </div>
        <div>
            <h3 class="muted">Véhicule</h3>
            <p><?= plaque($f['immatriculation']) ?> <?= h($f['marque'] . ' ' . $f['nom_modele']) ?></p>
            <p>Kilométrage : <span class="mono"><?= fcfa($f['km_entree'], false) ?> km</span></p>
            <p>Ordre <span class="mono"><?= num_ordre($f['id_ordre']) ?></span> du <?= date_fr($f['date_ouverture']) ?></p>
        </div>
    </div>

    <table>
        <thead><tr><th>Désignation</th><th class="droite">Quantité</th><th class="montant">Prix unitaire</th><th class="montant">Total HT</th></tr></thead>
        <tbody>
        <?php foreach ($lignes as $l): ?>
            <tr><td>Main-d'œuvre · <?= h($l['libelle']) ?></td><td class="montant"><?= rtrim(rtrim(number_format($l['quantite'], 2, ',', ''), '0'), ',') ?> h</td><td class="montant"></td><td class="montant"><?= fcfa($l['total'], false) ?></td></tr>
        <?php endforeach; ?>
        <?php foreach ($pieces as $l): ?>
            <tr><td><?= h($l['libelle']) ?></td><td class="montant"><?= $l['quantite'] ?></td><td class="montant"><?= fcfa($l['prix_unitaire'], false) ?></td><td class="montant"><?= fcfa($l['total'], false) ?></td></tr>
        <?php endforeach; ?>
        </tbody>
    </table>

    <div class="totaux" style="margin-top:18px">
        <div><span>Total HT</span><span><?= fcfa($f['montant_ht'], false) ?></span></div>
        <div><span>TVA <?= rtrim(rtrim(number_format($f['taux_tva'], 2, ',', ''), '0'), ',') ?> %</span><span><?= fcfa($f['montant_ttc'] - $f['montant_ht'], false) ?></span></div>
        <div class="total"><span>Total TTC</span><span><?= fcfa($f['montant_ttc']) ?></span></div>
        <?php foreach ($paiements as $p): ?>
            <div class="muted"><span><?= h(libelle($p['nature'])) ?> du <?= date_fr($p['date_paiement']) ?> (<?= h(libelle($p['mode_paiement'])) ?>)</span><span>− <?= fcfa($p['montant'], false) ?></span></div>
        <?php endforeach; ?>
        <div class="reste"><span>Reste à payer</span><span><?= fcfa(max(0, $f['reste_a_payer'])) ?></span></div>
    </div>
</div>
<?php require('pied.php'); ?>
