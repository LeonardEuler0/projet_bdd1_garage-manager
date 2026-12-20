<?php
require_once('fonctions.php');
exiger_droit('clients');

// UC-01 : enregistrer un client (et, si renseigné, son premier véhicule)
if (est_post()) {
    $id = null;
    $ok = tenter(function () use ($conn, &$id) {
        mysqli_begin_transaction($conn);
        requete($conn, 'INSERT INTO client (nom, prenom, telephone, type_client, adresse, date_enregistrement) VALUES (?, ?, ?, ?, ?, CURRENT_DATE)',
            [champ('nom'), champ('prenom'), champ('telephone'), champ('type_client'), champ('adresse')]);
        $id = mysqli_insert_id($conn);
        if (champ('immatriculation')) {
            requete($conn, 'INSERT INTO vehicule (immatriculation, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES (?, ?, ?, ?, ?)',
                [strtoupper(champ('immatriculation')), champ('couleur'), entier('annee'), entier('id_modele'), $id]);
        }
        mysqli_commit($conn);
    }, 'Client enregistré.');
    if (!$ok) mysqli_rollback($conn);
    rediriger($ok ? 'client.php?id=' . $id : 'clients.php#ajout');
}

$q = trim($_GET['q'] ?? '');
$sql = "SELECT c.*, COUNT(DISTINCT v.id_vehicule) AS nb_vehicules, COUNT(o.id_ordre) AS nb_ordres, MAX(o.date_ouverture) AS derniere_visite
        FROM client c
        LEFT JOIN vehicule v ON v.id_client = c.id_client
        LEFT JOIN ordre_reparation o ON o.id_vehicule = v.id_vehicule";
$params = [];
if ($q !== '') {
    $sql .= " WHERE c.nom LIKE ? OR c.prenom LIKE ? OR c.telephone LIKE ? OR v.immatriculation LIKE ?";
    $params = array_fill(0, 4, '%' . $q . '%');
}
$sql .= " GROUP BY c.id_client ORDER BY c.nom, c.prenom";
$clients = toutes_lignes($conn, $sql, $params);

$modeles = [];
foreach (toutes_lignes($conn, 'SELECT * FROM modele ORDER BY marque, nom_modele') as $m) {
    $modeles[$m['id_modele']] = $m['marque'] . ' ' . $m['nom_modele'] . ' (' . libelle($m['carburant']) . ')';
}

$titre = 'Clients';
$page_active = 'clients';
$sur_titre = count($clients) . ' client' . (count($clients) > 1 ? 's' : '');
require('entete.php');
?>
<div class="carte" id="ajout">
    <details class="ajout" <?= isset($_GET['ajout']) ? 'open' : '' ?>>
        <summary class="btn">+ Nouveau client</summary>
        <form method="post">
            <div class="form-grille">
                <div class="champ"><label>Nom ou raison sociale *</label><input name="nom" required maxlength="100"></div>
                <div class="champ"><label>Prénom</label><input name="prenom" maxlength="100" placeholder="Vide pour une entreprise"></div>
                <div class="champ"><label>Téléphone *</label><input name="telephone" required maxlength="20" class="mono"></div>
                <div class="champ"><label>Type</label><select name="type_client"><?= options(choix(TYPES_CLIENT)) ?></select></div>
                <div class="champ large"><label>Adresse</label><input name="adresse" maxlength="200"></div>
            </div>
            <h3 style="margin-top:18px">Premier véhicule (facultatif)</h3>
            <div class="form-grille">
                <div class="champ"><label>Immatriculation</label><input name="immatriculation" maxlength="20" class="mono" placeholder="DK-0000-AA"></div>
                <div class="champ"><label>Modèle</label><select name="id_modele"><?= options($modeles, null, '—') ?></select></div>
                <div class="champ"><label>Couleur</label><input name="couleur" maxlength="30"></div>
                <div class="champ"><label>Année</label><input name="annee" type="number" min="1950" max="2100"></div>
            </div>
            <div class="form-actions"><button class="btn" type="submit">Enregistrer</button></div>
        </form>
    </details>
</div>

<div class="carte">
    <div class="c-tete">
        <form method="get" class="form-ligne recherche" style="flex:1">
            <div class="champ"><input name="q" value="<?= h($q) ?>" placeholder="Nom, téléphone ou immatriculation"></div>
            <button class="btn sec" type="submit">Rechercher</button>
        </form>
    </div>
    <div class="table-wrap">
    <table>
        <thead><tr><th>Client</th><th>Type</th><th>Téléphone</th><th class="droite">Véhicules</th><th class="droite">Ordres</th><th>Dernière visite</th></tr></thead>
        <tbody>
        <?php foreach ($clients as $c): ?>
            <tr>
                <td><a href="client.php?id=<?= $c['id_client'] ?>"><b><?= h(nom_client($c)) ?></b></a><?php if ($c['adresse']): ?><span class="sous"><?= h($c['adresse']) ?></span><?php endif; ?></td>
                <td><?= h(libelle($c['type_client'])) ?></td>
                <td class="mono"><?= h($c['telephone']) ?></td>
                <td class="montant"><?= $c['nb_vehicules'] ?></td>
                <td class="montant"><?= $c['nb_ordres'] ?></td>
                <td class="mono"><?= date_fr($c['derniere_visite']) ?></td>
            </tr>
        <?php endforeach; ?>
        <?php if (!$clients): ?><tr><td colspan="6" class="vide">Aucun client trouvé.</td></tr><?php endif; ?>
        </tbody>
    </table>
    </div>
</div>
<?php require('pied.php'); ?>
