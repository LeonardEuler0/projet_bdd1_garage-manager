<?php
require_once('fonctions.php');
exiger_droit('stock');

if (est_post() && peut('stock_modif')) {
    $id = entier('id_piece');
    $valeurs = [champ('reference'), champ('designation'), champ('categorie_piece'), champ('etat'), decimal('prix_vente'), entier('seuil_alerte') ?? 0];
    if ($id) {
        // Le stock ne se modifie pas ici : il bouge par les utilisations et les réceptions (R8)
        tenter(fn() => requete($conn, 'UPDATE piece SET reference = ?, designation = ?, categorie_piece = ?, etat = ?, prix_vente = ?, seuil_alerte = ? WHERE id_piece = ?',
            array_merge($valeurs, [$id])), 'Pièce modifiée.');
    } else {
        tenter(fn() => requete($conn, 'INSERT INTO piece (reference, designation, categorie_piece, etat, prix_vente, seuil_alerte, quantite_stock) VALUES (?, ?, ?, ?, ?, ?, ?)',
            array_merge($valeurs, [entier('quantite_stock') ?? 0])), 'Pièce ajoutée au catalogue.');
    }
    rediriger('stock');
}

$filtre = $_GET['filtre'] ?? 'toutes';
$q = trim($_GET['q'] ?? '');
$where = [];
$params = [];
if ($filtre === 'alertes') $where[] = 'quantite_stock <= seuil_alerte';
elseif (in_array($filtre, CATEGORIES_PIECE, true)) { $where[] = 'categorie_piece = ?'; $params[] = $filtre; }
if ($q !== '') { $where[] = '(reference LIKE ? OR designation LIKE ?)'; array_push($params, "%$q%", "%$q%"); }
$pieces = toutes_lignes($conn, 'SELECT * FROM piece' . ($where ? ' WHERE ' . implode(' AND ', $where) : '') . ' ORDER BY designation', $params);

$valeur_stock = une_valeur($conn, 'SELECT COALESCE(SUM(p.quantite_stock * COALESCE(c.cout_moyen, p.prix_vente)),0) FROM piece p LEFT JOIN v_cout_piece c ON c.id_piece = p.id_piece');
$nb_alertes = une_valeur($conn, 'SELECT COUNT(*) FROM v_alerte_stock');
$nb_ruptures = une_valeur($conn, 'SELECT COUNT(*) FROM piece WHERE quantite_stock = 0');
$edit = isset($_GET['edit']) ? une_ligne($conn, 'SELECT * FROM piece WHERE id_piece = ?', [(int)$_GET['edit']]) : null;

$titre = 'Pièces & stock';
$page_active = 'stock';
$sur_titre = une_valeur($conn, 'SELECT COUNT(*) FROM piece') . ' références';
$actions = peut('achats') ? '<a class="btn sec" href="achats">Commander</a>' : '';
require('entete.php');
?>
<section class="kpis">
    <div class="kpi<?= $nb_alertes ? ' alerte' : '' ?>"><span class="k-lib">Sous le seuil d'alerte</span><span class="k-val"><?= $nb_alertes ?></span><span class="k-sub">dont <?= $nb_ruptures ?> en rupture</span></div>
    <div class="kpi"><span class="k-lib">Valeur du stock</span><span class="k-val"><?= fcfa($valeur_stock, false) ?></span><span class="k-sub">FCFA, au prix d'achat moyen</span></div>
</section>

