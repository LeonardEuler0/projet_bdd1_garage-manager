<?php
require_once('fonctions.php');
exiger_droit('statistiques');

// UC-10 : indicateurs du gérant, lus dans les vues
$ca = toutes_lignes($conn, 'SELECT * FROM v_ca_mensuel ORDER BY mois');
$prod = toutes_lignes($conn, 'SELECT * FROM v_productivite ORDER BY heures DESC');
$pannes = toutes_lignes($conn, 'SELECT * FROM v_pannes_frequentes ORDER BY nb_interventions DESC');
$impayes = toutes_lignes($conn, 'SELECT s.*, o.client_nom, o.client_prenom, o.id_client, o.immatriculation, DATEDIFF(CURRENT_DATE, s.date_emission) AS jours
        FROM v_situation_facture s JOIN v_ordre o ON o.id_ordre = s.id_ordre WHERE s.reste_a_payer > 0 ORDER BY s.date_emission');
$modes = toutes_lignes($conn, 'SELECT mode_paiement, SUM(montant) AS total FROM paiement GROUP BY mode_paiement ORDER BY total DESC');
$top_pieces = toutes_lignes($conn, 'SELECT p.designation, SUM(u.quantite) AS qte, SUM(u.quantite * u.prix_unitaire) AS total
        FROM utiliser u JOIN piece p ON p.id_piece = u.id_piece JOIN ordre_reparation o ON o.id_ordre = u.id_ordre
        WHERE o.statut_ordre <> \'annule\' GROUP BY p.id_piece, p.designation ORDER BY qte DESC LIMIT 6');
$duree = une_valeur($conn, "SELECT ROUND(AVG(DATEDIFF(date_cloture, date_ouverture)), 1) FROM ordre_reparation WHERE date_cloture IS NOT NULL AND statut_ordre <> 'annule'");

$total_ht = array_sum(array_column($ca, 'ca_ht'));
$total_marge = array_sum(array_column($ca, 'marge_brute'));
$total_impayes = array_sum(array_column($impayes, 'reste_a_payer'));

$titre = 'Statistiques';
$page_active = 'statistiques';
$sur_titre = 'Indicateurs calculés à partir des vues SQL';
$avec_graphiques = true;
require('entete.php');
?>
<section class="kpis">
    <div class="kpi"><span class="k-lib">Chiffre d'affaires HT</span><span class="k-val"><?= fcfa($total_ht, false) ?></span><span class="k-sub">FCFA, toutes factures</span></div>
    <div class="kpi"><span class="k-lib">Marge brute</span><span class="k-val"><?= fcfa($total_marge, false) ?></span><span class="k-sub"><?= $total_ht > 0 ? round($total_marge / $total_ht * 100) : 0 ?> % du CA (main-d'œuvre + marge sur pièces)</span></div>
    <div class="kpi<?= $total_impayes > 0 ? ' alerte' : '' ?>"><span class="k-lib">Impayés</span><span class="k-val"><?= fcfa($total_impayes, false) ?></span><span class="k-sub"><?= count($impayes) ?> facture<?= count($impayes) > 1 ? 's' : '' ?></span></div>
    <div class="kpi"><span class="k-lib">Durée moyenne d'immobilisation</span><span class="k-val"><?= h($duree ?? 0) ?> j</span><span class="k-sub">de l'ouverture à la clôture</span></div>
</section>

<section class="grille-2">
    <div class="carte">
        <div class="c-tete"><h2>Chiffre d'affaires et marge par mois</h2></div>
        <canvas id="graphe-ca" height="220"></canvas>
    </div>
    <div class="carte">
        <div class="c-tete"><h2>Pannes fréquentes</h2><span class="muted">par catégorie de prestation</span></div>
        <canvas id="graphe-pannes" height="220"></canvas>
    </div>
</section>

<section class="grille-2" style="margin-top:18px">
    <div class="carte">
        <div class="c-tete"><h2>Productivité de l'atelier</h2></div>
        <table>
            <thead><tr><th>Intervenant</th><th class="droite">Ordres</th><th class="droite">Heures</th><th class="montant">Main-d'œuvre</th></tr></thead>
            <tbody>
            <?php foreach ($prod as $p): ?>
                <tr><td><?= h($p['prenom'] . ' ' . $p['nom']) ?><span class="sous"><?= h(libelle($p['fonction'])) ?></span></td><td class="montant"><?= $p['nb_ordres'] ?></td>
                    <td class="montant"><?= rtrim(rtrim(number_format($p['heures'], 2, ',', ''), '0'), ',') ?></td><td class="montant"><?= fcfa($p['main_oeuvre_facturable'], false) ?></td></tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
    <div class="carte">
        <div class="c-tete"><h2>Pièces les plus utilisées</h2></div>
        <table>
            <thead><tr><th>Pièce</th><th class="droite">Quantité</th><th class="montant">Ventes</th></tr></thead>
            <tbody>
            <?php foreach ($top_pieces as $p): ?>
                <tr><td><?= h($p['designation']) ?></td><td class="montant"><?= $p['qte'] ?></td><td class="montant"><?= fcfa($p['total'], false) ?></td></tr>
            <?php endforeach; ?>
            </tbody>
        </table>
        <h3 style="margin-top:20px">Encaissements par mode</h3>
        <table>
            <tbody>
            <?php foreach ($modes as $m): ?><tr><td><?= h(libelle($m['mode_paiement'])) ?></td><td class="montant"><?= fcfa($m['total'], false) ?></td></tr><?php endforeach; ?>
            </tbody>
        </table>
    </div>
</section>

<div class="carte" style="margin-top:18px">
    <div class="c-tete"><h2>Factures impayées</h2></div>
    <table>
        <thead><tr><th>Facture</th><th>Client</th><th>Véhicule</th><th>Émise le</th><th class="droite">Ancienneté</th><th class="montant">Reste dû</th></tr></thead>
        <tbody>
        <?php foreach ($impayes as $i): ?>
            <tr>
                <td><a class="mono" href="facture.php?id=<?= $i['id_facture'] ?>"><?= h($i['numero_facture']) ?></a></td>
                <td><a href="client.php?id=<?= $i['id_client'] ?>"><?= h(nom_client($i, 'client_')) ?></a></td>
                <td><?= plaque($i['immatriculation']) ?></td>
                <td class="mono"><?= date_fr($i['date_emission']) ?></td>
                <td class="montant"<?= $i['jours'] > 30 ? ' style="color:var(--orange-fonce)"' : '' ?>><?= $i['jours'] ?> j</td>
                <td class="montant"><?= fcfa($i['reste_a_payer'], false) ?></td>
            </tr>
        <?php endforeach; ?>
        <?php if (!$impayes): ?><tr><td colspan="6" class="vide">Aucune facture impayée.</td></tr><?php endif; ?>
        </tbody>
    </table>
</div>

<script>
// Données transmises aux graphiques (Chart.js)
window.STATS = {
    ca: <?= json_encode(array_map(fn($l) => ['mois' => $l['mois'], 'ca' => (float)$l['ca_ht'], 'marge' => (float)$l['marge_brute']], $ca), JSON_HEX_TAG) ?>,
    pannes: <?= json_encode(array_map(fn($l) => ['libelle' => $l['libelle_categorie'], 'nb' => (int)$l['nb_interventions']], $pannes), JSON_HEX_TAG) ?>
};
</script>
<?php require('pied.php'); ?>
