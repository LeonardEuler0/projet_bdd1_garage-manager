<?php
require_once('fonctions.php');
exiger_droit('achats');

$id = (int)($_GET['id'] ?? 0);
$a = une_ligne($conn, 'SELECT a.*, f.nom AS fournisseur, f.telephone, f.delai_moyen FROM achat a JOIN fournisseur f ON f.id_fournisseur = a.id_fournisseur WHERE a.id_achat = ?', [$id]);
if (!$a) { flash('erreur', 'Achat introuvable.'); rediriger('achats.php'); }

if (est_post()) {
    $action = $_POST['action'] ?? '';
    if ($action === 'ligne') {
        tenter(fn() => requete($conn, 'INSERT INTO contenir (id_achat, id_piece, quantite_commandee, prix_achat_unitaire) VALUES (?, ?, ?, ?)',
            [$id, entier('id_piece'), entier('quantite_commandee'), decimal('prix_achat_unitaire')]), 'Pièce ajoutée à la commande.');
    } elseif ($action === 'suppr_ligne') {
        if (une_valeur($conn, 'SELECT COUNT(*) FROM contenir WHERE id_achat = ?', [$id]) <= 1) {
            flash('erreur', 'R10 : un achat contient au moins une pièce. Annulez plutôt la commande.');
        } else {
            tenter(fn() => requete($conn, 'DELETE FROM contenir WHERE id_achat = ? AND id_piece = ?', [$id, entier('id_piece')]), 'Ligne retirée.');
        }
    } elseif ($action === 'reception') {
        // Quantités reçues ce jour, ligne par ligne ; le stock et le statut sont mis à jour par déclencheur
        $ok = tenter(function () use ($conn, $id) {
            mysqli_begin_transaction($conn);
            foreach ($_POST['recu'] ?? [] as $id_piece => $qte) {
                $qte = (int)$qte;
                if ($qte > 0) {
                    requete($conn, 'UPDATE contenir SET quantite_recue = quantite_recue + ? WHERE id_achat = ? AND id_piece = ?', [$qte, $id, (int)$id_piece]);
                }
            }
            mysqli_commit($conn);
        }, 'Réception enregistrée, stock mis à jour.');
        if (!$ok) mysqli_rollback($conn);
    } elseif ($action === 'annuler') {
        tenter(fn() => requete($conn, "UPDATE achat SET statut_achat = 'annule' WHERE id_achat = ?", [$id]), 'Commande annulée.');
    }
    rediriger('achat.php?id=' . $id);
}

$lignes = toutes_lignes($conn, 'SELECT c.*, p.reference, p.designation, p.quantite_stock FROM contenir c JOIN piece p ON p.id_piece = c.id_piece WHERE c.id_achat = ? ORDER BY p.designation', [$id]);
$total = array_sum(array_map(fn($l) => $l['quantite_commandee'] * $l['prix_achat_unitaire'], $lignes));
$ouvert = in_array($a['statut_achat'], ['commande', 'recu_partiellement'], true);

$pieces = [];
foreach (toutes_lignes($conn, 'SELECT * FROM piece WHERE id_piece NOT IN (SELECT id_piece FROM contenir WHERE id_achat = ?) ORDER BY designation', [$id]) as $p) {
    $pieces[$p['id_piece']] = $p['designation'] . ' · ' . $p['reference'] . ' · stock ' . $p['quantite_stock'];
}

$titre = 'Achat AC-' . str_pad($id, 4, '0', STR_PAD_LEFT);
$page_active = 'achats';
$sur_titre = '<a href="achats.php">Achats</a> · ' . statut($a['statut_achat']);
$actions = '';
if ($a['statut_achat'] === 'commande') $actions = '<form method="post" data-confirm="Annuler cette commande ?"><input type="hidden" name="action" value="annuler"><button class="btn danger">Annuler la commande</button></form>';
require('entete.php');
?>
<section class="grille">
    <div class="carte">
        <div class="c-tete"><h2>Pièces commandées</h2><span class="muted mono"><?= fcfa($total) ?></span></div>
        <form method="post" id="form-reception">
            <input type="hidden" name="action" value="reception">
            <div class="table-wrap">
            <table>
                <thead><tr><th>Pièce</th><th class="droite">Commandé</th><th class="droite">Reçu</th><th class="montant">Prix d'achat</th><th class="montant">Total</th><?php if ($ouvert): ?><th>Reçu ce jour</th><?php endif; ?></tr></thead>
                <tbody>
                <?php foreach ($lignes as $l): $reste = $l['quantite_commandee'] - $l['quantite_recue']; ?>
                    <tr>
                        <td><?= h($l['designation']) ?><span class="sous mono"><?= h($l['reference']) ?> · stock actuel <?= $l['quantite_stock'] ?></span></td>
                        <td class="montant"><?= $l['quantite_commandee'] ?></td>
                        <td class="montant"><?= $l['quantite_recue'] ?></td>
                        <td class="montant"><?= fcfa($l['prix_achat_unitaire'], false) ?></td>
                        <td class="montant"><?= fcfa($l['quantite_commandee'] * $l['prix_achat_unitaire'], false) ?></td>
                        <?php if ($ouvert): ?>
                        <td style="width:110px"><?php if ($reste > 0): ?><input type="number" name="recu[<?= $l['id_piece'] ?>]" min="0" max="<?= $reste ?>" value="<?= $reste ?>" class="mono"><?php else: ?><span class="statut s-ok">Complet</span><?php endif; ?></td>
                        <?php endif; ?>
                    </tr>
                <?php endforeach; ?>
                </tbody>
            </table>
            </div>
        </form>
        <?php if ($ouvert): ?>
        <div class="form-actions"><button class="btn" type="submit" form="form-reception">Enregistrer la réception</button></div>
        <?php endif; ?>

        <?php if ($a['statut_achat'] === 'commande'): ?>
        <h3 style="margin-top:22px">Ajouter une pièce</h3>
        <form method="post" class="form-ligne">
            <input type="hidden" name="action" value="ligne">
            <div class="champ" style="flex:4 1 260px"><label>Pièce</label><select name="id_piece" required><?= options($pieces, null, 'Choisir') ?></select></div>
            <div class="champ" style="flex:0 1 100px"><label>Quantité</label><input name="quantite_commandee" type="number" min="1" required class="mono"></div>
            <div class="champ" style="flex:1 1 130px"><label>Prix d'achat</label><input name="prix_achat_unitaire" type="number" min="1" required class="mono"></div>
            <button class="btn sec" type="submit">Ajouter</button>
        </form>
        <?php endif; ?>
    </div>

    <div class="carte">
        <div class="c-tete"><h2>Commande</h2></div>
        <dl class="fiche">
            <dt>Fournisseur</dt><dd><?= h($a['fournisseur']) ?><span class="sous mono"><?= h($a['telephone']) ?></span></dd>
            <dt>Commandé le</dt><dd class="mono"><?= date_fr($a['date_commande']) ?></dd>
            <?php if ($a['delai_moyen'] !== null && !$a['date_reception']): ?><dt>Livraison prévue</dt><dd class="mono"><?= date_fr(date('Y-m-d', strtotime($a['date_commande'] . ' +' . (int)$a['delai_moyen'] . ' days'))) ?></dd><?php endif; ?>
            <dt>Reçu le</dt><dd class="mono"><?= date_fr($a['date_reception']) ?: '—' ?></dd>
            <dt>Statut</dt><dd><?= statut($a['statut_achat']) ?></dd>
        </dl>
    </div>
</section>
<?php require('pied.php'); ?>