<?php if (peut('stock_modif')): ?>
<div class="carte" id="form">
    <details class="ajout" <?= $edit ? 'open' : '' ?>>
        <summary class="btn<?= $edit ? ' sec' : '' ?>"><?= $edit ? 'Modifier ' . h($edit['reference']) : '+ Nouvelle pièce' ?></summary>
        <form method="post">
            <input type="hidden" name="id_piece" value="<?= $edit['id_piece'] ?? '' ?>">
            <div class="form-grille">
                <div class="champ"><label>Référence *</label><input name="reference" required maxlength="30" class="mono" value="<?= h($edit['reference'] ?? '') ?>"></div>
                <div class="champ" style="grid-column:span 2"><label>Désignation *</label><input name="designation" required maxlength="150" value="<?= h($edit['designation'] ?? '') ?>"></div>
                <div class="champ"><label>Catégorie</label><select name="categorie_piece"><?= options(choix(CATEGORIES_PIECE), $edit['categorie_piece'] ?? null) ?></select></div>
                <div class="champ"><label>État</label><select name="etat"><?= options(choix(['neuve', 'occasion']), $edit['etat'] ?? null) ?></select></div>
                <div class="champ"><label>Prix de vente (FCFA) *</label><input name="prix_vente" type="number" min="1" required class="mono" value="<?= h(isset($edit) ? (int)$edit['prix_vente'] : '') ?>" data-positif data-nom="Prix de vente"></div>
                <div class="champ"><label>Seuil d'alerte</label><input name="seuil_alerte" type="number" min="0" class="mono" value="<?= h($edit['seuil_alerte'] ?? 0) ?>"></div>
                <?php if (!$edit): ?><div class="champ"><label>Stock initial</label><input name="quantite_stock" type="number" min="0" value="0" class="mono"></div><?php endif; ?>
            </div>
            <div class="form-actions"><button class="btn" type="submit">Enregistrer</button><?php if ($edit): ?><a class="btn sec" href="stock">Annuler</a><?php endif; ?></div>
        </form>
    </details>
</div>
<?php endif; ?>

<div class="filtres">
    <a href="<?= page_courante() ?>?filtre=toutes" class="<?= $filtre === 'toutes' ? 'actif' : '' ?>">Toutes</a>
    <a href="<?= page_courante() ?>?filtre=alertes" class="<?= $filtre === 'alertes' ? 'actif' : '' ?>">Sous le seuil</a>
    <?php foreach (CATEGORIES_PIECE as $c): ?><a href="<?= page_courante() ?>?filtre=<?= $c ?>" class="<?= $filtre === $c ? 'actif' : '' ?>"><?= h(libelle($c)) ?></a><?php endforeach; ?>
</div>
<div class="carte">
    <div class="c-tete">
        <form method="get" class="form-ligne recherche" style="flex:1">
            <input type="hidden" name="filtre" value="<?= h($filtre) ?>">
            <div class="champ"><input name="q" value="<?= h($q) ?>" placeholder="Référence ou désignation"></div>
            <button class="btn sec" type="submit">Rechercher</button>
        </form>
    </div>
    <div class="table-wrap">
    <table>
        <thead><tr><th>Référence</th><th>Désignation</th><th>Catégorie</th><th>État</th><th class="montant">Prix de vente</th><th>Stock</th><th class="droite">Seuil</th><?php if (peut('stock_modif')): ?><th></th><?php endif; ?></tr></thead>
        <tbody>
        <?php foreach ($pieces as $p):
            $bas = $p['quantite_stock'] <= $p['seuil_alerte'];
            $pct = min(100, $p['seuil_alerte'] > 0 ? $p['quantite_stock'] / ($p['seuil_alerte'] * 3) * 100 : 100); ?>
            <tr>
                <td class="mono"><?= h($p['reference']) ?></td>
                <td><?= h($p['designation']) ?></td>
                <td><?= h(libelle($p['categorie_piece'])) ?></td>
                <td><?= h(libelle($p['etat'])) ?></td>
                <td class="montant"><?= fcfa($p['prix_vente'], false) ?></td>
                <td class="nowrap"><span class="niveau<?= $bas ? ' bas' : '' ?>"><i style="width:<?= round($pct) ?>%"></i></span><b class="mono"<?= $bas ? ' style="color:var(--orange-fonce)"' : '' ?>><?= $p['quantite_stock'] ?></b></td>
                <td class="montant"><?= $p['seuil_alerte'] ?></td>
                <?php if (peut('stock_modif')): ?><td class="droite"><a href="<?= page_courante() ?>?edit=<?= $p['id_piece'] ?>#form">Modifier</a></td><?php endif; ?>
            </tr>
        <?php endforeach; ?>
        <?php if (!$pieces): ?><tr><td colspan="8" class="vide">Aucune pièce.</td></tr><?php endif; ?>
        </tbody>
    </table>
    </div>
</div>
<?php require('pied.php'); ?>
