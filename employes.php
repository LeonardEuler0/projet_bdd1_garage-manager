<?php
// Gestion des employés et de leurs comptes d'accès (réservée au gérant)
require_once('fonctions.php');
exiger_droit('employes');

if (est_post()) {
    $action = $_POST['action'] ?? '';
    $id = entier('id_employe');
    if ($action === 'ajouter') {
        $mdp = $_POST['mot_de_passe'] ?? '';
        tenter(fn() => requete($conn,
            'INSERT INTO employe (nom, prenom, telephone, fonction, date_embauche, actif, login, mot_de_passe_hash) VALUES (?, ?, ?, ?, ?, 1, ?, ?)',
            [champ('nom'), champ('prenom'), champ('telephone'), champ('fonction'), champ('date_embauche') ?? date('Y-m-d'),
             champ('login'), (champ('login') && $mdp !== '') ? password_hash($mdp, PASSWORD_DEFAULT) : null]), 'Employé ajouté.');
    } elseif ($action === 'modifier') {
        tenter(fn() => requete($conn, 'UPDATE employe SET nom = ?, prenom = ?, telephone = ?, fonction = ?, date_embauche = ? WHERE id_employe = ?',
            [champ('nom'), champ('prenom'), champ('telephone'), champ('fonction'), champ('date_embauche'), $id]), 'Employé modifié.');
    } elseif ($action === 'actif') {
        if ($id === (int)utilisateur()['id_employe']) flash('erreur', 'Vous ne pouvez pas désactiver votre propre compte.');
        else tenter(fn() => requete($conn, 'UPDATE employe SET actif = NOT actif WHERE id_employe = ?', [$id]), 'Statut de l\'employé modifié.');
    } elseif ($action === 'mot_de_passe') {
        tenter(fn() => requete($conn, 'UPDATE employe SET login = ?, mot_de_passe_hash = ? WHERE id_employe = ?',
            [champ('login'), password_hash($_POST['mot_de_passe'] ?? '', PASSWORD_DEFAULT), $id]), 'Compte mis à jour.');
    }
    rediriger('employes');
}

