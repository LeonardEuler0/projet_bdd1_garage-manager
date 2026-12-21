<?php
require_once('fonctions.php');
exiger_droit('achats');

if (est_post()) {
    $id = entier('id_fournisseur');
    $valeurs = [champ('nom'), champ('telephone'), champ('adresse'), entier('delai_moyen')];
    if ($id) {
        tenter(fn() => requete($conn, 'UPDATE fournisseur SET nom = ?, telephone = ?, adresse = ?, delai_moyen = ? WHERE id_fournisseur = ?', array_merge($valeurs, [$id])), 'Fournisseur modifié.');
    } else {
        tenter(fn() => requete($conn, 'INSERT INTO fournisseur (nom, telephone, adresse, delai_moyen) VALUES (?, ?, ?, ?)', $valeurs), 'Fournisseur ajouté.');
    }
    rediriger('fournisseurs');
}

$fournisseurs = toutes_lignes($conn, "SELECT f.*, COUNT(DISTINCT a.id_achat) AS nb_achats,
        COALESCE(SUM(c.quantite_commandee * c.prix_achat_unitaire), 0) AS montant, MAX(a.date_commande) AS dernier_achat
        FROM fournisseur f LEFT JOIN achat a ON a.id_fournisseur = f.id_fournisseur AND a.statut_achat <> 'annule'
        LEFT JOIN contenir c ON c.id_achat = a.id_achat
        GROUP BY f.id_fournisseur ORDER BY f.nom");
$edit = isset($_GET['edit']) ? une_ligne($conn, 'SELECT * FROM fournisseur WHERE id_fournisseur = ?', [(int)$_GET['edit']]) : null;

$titre = 'Fournisseurs';
$page_active = 'fournisseurs';
require('entete.php');
?>
<section class="grille">
    <div class="carte">
        <div class="table-wrap">
        <table>
            <thead><tr><th>Fournisseur</th><th>Téléphone</th><th class="droite">Délai moyen</th><th class="droite">Achats</th><th class="montant">Montant commandé</th><th>Dernier achat</th><th></th></tr></thead>
            <tbody>
            <?php foreach ($fournisseurs as $f): ?>
                <tr>
                    <td><b><?= h($f['nom']) ?></b><span class="sous"><?= h($f['adresse']) ?></span></td>
                    <td class="mono"><?= h($f['telephone']) ?></td>
                    <td class="montant"><?= $f['delai_moyen'] !== null ? $f['delai_moyen'] . ' j' : '' ?></td>
                    <td class="montant"><?= $f['nb_achats'] ?></td>
                    <td class="montant"><?= fcfa($f['montant'], false) ?></td>
                    <td class="mono"><?= date_fr($f['dernier_achat']) ?></td>
                    <td class="droite"><a href="<?= page_courante() ?>?edit=<?= $f['id_fournisseur'] ?>">Modifier</a></td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
        </div>
    </div>
    <div class="carte">
        <div class="c-tete"><h2><?= $edit ? 'Modifier le fournisseur' : 'Nouveau fournisseur' ?></h2></div>
        <form method="post">
            <input type="hidden" name="id_fournisseur" value="<?= $edit['id_fournisseur'] ?? '' ?>">
            <div class="champ" style="margin-bottom:10px"><label>Raison sociale *</label><input name="nom" required maxlength="100" value="<?= h($edit['nom'] ?? '') ?>"></div>
            <div class="champ" style="margin-bottom:10px"><label>Téléphone *</label><input name="telephone" required maxlength="20" class="mono" value="<?= h($edit['telephone'] ?? '') ?>"></div>
            <div class="champ" style="margin-bottom:10px"><label>Adresse</label><input name="adresse" maxlength="200" value="<?= h($edit['adresse'] ?? '') ?>"></div>
            <div class="champ"><label>Délai moyen de livraison (jours)</label><input name="delai_moyen" type="number" min="0" class="mono" value="<?= h($edit['delai_moyen'] ?? '') ?>"></div>
            <div class="form-actions"><button class="btn" type="submit">Enregistrer</button><?php if ($edit): ?><a class="btn sec" href="fournisseurs">Annuler</a><?php endif; ?></div>
        </form>
    </div>
</section>
<?php require('pied.php'); ?>
