<?php
require_once('fonctions.php');
exiger_droit('clients');

$id = (int)($_GET['id'] ?? 0);
$client = une_ligne($conn, 'SELECT * FROM client WHERE id_client = ?', [$id]);
if (!$client) { flash('erreur', 'Client introuvable.'); rediriger('clients.php'); }

if (est_post()) {
    $action = $_POST['action'] ?? '';
    if ($action === 'modifier') {
        tenter(fn() => requete($conn, 'UPDATE client SET nom = ?, prenom = ?, telephone = ?, type_client = ?, adresse = ? WHERE id_client = ?',
            [champ('nom'), champ('prenom'), champ('telephone'), champ('type_client'), champ('adresse'), $id]), 'Client modifié.');
    } elseif ($action === 'vehicule') {
        tenter(fn() => requete($conn, 'INSERT INTO vehicule (immatriculation, numero_chassis, couleur, annee_mise_en_circulation, id_modele, id_client) VALUES (?, ?, ?, ?, ?, ?)',
            [strtoupper(champ('immatriculation')), champ('numero_chassis'), champ('couleur'), entier('annee'), entier('id_modele'), $id]), 'Véhicule ajouté.');
    }
    rediriger('client.php?id=' . $id);
}

$vehicules = toutes_lignes($conn, 'SELECT v.*, m.marque, m.nom_modele, m.carburant,
        (SELECT MAX(km_entree) FROM ordre_reparation o WHERE o.id_vehicule = v.id_vehicule) AS dernier_km
        FROM vehicule v JOIN modele m ON m.id_modele = v.id_modele WHERE v.id_client = ? ORDER BY v.immatriculation', [$id]);
$ordres = toutes_lignes($conn, 'SELECT o.*, mo.main_oeuvre + mo.pieces AS montant_ht FROM v_ordre o JOIN v_montant_ordre mo ON mo.id_ordre = o.id_ordre
        WHERE o.id_client = ? ORDER BY o.date_ouverture DESC, o.id_ordre DESC', [$id]);
$du = une_valeur($conn, 'SELECT COALESCE(SUM(s.reste_a_payer),0) FROM v_situation_facture s JOIN v_ordre o ON o.id_ordre = s.id_ordre WHERE o.id_client = ?', [$id]);

$modeles = [];
foreach (toutes_lignes($conn, 'SELECT * FROM modele ORDER BY marque, nom_modele') as $m) {
    $modeles[$m['id_modele']] = $m['marque'] . ' ' . $m['nom_modele'] . ' (' . libelle($m['carburant']) . ')';
}

$titre = nom_client($client);
$page_active = 'clients';
$sur_titre = '<a href="clients.php">Clients</a> · ' . h(libelle($client['type_client'])) . ' depuis le ' . date_fr($client['date_enregistrement']);
$actions = '<a class="btn" href="ordre_ajouter.php?client=' . $id . '">+ Ouvrir un ordre</a>';
require('entete.php');
?>
<section class="kpis">
    <div class="kpi"><span class="k-lib">Véhicules</span><span class="k-val"><?= count($vehicules) ?></span></div>
    <div class="kpi"><span class="k-lib">Passages au garage</span><span class="k-val"><?= count($ordres) ?></span></div>
    <div class="kpi<?= $du > 0 ? ' alerte' : '' ?>"><span class="k-lib">Reste à payer</span><span class="k-val"><?= fcfa($du, false) ?></span><span class="k-sub">FCFA</span></div>
</section>

<section class="grille">
    <div>
        <div class="carte">
            <div class="c-tete"><h2>Véhicules</h2></div>
            <table>
                <thead><tr><th>Immatriculation</th><th>Modèle</th><th>Couleur</th><th>Année</th><th class="droite">Dernier km</th></tr></thead>
                <tbody>
                <?php foreach ($vehicules as $v): ?>
                    <tr>
                        <td><?= plaque($v['immatriculation'], $v['id_vehicule']) ?></td>
                        <td><?= h($v['marque'] . ' ' . $v['nom_modele']) ?><span class="sous"><?= h(libelle($v['carburant'])) ?></span></td>
                        <td><?= h($v['couleur']) ?></td>
                        <td class="mono"><?= h($v['annee_mise_en_circulation']) ?></td>
                        <td class="montant"><?= $v['dernier_km'] !== null ? fcfa($v['dernier_km'], false) : '' ?></td>
                    </tr>
                <?php endforeach; ?>
                <?php if (!$vehicules): ?><tr><td colspan="5" class="vide">Aucun véhicule.</td></tr><?php endif; ?>
                </tbody>
            </table>
            <details class="ajout" style="margin-top:14px">
                <summary class="btn sec petit">+ Ajouter un véhicule</summary>
                <form method="post">
                    <input type="hidden" name="action" value="vehicule">
                    <div class="form-grille">
                        <div class="champ"><label>Immatriculation *</label><input name="immatriculation" required maxlength="20" class="mono"></div>
                        <div class="champ"><label>Modèle *</label><select name="id_modele" required><?= options($modeles, null, 'Choisir') ?></select></div>
                        <div class="champ"><label>N° de châssis</label><input name="numero_chassis" maxlength="30" class="mono"></div>
                        <div class="champ"><label>Couleur</label><input name="couleur" maxlength="30"></div>
                        <div class="champ"><label>Année</label><input name="annee" type="number" min="1950" max="2100"></div>
                    </div>
                    <div class="form-actions"><button class="btn" type="submit">Ajouter</button></div>
                </form>
            </details>
        </div>

        <div class="carte">
            <div class="c-tete"><h2>Ordres de réparation</h2></div>
            <div class="table-wrap">
            <table>
                <thead><tr><th>N°</th><th>Véhicule</th><th>Motif</th><th>Statut</th><th>Ouvert le</th><th class="montant">Montant HT</th></tr></thead>
                <tbody>
                <?php foreach ($ordres as $o): ?>
                    <tr>
                        <td><a class="mono" href="ordre.php?id=<?= $o['id_ordre'] ?>"><?= num_ordre($o['id_ordre']) ?></a></td>
                        <td><?= plaque($o['immatriculation']) ?></td>
                        <td><?= h($o['motif']) ?></td>
                        <td><?= statut($o['statut_ordre']) ?></td>
                        <td class="mono"><?= date_fr($o['date_ouverture']) ?></td>
                        <td class="montant"><?= fcfa($o['montant_ht'], false) ?></td>
                    </tr>
                <?php endforeach; ?>
                <?php if (!$ordres): ?><tr><td colspan="6" class="vide">Aucun ordre pour ce client.</td></tr><?php endif; ?>
                </tbody>
            </table>
            </div>
        </div>
    </div>

    <div class="carte">
        <div class="c-tete"><h2>Coordonnées</h2></div>
        <form method="post">
            <input type="hidden" name="action" value="modifier">
            <div class="champ" style="margin-bottom:10px"><label>Nom ou raison sociale *</label><input name="nom" required value="<?= h($client['nom']) ?>"></div>
            <div class="champ" style="margin-bottom:10px"><label>Prénom</label><input name="prenom" value="<?= h($client['prenom']) ?>"></div>
            <div class="champ" style="margin-bottom:10px"><label>Téléphone *</label><input name="telephone" required class="mono" value="<?= h($client['telephone']) ?>"></div>
            <div class="champ" style="margin-bottom:10px"><label>Type</label><select name="type_client"><?= options(choix(TYPES_CLIENT), $client['type_client']) ?></select></div>
            <div class="champ"><label>Adresse</label><input name="adresse" value="<?= h($client['adresse']) ?>"></div>
            <div class="form-actions"><button class="btn sec" type="submit">Enregistrer les modifications</button></div>
        </form>
    </div>
</section>
<?php require('pied.php'); ?>