$employes = toutes_lignes($conn, "SELECT e.*, (SELECT COUNT(*) FROM ordre_reparation o WHERE o.id_employe = e.id_employe) AS nb_ouverts,
        (SELECT COALESCE(SUM(heures_passees),0) FROM realiser r WHERE r.id_employe = e.id_employe) AS heures
        FROM employe e ORDER BY e.actif DESC, FIELD(e.fonction,'gerant','receptionniste','mecanicien','apprenti','magasinier'), e.nom");
$edit = isset($_GET['edit']) ? une_ligne($conn, 'SELECT * FROM employe WHERE id_employe = ?', [(int)$_GET['edit']]) : null;

$titre = 'Employés';
$page_active = 'employes';
$sur_titre = 'Employés et comptes d\'accès';
require('entete.php');
?>
<section class="grille">
    <div class="carte">
        <div class="table-wrap">
        <table>
            <thead><tr><th>Employé</th><th>Fonction</th><th>Téléphone</th><th>Embauché le</th><th class="droite">Heures</th><th>Compte</th><th>État</th><th></th></tr></thead>
            <tbody>
            <?php foreach ($employes as $e): ?>
                <tr<?= $e['actif'] ? '' : ' class="muted"' ?>>
                    <td><b><?= h($e['prenom'] . ' ' . $e['nom']) ?></b></td>
                    <td><?= h(libelle($e['fonction'])) ?></td>
                    <td class="mono"><?= h($e['telephone']) ?></td>
                    <td class="mono"><?= date_fr($e['date_embauche']) ?></td>
                    <td class="montant"><?= rtrim(rtrim(number_format($e['heures'], 2, ',', ''), '0'), ',') ?></td>
                    <td><?= $e['login'] ? '<span class="mono">' . h($e['login']) . '</span>' : '<span class="muted">aucun</span>' ?></td>
                    <td><?= $e['actif'] ? '<span class="statut s-ok">Actif</span>' : '<span class="statut">Inactif</span>' ?></td>
                    <td class="droite nowrap">
                        <a href="<?= page_courante() ?>?edit=<?= $e['id_employe'] ?>">Modifier</a>
                        <?php if ($e['id_employe'] != utilisateur()['id_employe']): ?>
                        <form method="post" style="display:inline" data-confirm="Changer le statut de cet employé ?"><input type="hidden" name="action" value="actif"><input type="hidden" name="id_employe" value="<?= $e['id_employe'] ?>"><button class="lien-btn" style="margin-left:8px"><?= $e['actif'] ? 'Désactiver' : 'Réactiver' ?></button></form>
                        <?php endif; ?>
                    </td>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
        </div>
    </div>

    <div>
    <?php if ($edit): ?>
        <div class="carte">
            <div class="c-tete"><h2>Modifier <?= h($edit['prenom'] . ' ' . $edit['nom']) ?></h2><a href="employes">Fermer</a></div>
            <form method="post">
                <input type="hidden" name="action" value="modifier"><input type="hidden" name="id_employe" value="<?= $edit['id_employe'] ?>">
                <div class="champ" style="margin-bottom:10px"><label>Prénom *</label><input name="prenom" required maxlength="100" value="<?= h($edit['prenom']) ?>"></div>
                <div class="champ" style="margin-bottom:10px"><label>Nom *</label><input name="nom" required maxlength="100" value="<?= h($edit['nom']) ?>"></div>
                <div class="champ" style="margin-bottom:10px"><label>Téléphone</label><input name="telephone" maxlength="20" class="mono" value="<?= h($edit['telephone']) ?>"></div>
                <div class="champ" style="margin-bottom:10px"><label>Fonction *</label><select name="fonction"><?= options(choix(FONCTIONS), $edit['fonction']) ?></select></div>
                <div class="champ"><label>Date d'embauche *</label><input type="date" name="date_embauche" required value="<?= h($edit['date_embauche']) ?>"></div>
                <div class="form-actions"><button class="btn sec" type="submit">Enregistrer</button></div>
            </form>
        </div>
        <div class="carte">
            <div class="c-tete"><h2>Compte d'accès</h2></div>
            <form method="post">
                <input type="hidden" name="action" value="mot_de_passe"><input type="hidden" name="id_employe" value="<?= $edit['id_employe'] ?>">
                <div class="champ" style="margin-bottom:10px"><label>Identifiant *</label><input name="login" required maxlength="50" class="mono" value="<?= h($edit['login']) ?>"></div>
                <div class="champ"><label>Nouveau mot de passe *</label><input type="password" name="mot_de_passe" required minlength="6"></div>
                <div class="form-actions"><button class="btn" type="submit"><?= $edit['login'] ? 'Changer le mot de passe' : 'Créer le compte' ?></button></div>
            </form>
        </div>
    <?php else: ?>
        <div class="carte">
            <div class="c-tete"><h2>Nouvel employé</h2></div>
            <form method="post">
                <input type="hidden" name="action" value="ajouter">
                <div class="champ" style="margin-bottom:10px"><label>Prénom *</label><input name="prenom" required maxlength="100"></div>
                <div class="champ" style="margin-bottom:10px"><label>Nom *</label><input name="nom" required maxlength="100"></div>
                <div class="champ" style="margin-bottom:10px"><label>Téléphone</label><input name="telephone" maxlength="20" class="mono"></div>
                <div class="champ" style="margin-bottom:10px"><label>Fonction *</label><select name="fonction"><?= options(choix(FONCTIONS), 'mecanicien') ?></select></div>
                <div class="champ" style="margin-bottom:10px"><label>Date d'embauche *</label><input type="date" name="date_embauche" required value="<?= date('Y-m-d') ?>"></div>
                <div class="champ" style="margin-bottom:10px"><label>Identifiant de connexion</label><input name="login" maxlength="50" class="mono"><span class="muted" style="font-size:12px">Laisser vide si pas d'accès à l'application</span></div>
                <div class="champ"><label>Mot de passe</label><input type="password" name="mot_de_passe" minlength="6"></div>
                <div class="form-actions"><button class="btn" type="submit">Ajouter l'employé</button></div>
            </form>
        </div>
    <?php endif; ?>
    </div>
</section>
<?php require('pied.php'); ?>
