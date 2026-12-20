<?php
require_once('fonctions.php');
exiger_droit('ordres');

$id = (int)($_GET['id'] ?? 0);
$o = une_ligne($conn, 'SELECT * FROM v_ordre WHERE id_ordre = ?', [$id]);
if (!$o) { flash('erreur', 'Ordre introuvable.'); rediriger('ordres.php'); }

// ---------------------------------------------------------------------
// Actions : chaque écriture est contrôlée par les déclencheurs (R4 à R14)
// ---------------------------------------------------------------------
if (est_post()) {
    $action = $_POST['action'] ?? '';
    switch ($action) {
        case 'prestation':      // UC-03
            if (peut('travaux')) {
                tenter(fn() => requete($conn, 'INSERT INTO realiser (id_ordre, id_prestation, id_employe, heures_passees, prix_applique) VALUES (?, ?, ?, ?, ?)',
                    [$id, entier('id_prestation'), entier('id_employe'), decimal('heures_passees'), decimal('prix_applique') ?? 0.0]), 'Prestation ajoutée.');
            }
            break;
        case 'suppr_prestation':
            if (peut('travaux')) {
                tenter(fn() => requete($conn, 'DELETE FROM realiser WHERE id_ordre = ? AND id_prestation = ? AND id_employe = ?',
                    [$id, entier('id_prestation'), entier('id_employe')]), 'Prestation retirée.');
            }
            break;
        case 'piece':           // UC-04 : la sortie de stock est faite par déclencheur
            if (peut('pieces_ordre')) {
                $existe = une_valeur($conn, 'SELECT quantite FROM utiliser WHERE id_ordre = ? AND id_piece = ?', [$id, entier('id_piece')]);
                if ($existe) {
                    tenter(fn() => requete($conn, 'UPDATE utiliser SET quantite = quantite + ? WHERE id_ordre = ? AND id_piece = ?',
                        [entier('quantite'), $id, entier('id_piece')]), 'Quantité mise à jour.');
                } else {
                    tenter(fn() => requete($conn, 'INSERT INTO utiliser (id_ordre, id_piece, quantite, prix_unitaire) VALUES (?, ?, ?, 0)',
                        [$id, entier('id_piece'), entier('quantite')]), 'Pièce ajoutée, stock mis à jour.');
                }
            }
            break;
        case 'suppr_piece':
            if (peut('pieces_ordre')) {
                tenter(fn() => requete($conn, 'DELETE FROM utiliser WHERE id_ordre = ? AND id_piece = ?', [$id, entier('id_piece')]), 'Pièce retirée, remise en stock.');
            }
            break;
        case 'terminer':        // R11
            if (peut('travaux')) {
                tenter(fn() => requete($conn, "UPDATE ordre_reparation SET statut_ordre = 'termine', date_cloture = CURRENT_DATE WHERE id_ordre = ?", [$id]), 'Ordre terminé : le véhicule est prêt.');
            }
            break;
        case 'rouvrir':
            if (peut('travaux')) {
                tenter(fn() => requete($conn, "UPDATE ordre_reparation SET statut_ordre = 'en_cours', date_cloture = NULL WHERE id_ordre = ?", [$id]), 'Ordre rouvert.');
            }
            break;
        case 'annuler':
            if (peut('clients')) {
                tenter(fn() => requete($conn, "UPDATE ordre_reparation SET statut_ordre = 'annule', date_cloture = CURRENT_DATE WHERE id_ordre = ?", [$id]), 'Ordre annulé.');
            }
            break;
        case 'facturer':        // UC-07, R12 : montant calculé et figé par déclencheur
            if (peut('facturation')) {
                tenter(fn() => requete($conn, 'INSERT INTO facture (numero_facture, date_emission, taux_tva, id_ordre) VALUES (NULL, CURRENT_DATE, ?, ?)',
                    [decimal('taux_tva') ?? 18.0, $id]), 'Facture émise.');
            }
            break;
        case 'paiement':        // UC-08, R13, R14
            if (peut('facturation')) {
                tenter(fn() => requete($conn, 'INSERT INTO paiement (date_paiement, montant, nature, mode_paiement, reference_transaction, id_ordre) VALUES (?, ?, ?, ?, ?, ?)',
                    [champ('date_paiement') ?? date('Y-m-d'), decimal('montant'), champ('nature'), champ('mode_paiement'), champ('reference_transaction'), $id]), 'Paiement enregistré.');
            }
            break;
    }
    rediriger('ordre.php?id=' . $id);
}

