<?php
require_once('fonctions.php');
exiger_droit('clients');

$q = trim($_GET['q'] ?? '');
$sql = "SELECT v.*, m.marque, m.nom_modele, m.carburant, c.nom, c.prenom,
               COUNT(o.id_ordre) AS nb_ordres, MAX(o.date_ouverture) AS derniere_visite, MAX(o.km_entree) AS dernier_km
        FROM vehicule v
        JOIN modele m ON m.id_modele = v.id_modele
        JOIN client c ON c.id_client = v.id_client
        LEFT JOIN ordre_reparation o ON o.id_vehicule = v.id_vehicule";
$params = [];
if ($q !== '') {
    $sql .= " WHERE v.immatriculation LIKE ? OR m.marque LIKE ? OR m.nom_modele LIKE ? OR c.nom LIKE ?";
    $params = array_fill(0, 4, '%' . $q . '%');
}
$sql .= " GROUP BY v.id_vehicule ORDER BY derniere_visite DESC, v.immatriculation";
$vehicules = toutes_lignes($conn, $sql, $params);

$titre = 'Véhicules';
$page_active = 'vehicules';
$sur_titre = count($vehicules) . ' véhicule' . (count($vehicules) > 1 ? 's' : '') . ' · un véhicule s\'ajoute depuis la fiche de son propriétaire';
require('entete.php');
?>
<div class="carte">
    <div class="c-tete">
        <form method="get" class="form-ligne recherche" style="flex:1">
            <div class="champ"><input name="q" value="<?= h($q) ?>" placeholder="Immatriculation, marque, propriétaire"></div>
            <button class="btn sec" type="submit">Rechercher</button>
        </form>
    </div>
    <div class="table-wrap">
    <table>
        <thead><tr><th>Immatriculation</th><th>Modèle</th><th>Propriétaire</th><th>Année</th><th class="droite">Dernier km</th><th class="droite">Passages</th><th>Dernière visite</th></tr></thead>
        <tbody>
        <?php foreach ($vehicules as $v): ?>
            <tr>
                <td><?= plaque($v['immatriculation'], $v['id_vehicule']) ?></td>
                <td><?= h($v['marque'] . ' ' . $v['nom_modele']) ?><span class="sous"><?= h(libelle($v['carburant'])) ?><?= $v['couleur'] ? ' · ' . h($v['couleur']) : '' ?></span></td>
                <td><a href="client.php?id=<?= $v['id_client'] ?>"><?= h(nom_client($v)) ?></a></td>
                <td class="mono"><?= h($v['annee_mise_en_circulation']) ?></td>
                <td class="montant"><?= $v['dernier_km'] !== null ? fcfa($v['dernier_km'], false) : '' ?></td>
                <td class="montant"><?= $v['nb_ordres'] ?></td>
                <td class="mono"><?= date_fr($v['derniere_visite']) ?></td>
            </tr>
        <?php endforeach; ?>
        <?php if (!$vehicules): ?><tr><td colspan="7" class="vide">Aucun véhicule trouvé.</td></tr><?php endif; ?>
        </tbody>
    </table>
    </div>
</div>
<?php require('pied.php'); ?>
