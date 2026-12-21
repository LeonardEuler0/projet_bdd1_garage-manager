<?php
require_once('fonctions.php');
exiger_droit('catalogue');

if (est_post()) {
    switch ($_POST['action'] ?? '') {
        case 'prestation':
            $id = entier('id_prestation');
            $v = [champ('libelle_prestation'), decimal('duree_standard'), decimal('tarif_horaire'), entier('id_cat_prestation')];
            if ($id) tenter(fn() => requete($conn, 'UPDATE prestation SET libelle_prestation = ?, duree_standard = ?, tarif_horaire = ?, id_cat_prestation = ? WHERE id_prestation = ?', array_merge($v, [$id])), 'Prestation modifiée.');
            else tenter(fn() => requete($conn, 'INSERT INTO prestation (libelle_prestation, duree_standard, tarif_horaire, id_cat_prestation) VALUES (?, ?, ?, ?)', $v), 'Prestation ajoutée.');
            break;
        case 'categorie':
            tenter(fn() => requete($conn, 'INSERT INTO cat_prestation (libelle_categorie) VALUES (?)', [champ('libelle_categorie')]), 'Catégorie ajoutée.');
            break;
        case 'modele':
            tenter(fn() => requete($conn, 'INSERT INTO modele (marque, nom_modele, carburant) VALUES (?, ?, ?)', [champ('marque'), champ('nom_modele'), champ('carburant')]), 'Modèle ajouté.');
            break;
    }
    rediriger('catalogue');
}

$prestations = toutes_lignes($conn, 'SELECT p.*, c.libelle_categorie, (SELECT COUNT(*) FROM realiser r WHERE r.id_prestation = p.id_prestation) AS nb
        FROM prestation p JOIN cat_prestation c ON c.id_cat_prestation = p.id_cat_prestation ORDER BY c.libelle_categorie, p.libelle_prestation');
$categories = [];
foreach (toutes_lignes($conn, 'SELECT * FROM cat_prestation ORDER BY libelle_categorie') as $c) $categories[$c['id_cat_prestation']] = $c['libelle_categorie'];
$modeles = toutes_lignes($conn, 'SELECT m.*, COUNT(v.id_vehicule) AS nb FROM modele m LEFT JOIN vehicule v ON v.id_modele = m.id_modele GROUP BY m.id_modele ORDER BY m.marque, m.nom_modele');
$edit = isset($_GET['edit']) ? une_ligne($conn, 'SELECT * FROM prestation WHERE id_prestation = ?', [(int)$_GET['edit']]) : null;

$titre = 'Prestations & modèles';
$page_active = 'catalogue';
$sur_titre = 'Catalogue des services et des modèles de véhicules';
require('entete.php');
?>
<section class="grille">
    <div class="carte">
        <div class="c-tete"><h2>Prestations</h2></div>
        <div class="table-wrap">
        <table>
            <thead><tr><th>Catégorie</th><th>Prestation</th><th class="droite">Durée standard</th><th class="montant">Tarif horaire</th><th class="montant">Prix indicatif</th><th class="droite">Réalisée</th><th></th></tr></thead>
            <tbody>
            <?php foreach ($prestations as $p): ?>
                <tr>
                    <td class="muted"><?= h($p['libelle_categorie']) ?></td>
                    <td><?= h($p['libelle_prestation']) ?></td>
                    <td class="montant"><?= rtrim(rtrim(number_format($p['duree_standard'], 2, ',', ''), '0'), ',') ?> h</td>
                    <td class="montant"><?= fcfa($p['tarif_horaire'], false) ?></td>
                    <td class="montant"><?= fcfa($p['duree_standard'] * $p['tarif_horaire'], false) ?></td>
                    <td class="montant"><?= $p['nb'] ?></td>
                    <td class="droite"><a href="<?= page_courante() ?>?edit=<?= $p['id_prestation'] ?>">Modifier</a></td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
        </div>
    </div>
    <div>
        <div class="carte">
            <div class="c-tete"><h2><?= $edit ? 'Modifier la prestation' : 'Nouvelle prestation' ?></h2></div>
            <form method="post">
                <input type="hidden" name="action" value="prestation">
                <input type="hidden" name="id_prestation" value="<?= $edit['id_prestation'] ?? '' ?>">
                <div class="champ" style="margin-bottom:10px"><label>Libellé *</label><input name="libelle_prestation" required maxlength="100" value="<?= h($edit['libelle_prestation'] ?? '') ?>"></div>
                <div class="champ" style="margin-bottom:10px"><label>Catégorie *</label><select name="id_cat_prestation" required><?= options($categories, $edit['id_cat_prestation'] ?? null, 'Choisir') ?></select></div>
                <div class="form-grille">
                    <div class="champ"><label>Durée (h) *</label><input name="duree_standard" type="number" step="0.25" min="0.25" required class="mono" value="<?= h($edit['duree_standard'] ?? '') ?>"></div>
                    <div class="champ"><label>Tarif horaire *</label><input name="tarif_horaire" type="number" min="1" required class="mono" value="<?= h(isset($edit) ? (int)$edit['tarif_horaire'] : '') ?>"></div>
                </div>
                <div class="form-actions"><button class="btn" type="submit">Enregistrer</button><?php if ($edit): ?><a class="btn sec" href="catalogue">Annuler</a><?php endif; ?></div>
            </form>
        </div>
        <div class="carte">
            <div class="c-tete"><h2>Nouvelle catégorie</h2></div>
            <form method="post" class="form-ligne">
                <input type="hidden" name="action" value="categorie">
                <div class="champ"><input name="libelle_categorie" required maxlength="50" placeholder="Ex. Carrosserie"></div>
                <button class="btn sec" type="submit">Ajouter</button>
            </form>
        </div>
    </div>
</section>

<section class="grille" style="margin-top:18px">
    <div class="carte">
        <div class="c-tete"><h2>Modèles de véhicules</h2></div>
        <table>
            <thead><tr><th>Marque</th><th>Modèle</th><th>Carburant</th><th class="droite">Véhicules suivis</th></tr></thead>
            <tbody>
            <?php foreach ($modeles as $m): ?>
                <tr><td><?= h($m['marque']) ?></td><td><?= h($m['nom_modele']) ?></td><td><?= h(libelle($m['carburant'])) ?></td><td class="montant"><?= $m['nb'] ?></td></tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
    <div class="carte">
        <div class="c-tete"><h2>Nouveau modèle</h2></div>
        <form method="post">
            <input type="hidden" name="action" value="modele">
            <div class="champ" style="margin-bottom:10px"><label>Marque *</label><input name="marque" required maxlength="50"></div>
            <div class="champ" style="margin-bottom:10px"><label>Modèle *</label><input name="nom_modele" required maxlength="50"></div>
            <div class="champ"><label>Carburant</label><select name="carburant"><?= options(choix(CARBURANTS)) ?></select></div>
            <div class="form-actions"><button class="btn sec" type="submit">Ajouter</button></div>
        </form>
    </div>
</section>
<?php require('pied.php'); ?>