// ---------------------------------------------------------------------
// Lecture
// ---------------------------------------------------------------------
$travaux = toutes_lignes($conn, 'SELECT r.*, p.libelle_prestation, p.tarif_horaire, e.prenom, e.nom, e.fonction
        FROM realiser r JOIN prestation p ON p.id_prestation = r.id_prestation JOIN employe e ON e.id_employe = r.id_employe
        WHERE r.id_ordre = ? ORDER BY p.libelle_prestation', [$id]);
$pieces = toutes_lignes($conn, 'SELECT u.*, p.reference, p.designation FROM utiliser u JOIN piece p ON p.id_piece = u.id_piece WHERE u.id_ordre = ? ORDER BY p.designation', [$id]);
$facture = une_ligne($conn, 'SELECT * FROM v_situation_facture WHERE id_ordre = ?', [$id]);
$paiements = toutes_lignes($conn, 'SELECT * FROM paiement WHERE id_ordre = ? ORDER BY date_paiement, id_paiement', [$id]);

$mo = array_sum(array_map(fn($t) => $t['prix_applique'], $travaux));
$total_pieces = array_sum(array_map(fn($p) => $p['quantite'] * $p['prix_unitaire'], $pieces));
$ht = $facture ? $facture['montant_ht'] : $mo + $total_pieces;
$tva = $facture ? $facture['taux_tva'] : 18;
$ttc = $facture ? $facture['montant_ttc'] : round($ht * (1 + $tva / 100));
$paye = array_sum(array_map(fn($p) => $p['montant'], $paiements));

$modifiable = in_array($o['statut_ordre'], ['ouvert', 'en_cours'], true);

$prestations = [];
foreach (toutes_lignes($conn, 'SELECT p.*, c.libelle_categorie FROM prestation p JOIN cat_prestation c ON c.id_cat_prestation = p.id_cat_prestation ORDER BY c.libelle_categorie, p.libelle_prestation') as $p) {
    $prestations[$p['id_prestation']] = $p['libelle_categorie'] . ' · ' . $p['libelle_prestation'] . ' (' . fcfa($p['tarif_horaire']) . '/h)';
}
$intervenants = [];
foreach (toutes_lignes($conn, "SELECT * FROM employe WHERE actif = 1 AND fonction IN ('mecanicien','apprenti') ORDER BY fonction DESC, prenom") as $e) {
    $intervenants[$e['id_employe']] = $e['prenom'] . ' ' . $e['nom'] . ' (' . libelle($e['fonction']) . ')';
}
$stock = [];
foreach (toutes_lignes($conn, 'SELECT * FROM piece WHERE quantite_stock > 0 ORDER BY designation') as $p) {
    $stock[$p['id_piece']] = $p['designation'] . ' · ' . $p['reference'] . ' · stock ' . $p['quantite_stock'] . ' · ' . fcfa($p['prix_vente']);
}

$titre = 'Ordre ' . num_ordre($id);
$page_active = 'ordres';
$sur_titre = '<a href="ordres.php">Ordres de réparation</a> · ' . statut($o['statut_ordre']);
$actions = '';
if ($facture) $actions .= '<a class="btn sec" href="facture.php?id=' . $facture['id_facture'] . '">Voir la facture</a>';
if ($modifiable && peut('clients')) $actions .= '<form method="post" data-confirm="Annuler cet ordre ? Les pièces seront remises en stock."><input type="hidden" name="action" value="annuler"><button class="btn danger">Annuler l\'ordre</button></form>';
if ($o['statut_ordre'] === 'termine' && peut('travaux')) $actions .= '<form method="post"><input type="hidden" name="action" value="rouvrir"><button class="btn sec">Rouvrir</button></form>';
if ($modifiable && peut('travaux')) $actions .= '<form method="post"><input type="hidden" name="action" value="terminer"><button class="btn">Terminer les travaux</button></form>';
require('entete.php');
?>
<section class="grille">
    <div>
        <!-- Prestations réalisées (REALISER) -->
        <div class="carte">
            <div class="c-tete"><h2>Prestations réalisées</h2><span class="muted mono"><?= fcfa($mo) ?></span></div>
            <div class="table-wrap">
            <table>
                <thead><tr><th>Prestation</th><th>Intervenant</th><th class="droite">Heures</th><th class="montant">Prix appliqué</th><?php if ($modifiable && peut('travaux')): ?><th></th><?php endif; ?></tr></thead>
                <tbody>
                <?php foreach ($travaux as $t): ?>
                    <tr>
                        <td><?= h($t['libelle_prestation']) ?></td>
                        <td><?= h($t['prenom'] . ' ' . $t['nom']) ?><span class="sous"><?= h(libelle($t['fonction'])) ?></span></td>
                        <td class="montant"><?= rtrim(rtrim(number_format($t['heures_passees'], 2, ',', ''), '0'), ',') ?> h</td>
                        <td class="montant"><?= fcfa($t['prix_applique'], false) ?></td>
                        <?php if ($modifiable && peut('travaux')): ?>
                        <td class="droite"><form method="post" data-confirm="Retirer cette prestation ?"><input type="hidden" name="action" value="suppr_prestation"><input type="hidden" name="id_prestation" value="<?= $t['id_prestation'] ?>"><input type="hidden" name="id_employe" value="<?= $t['id_employe'] ?>"><button class="lien-btn">Retirer</button></form></td>
                        <?php endif; ?>
                    </tr>
                <?php endforeach; ?>
                <?php if (!$travaux): ?><tr><td colspan="5" class="vide">Aucune prestation déclarée.</td></tr><?php endif; ?>
                </tbody>
            </table>
            </div>
            <?php if ($modifiable && peut('travaux')): ?>
            <form method="post" class="form-ligne" style="margin-top:14px">
                <input type="hidden" name="action" value="prestation">
                <div class="champ" style="flex:3 1 260px"><label>Prestation</label><select name="id_prestation" required><?= options($prestations, null, 'Choisir') ?></select></div>
                <div class="champ" style="flex:2 1 180px"><label>Intervenant</label><select name="id_employe" required><?= options($intervenants, null, 'Choisir') ?></select></div>
                <div class="champ" style="flex:0 1 90px"><label>Heures</label><input name="heures_passees" type="number" step="0.25" min="0.25" required class="mono" data-positif data-nom="Heures"></div>
                <div class="champ" style="flex:1 1 120px"><label>Prix (facultatif)</label><input name="prix_applique" type="number" min="0" class="mono" placeholder="heures × tarif"></div>
                <button class="btn" type="submit">Ajouter</button>
            </form>
            <?php endif; ?>
        </div>

        <!-- Pièces utilisées (UTILISER) -->
        <div class="carte">
            <div class="c-tete"><h2>Pièces utilisées</h2><span class="muted mono"><?= fcfa($total_pieces) ?></span></div>
            <div class="table-wrap">
            <table>
                <thead><tr><th>Pièce</th><th class="droite">Qté</th><th class="montant">Prix unitaire</th><th class="montant">Total</th><?php if ($modifiable && peut('pieces_ordre')): ?><th></th><?php endif; ?></tr></thead>
                <tbody>
                <?php foreach ($pieces as $p): ?>
                    <tr>
                        <td><?= h($p['designation']) ?><span class="sous mono"><?= h($p['reference']) ?></span></td>
                        <td class="montant"><?= $p['quantite'] ?></td>
                        <td class="montant"><?= fcfa($p['prix_unitaire'], false) ?></td>
                        <td class="montant"><?= fcfa($p['quantite'] * $p['prix_unitaire'], false) ?></td>
                        <?php if ($modifiable && peut('pieces_ordre')): ?>
                        <td class="droite"><form method="post" data-confirm="Retirer cette pièce ? Elle sera remise en stock."><input type="hidden" name="action" value="suppr_piece"><input type="hidden" name="id_piece" value="<?= $p['id_piece'] ?>"><button class="lien-btn">Retirer</button></form></td>
                        <?php endif; ?>
                    </tr>
                <?php endforeach; ?>
                <?php if (!$pieces): ?><tr><td colspan="5" class="vide">Aucune pièce utilisée.</td></tr><?php endif; ?>
                </tbody>
            </table>
            </div>
            <?php if ($modifiable && peut('pieces_ordre')): ?>
            <form method="post" class="form-ligne" style="margin-top:14px">
                <input type="hidden" name="action" value="piece">
                <div class="champ" style="flex:4 1 300px"><label>Pièce en stock</label><select name="id_piece" required><?= options($stock, null, 'Choisir') ?></select></div>
                <div class="champ" style="flex:0 1 90px"><label>Quantité</label><input name="quantite" type="number" min="1" value="1" required class="mono" data-positif data-nom="Quantité"></div>
                <button class="btn" type="submit">Ajouter</button>
            </form>
            <?php endif; ?>
        </div>

        <!-- Paiements (PAIEMENT) -->
        <?php if (peut('facturation')): ?>
        <div class="carte">
            <div class="c-tete"><h2>Paiements</h2><span class="muted mono"><?= fcfa($paye) ?></span></div>
            <table>
                <thead><tr><th>Date</th><th>Nature</th><th>Mode</th><th>Référence</th><th class="montant">Montant</th></tr></thead>
                <tbody>
                <?php foreach ($paiements as $p): ?>
                    <tr>
                        <td class="mono"><?= date_fr($p['date_paiement']) ?></td>
                        <td><?= h(libelle($p['nature'])) ?></td>
                        <td><?= h(libelle($p['mode_paiement'])) ?></td>
                        <td class="mono"><?= h($p['reference_transaction']) ?></td>
                        <td class="montant"><?= fcfa($p['montant'], false) ?></td>
                    </tr>
                <?php endforeach; ?>
                <?php if (!$paiements): ?><tr><td colspan="5" class="vide">Aucun paiement.</td></tr><?php endif; ?>
                </tbody>
            </table>
            <?php if ($o['statut_ordre'] !== 'annule' && (!$facture || $facture['reste_a_payer'] > 0)): ?>
            <form method="post" class="form-ligne" style="margin-top:14px">
                <input type="hidden" name="action" value="paiement">
                <div class="champ" style="flex:0 1 150px"><label>Date</label><input type="date" name="date_paiement" value="<?= date('Y-m-d') ?>" required></div>
                <div class="champ" style="flex:1 1 130px"><label>Montant</label><input name="montant" type="number" min="1" required class="mono" data-positif data-nom="Montant" value="<?= $facture ? (int)$facture['reste_a_payer'] : '' ?>"></div>
                <div class="champ" style="flex:1 1 120px"><label>Nature</label><select name="nature"><?= options($facture ? ['solde' => 'Solde', 'partiel' => 'Partiel'] : ['acompte' => 'Acompte']) ?></select></div>
                <div class="champ" style="flex:1 1 140px"><label>Mode</label><select name="mode_paiement" id="mode_paiement"><?= options(choix(MODES_PAIEMENT)) ?></select></div>
                <div class="champ" style="flex:1 1 140px"><label>Référence</label><input name="reference_transaction" id="reference_transaction" maxlength="50" class="mono"></div>
                <button class="btn" type="submit">Encaisser</button>
            </form>
            <?php if (!$facture): ?><p class="muted" style="font-size:12px;margin-top:8px">Avant la facture, seul un acompte peut être encaissé.</p><?php endif; ?>
            <?php endif; ?>
        </div>
        <?php endif; ?>
    </div>

    <div>
        <div class="carte">
            <div class="c-tete"><h2>Véhicule et client</h2></div>
            <dl class="fiche">
                <dt>Véhicule</dt><dd><?= plaque($o['immatriculation'], peut('clients') ? $o['id_vehicule'] : null) ?><span class="sous"><?= h($o['marque'] . ' ' . $o['nom_modele']) ?></span></dd>
                <dt>Client</dt><dd><?= peut('clients') ? '<a href="client.php?id=' . $o['id_client'] . '">' . h(nom_client($o, 'client_')) . '</a>' : h(nom_client($o, 'client_')) ?><span class="sous mono"><?= h($o['client_telephone']) ?></span></dd>
                <dt>Kilométrage</dt><dd class="mono"><?= fcfa($o['km_entree'], false) ?> km</dd>
                <dt>Motif</dt><dd><?= h($o['motif']) ?></dd>
                <dt>Ouvert le</dt><dd class="mono"><?= date_fr($o['date_ouverture']) ?></dd>
                <dt>Ouvert par</dt><dd><?= h($o['ouvert_par']) ?></dd>
                <?php if ($o['date_cloture']): ?><dt>Clôturé le</dt><dd class="mono"><?= date_fr($o['date_cloture']) ?></dd><?php endif; ?>
            </dl>
        </div>

        <div class="carte">
            <div class="c-tete"><h2><?= $facture ? 'Facture ' . h($facture['numero_facture']) : 'Montant estimé' ?></h2></div>
            <div class="totaux" style="max-width:none">
                <div><span>Main-d'œuvre</span><span><?= fcfa($mo, false) ?></span></div>
                <div><span>Pièces</span><span><?= fcfa($total_pieces, false) ?></span></div>
                <div><span>Total HT</span><span><?= fcfa($ht, false) ?></span></div>
                <div><span>TVA <?= rtrim(rtrim(number_format($tva, 2, ',', ''), '0'), ',') ?> %</span><span><?= fcfa($ttc - $ht, false) ?></span></div>
                <div class="total"><span>Total TTC</span><span><?= fcfa($ttc) ?></span></div>
                <div><span>Déjà payé</span><span><?= fcfa($paye, false) ?></span></div>
                <div class="reste"><span>Reste à payer</span><span><?= fcfa(max(0, $ttc - $paye), false) ?></span></div>
            </div>
            <?php if ($o['statut_ordre'] === 'termine' && peut('facturation')): ?>
            <form method="post" class="form-ligne" style="margin-top:14px" data-confirm="Émettre la facture ? Elle ne pourra plus être modifiée.">
                <input type="hidden" name="action" value="facturer">
                <div class="champ" style="flex:0 1 90px"><label>TVA %</label><input name="taux_tva" type="number" step="0.01" min="0" max="100" value="18" class="mono"></div>
                <button class="btn" type="submit" style="flex:1">Émettre la facture</button>
            </form>
            <?php elseif ($modifiable): ?>
            <p class="muted" style="font-size:12px;margin-top:10px">La facture s'émet une fois les travaux terminés.</p>
            <?php endif; ?>
        </div>
    </div>
</section>
<?php require('pied.php'); ?>
