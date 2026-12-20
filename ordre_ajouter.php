<?php
require_once('fonctions.php');
exiger_droit('clients');

// UC-02 : ouvrir un ordre. Le client est retrouvé par le véhicule (R3).
if (est_post()) {
    $id = null;
    $ok = tenter(function () use ($conn, &$id) {
        requete($conn, 'INSERT INTO ordre_reparation (date_ouverture, km_entree, motif, id_vehicule, id_employe) VALUES (?, ?, ?, ?, ?)',
            [champ('date_ouverture') ?? date('Y-m-d'), entier('km_entree'), champ('motif'), entier('id_vehicule'), (int)utilisateur()['id_employe']]);
        $id = mysqli_insert_id($conn);
    }, 'Ordre ouvert.');
    rediriger($ok ? 'ordre.php?id=' . $id : 'ordre_ajouter.php?vehicule=' . (int)entier('id_vehicule'));
}

$id_client = (int)($_GET['client'] ?? 0);
$id_vehicule = (int)($_GET['vehicule'] ?? 0);
$sql = 'SELECT v.id_vehicule, v.immatriculation, m.marque, m.nom_modele, c.nom, c.prenom,
               (SELECT MAX(km_entree) FROM ordre_reparation o WHERE o.id_vehicule = v.id_vehicule AND o.statut_ordre <> \'annule\') AS dernier_km
        FROM vehicule v JOIN modele m ON m.id_modele = v.id_modele JOIN client c ON c.id_client = v.id_client';
$vehicules = $id_client
    ? toutes_lignes($conn, $sql . ' WHERE v.id_client = ? ORDER BY v.immatriculation', [$id_client])
    : toutes_lignes($conn, $sql . ' ORDER BY v.immatriculation');

$liste = [];
$km = [];
foreach ($vehicules as $v) {
    $liste[$v['id_vehicule']] = $v['immatriculation'] . ' · ' . $v['marque'] . ' ' . $v['nom_modele'] . ' · ' . nom_client($v);
    $km[$v['id_vehicule']] = $v['dernier_km'];
}
if (!$id_vehicule && count($vehicules) === 1) $id_vehicule = $vehicules[0]['id_vehicule'];

$titre = 'Ouvrir un ordre de réparation';
$page_active = 'ordres';
$sur_titre = '<a href="ordres.php">Ordres de réparation</a>';
require('entete.php');
?>
<div class="carte" style="max-width:760px">
    <?php if (!$vehicules): ?>
        <p class="vide">Aucun véhicule. <a href="clients.php?ajout#ajout">Enregistrez d'abord le client et son véhicule.</a></p>
    <?php else: ?>
    <form method="post">
        <div class="form-grille">
            <div class="champ large">
                <label for="id_vehicule">Véhicule *</label>
                <select name="id_vehicule" id="id_vehicule" required data-km='<?= h(json_encode($km)) ?>'><?= options($liste, $id_vehicule, 'Choisir le véhicule') ?></select>
                <span class="muted" style="font-size:12px">Le client de l'ordre est le propriétaire du véhicule. Véhicule absent ? <a href="clients.php">Ajoutez-le depuis la fiche du client.</a></span>
            </div>
            <div class="champ"><label>Date d'ouverture *</label><input type="date" name="date_ouverture" required value="<?= date('Y-m-d') ?>"></div>
            <div class="champ"><label for="km_entree">Kilométrage à l'entrée *</label><input type="number" name="km_entree" id="km_entree" min="0" required class="mono">
                <span class="muted" style="font-size:12px" id="km_aide"></span></div>
            <div class="champ large"><label>Motif déclaré par le client *</label><textarea name="motif" rows="3" required maxlength="255"></textarea></div>
        </div>
        <div class="form-actions"><button class="btn" type="submit">Ouvrir l'ordre</button><a class="btn sec" href="ordres.php">Annuler</a></div>
    </form>
    <?php endif; ?>
</div>
<?php require('pied.php'); ?>
