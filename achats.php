<?php
require_once('fonctions.php');
exiger_droit('achats');

// UC-06 : une commande est créée avec sa première ligne (R10 : au moins une pièce)
if (est_post()) {
    $id = null;
    $ok = tenter(function () use ($conn, &$id) {
        mysqli_begin_transaction($conn);
        requete($conn, 'INSERT INTO achat (date_commande, id_fournisseur) VALUES (?, ?)', [champ('date_commande') ?? date('Y-m-d'), entier('id_fournisseur')]);
        $id = mysqli_insert_id($conn);
        requete($conn, 'INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (?, ?, ?, ?)',
            [$id, entier('id_piece'), entier('quantite_commandee'), decimal('prix_achat_unitaire')]);
        mysqli_commit($conn);
    }, 'Commande créée. Ajoutez d\'autres pièces si besoin.');
    if (!$ok) mysqli_rollback($conn);
    rediriger($ok ? 'achat.php?id=' . $id : 'achats.php');
}

$achats = toutes_lignes($conn, 'SELECT a.*, f.nom AS fournisseur, COUNT(c.id_piece) AS nb_lignes,
        COALESCE(SUM(c.quantite_commandee * c.prix_achat_unitaire), 0) AS montant,
        COALESCE(SUM(c.quantite_recue), 0) AS recu, COALESCE(SUM(c.quantite_commandee), 0) AS commande
        FROM achat a JOIN fournisseur f ON f.id_fournisseur = a.id_fournisseur LEFT JOIN contenir c ON c.id_achat = a.id_achat
        GROUP BY a.id_achat ORDER BY a.date_commande DESC, a.id_achat DESC');

$fournisseurs = [];
foreach (toutes_lignes($conn, 'SELECT id_fournisseur, nom FROM fournisseur ORDER BY nom') as $f) $fournisseurs[$f['id_fournisseur']] = $f['nom'];
$pieces = [];
$preselection = (int)($_GET['piece'] ?? 0);
foreach (toutes_lignes($conn, 'SELECT * FROM piece ORDER BY quantite_stock <= seuil_alerte DESC, designation') as $p) {
    $pieces[$p['id_piece']] = ($p['quantite_stock'] <= $p['seuil_alerte'] ? '⚠ ' : '') . $p['designation'] . ' · ' . $p['reference'] . ' · stock ' . $p['quantite_stock'] . '/' . $p['seuil_alerte'];
}

$titre = 'Achats';
$page_active = 'achats';
$sur_titre = 'Commandes aux fournisseurs et réceptions';
require('entete.php');
?>
<div class="carte">
    <details class="ajout" <?= $preselection ? 'open' : '' ?>>
        <summary class="btn">+ Nouvelle commande</summary>
        <form method="post">
            <div class="form-grille">
                <div class="champ"><label>Fournisseur *</label><select name="id_fournisseur" required><?= options($fournisseurs, null, 'Choisir') ?></select></div>
                <div class="champ"><label>Date de commande *</label><input type="date" name="date_commande" value="<?= date('Y-m-d') ?>" required></div>
                <div class="champ large"><label>Première pièce *</label><select name="id_piece" required><?= options($pieces, $preselection ?: null, 'Choisir (les pièces sous le seuil sont en tête)') ?></select></div>
                <div class="champ"><label>Quantité *</label><input name="quantite_commandee" type="number" min="1" required class="mono" data-positif data-nom="Quantité"></div>
                <div class="champ"><label>Prix d'achat unitaire (FCFA) *</label><input name="prix_achat_unitaire" type="number" min="1" required class="mono" data-positif data-nom="Prix d'achat"></div>
            </div>
            <div class="form-actions"><button class="btn" type="submit">Créer la commande</button></div>
        </form>
    </details>
</div>

<div class="carte">
    <div class="table-wrap">
    <table>
        <thead><tr><th>N°</th><th>Fournisseur</th><th>Commandé le</th><th>Reçu le</th><th class="droite">Lignes</th><th class="droite">Reçu</th><th class="montant">Montant</th><th>Statut</th></tr></thead>
        <tbody>
        <?php foreach ($achats as $a): ?>
            <tr>
                <td><a class="mono" href="achat.php?id=<?= $a['id_achat'] ?>">AC-<?= str_pad($a['id_achat'], 4, '0', STR_PAD_LEFT) ?></a></td>
                <td><?= h($a['fournisseur']) ?></td>
                <td class="mono"><?= date_fr($a['date_commande']) ?></td>
                <td class="mono"><?= date_fr($a['date_reception']) ?></td>
                <td class="montant"><?= $a['nb_lignes'] ?></td>
                <td class="montant"><?= $a['recu'] ?> / <?= $a['commande'] ?></td>
                <td class="montant"><?= fcfa($a['montant'], false) ?></td>
                <td><?= statut($a['statut_achat']) ?></td>
            </tr>
        <?php endforeach; ?>
        <?php if (!$achats): ?><tr><td colspan="8" class="vide">Aucun achat.</td></tr><?php endif; ?>
        </tbody>
    </table>
    </div>
</div>
<?php require('pied.php'); ?>
