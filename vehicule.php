<?php
require_once('fonctions.php');
exiger_droit('clients');

$id = (int)($_GET['id'] ?? 0);
$v = une_ligne($conn, 'SELECT v.*, m.marque, m.nom_modele, m.carburant, c.nom, c.prenom, c.telephone
                       FROM vehicule v JOIN modele m ON m.id_modele = v.id_modele JOIN client c ON c.id_client = v.id_client
                       WHERE v.id_vehicule = ?', [$id]);
if (!$v) { flash('erreur', 'Véhicule introuvable.'); rediriger('vehicules.php'); }

if (est_post()) {
    tenter(fn() => requete($conn, 'UPDATE vehicule SET immatriculation = ?, numero_chassis = ?, couleur = ?, annee_mise_en_circulation = ?, id_modele = ? WHERE id_vehicule = ?',
        [strtoupper(champ('immatriculation')), champ('numero_chassis'), champ('couleur'), entier('annee'), entier('id_modele'), $id]), 'Véhicule modifié.');
    rediriger('vehicule.php?id=' . $id);
}

// UC-09 : historique complet du véhicule
$historique = toutes_lignes($conn, 'SELECT * FROM v_historique_vehicule WHERE id_vehicule = ? ORDER BY date_ouverture DESC, id_ordre DESC', [$id]);
$travaux = [];
foreach (toutes_lignes($conn, 'SELECT r.id_ordre, p.libelle_prestation FROM realiser r JOIN prestation p ON p.id_prestation = r.id_prestation
                               JOIN ordre_reparation o ON o.id_ordre = r.id_ordre WHERE o.id_vehicule = ?', [$id]) as $t) {
    $travaux[$t['id_ordre']][$t['libelle_prestation']] = true;
}

$modeles = [];
foreach (toutes_lignes($conn, 'SELECT * FROM modele ORDER BY marque, nom_modele') as $m) {
    $modeles[$m['id_modele']] = $m['marque'] . ' ' . $m['nom_modele'] . ' (' . libelle($m['carburant']) . ')';
}

$titre = $v['marque'] . ' ' . $v['nom_modele'];
$page_active = 'vehicules';
$sur_titre = '<a href="vehicules.php">Véhicules</a> · ' . plaque($v['immatriculation']);
$actions = peut('clients') ? '<a class="btn" href="ordre_ajouter.php?vehicule=' . $id . '">+ Ouvrir un ordre</a>' : '';
require('entete.php');
?>
<section class="grille">
    <div class="carte">
        <div class="c-tete"><h2>Historique des passages</h2><span class="muted"><?= count($historique) ?> ordre<?= count($historique) > 1 ? 's' : '' ?></span></div>
        <div class="table-wrap">
        <table>
            <thead><tr><th>N°</th><th>Date</th><th class="droite">Km</th><th>Motif et travaux</th><th>Statut</th><th class="montant">Montant HT</th></tr></thead>
            <tbody>
            <?php foreach ($historique as $o): ?>
                <tr>
                    <td><a class="mono" href="ordre.php?id=<?= $o['id_ordre'] ?>"><?= num_ordre($o['id_ordre']) ?></a></td>
                    <td class="mono"><?= date_fr($o['date_ouverture']) ?></td>
                    <td class="montant"><?= fcfa($o['km_entree'], false) ?></td>
                    <td><?= h($o['motif']) ?><?php if (!empty($travaux[$o['id_ordre']])): ?><span class="sous"><?= h(implode(', ', array_keys($travaux[$o['id_ordre']]))) ?></span><?php endif; ?></td>
                    <td><?= statut($o['statut_ordre']) ?></td>
                    <td class="montant"><?= fcfa($o['main_oeuvre'] + $o['pieces'], false) ?></td>
                </tr>
            <?php endforeach; ?>
            <?php if (!$historique): ?><tr><td colspan="6" class="vide">Ce véhicule n'est encore jamais passé à l'atelier.</td></tr><?php endif; ?>
            </tbody>
        </table>
        </div>
    </div>

    <div>
        <div class="carte">
            <div class="c-tete"><h2>Propriétaire</h2></div>
            <dl class="fiche">
                <dt>Client</dt><dd><a href="client.php?id=<?= $v['id_client'] ?>"><?= h(nom_client($v)) ?></a></dd>
                <dt>Téléphone</dt><dd class="mono"><?= h($v['telephone']) ?></dd>
            </dl>
        </div>
        <div class="carte">
            <div class="c-tete"><h2>Fiche du véhicule</h2></div>
            <form method="post">
                <div class="champ" style="margin-bottom:10px"><label>Immatriculation *</label><input name="immatriculation" required class="mono" value="<?= h($v['immatriculation']) ?>"></div>
                <div class="champ" style="margin-bottom:10px"><label>Modèle *</label><select name="id_modele" required><?= options($modeles, $v['id_modele']) ?></select></div>
                <div class="champ" style="margin-bottom:10px"><label>N° de châssis</label><input name="numero_chassis" class="mono" value="<?= h($v['numero_chassis']) ?>"></div>
                <div class="form-grille">
                    <div class="champ"><label>Couleur</label><input name="couleur" value="<?= h($v['couleur']) ?>"></div>
                    <div class="champ"><label>Année</label><input name="annee" type="number" min="1950" max="2100" value="<?= h($v['annee_mise_en_circulation']) ?>"></div>
                </div>
                <div class="form-actions"><button class="btn sec" type="submit">Enregistrer</button></div>
            </form>
        </div>
    </div>
</section>
<?php require('pied.php'); ?>
