// Garage : petits comportements côté navigateur (pas d'animation)
document.addEventListener('DOMContentLoaded', function () {

    // Touche « / » : place le curseur dans la recherche globale (sauf si on écrit déjà dans un champ)
    var recherche = document.getElementById('recherche-globale');
    if (recherche) {
        document.addEventListener('keydown', function (e) {
            var cible = e.target.tagName;
            if (e.key === '/' && cible !== 'INPUT' && cible !== 'TEXTAREA' && cible !== 'SELECT') {
                e.preventDefault();
                recherche.focus();
                recherche.select();
            }
        });
    }

    // Confirmation avant les actions importantes (attribut data-confirm sur un formulaire ou un lien)
    document.querySelectorAll('form[data-confirm]').forEach(function (form) {
        form.addEventListener('submit', function (e) {
            if (!confirm(form.getAttribute('data-confirm'))) e.preventDefault();
        });
    });
    document.querySelectorAll('a[data-confirm]').forEach(function (lien) {
        lien.addEventListener('click', function (e) {
            if (!confirm(lien.getAttribute('data-confirm'))) e.preventDefault();
        });
    });

    // Champs numériques strictement positifs (attribut data-positif)
    document.querySelectorAll('form').forEach(function (form) {
        form.addEventListener('submit', function (e) {
            var erreurs = [];
            form.querySelectorAll('[data-positif]').forEach(function (champ) {
                if (champ.value !== '' && Number(champ.value) <= 0) {
                    erreurs.push((champ.dataset.nom || champ.name) + ' doit être strictement positif.');
                    champ.classList.add('erreur');
                }
            });
            if (erreurs.length > 0) {
                e.preventDefault();
                alert('Veuillez corriger :\n\n' + erreurs.join('\n'));
            }
        });
        form.querySelectorAll('input').forEach(function (champ) {
            champ.addEventListener('input', function () { champ.classList.remove('erreur'); });
        });
    });

    // Paiement : référence obligatoire pour Wave, Orange Money et virement
    var mode = document.getElementById('mode_paiement');
    var reference = document.getElementById('reference_transaction');
    if (mode && reference) {
        var majReference = function () {
            reference.required = ['wave', 'orange_money', 'virement'].indexOf(mode.value) !== -1;
            reference.placeholder = reference.required ? 'Obligatoire' : 'Facultative';
        };
        mode.addEventListener('change', majReference);
        majReference();
    }

    // Ouverture d'un ordre : rappel du dernier kilométrage connu (R4)
    var vehicule = document.getElementById('id_vehicule');
    var km = document.getElementById('km_entree');
    var aide = document.getElementById('km_aide');
    if (vehicule && km && aide && vehicule.dataset.km) {
        var derniers = JSON.parse(vehicule.dataset.km);
        var majKm = function () {
            var dernier = derniers[vehicule.value];
            km.min = dernier || 0;
            aide.textContent = dernier ? 'Dernier relevé : ' + Number(dernier).toLocaleString('fr-FR') + ' km' : '';
        };
        vehicule.addEventListener('change', majKm);
        majKm();
    }

    // Graphiques de la page Statistiques (sobres : graphite et orange)
    if (window.STATS && window.Chart) {
        Chart.defaults.font.family = 'Inter, "Segoe UI", system-ui, sans-serif';
        Chart.defaults.color = '#5E6066';
        Chart.defaults.animation = false;
        var fcfa = function (v) { return Number(v).toLocaleString('fr-FR'); };

        new Chart(document.getElementById('graphe-ca'), {
            type: 'bar',
            data: {
                labels: STATS.ca.map(function (l) { return l.mois; }),
                datasets: [
                    { label: 'CA HT', data: STATS.ca.map(function (l) { return l.ca; }), backgroundColor: '#3A3D42', borderRadius: 3 },
                    { label: 'Marge brute', data: STATS.ca.map(function (l) { return l.marge; }), backgroundColor: '#E8590C', borderRadius: 3 }
                ]
            },
            options: {
                plugins: { legend: { position: 'bottom' }, tooltip: { callbacks: { label: function (c) { return c.dataset.label + ' : ' + fcfa(c.raw) + ' FCFA'; } } } },
                scales: { y: { ticks: { callback: fcfa }, grid: { color: '#F0F0EE' } }, x: { grid: { display: false } } }
            }
        });

        new Chart(document.getElementById('graphe-pannes'), {
            type: 'bar',
            data: {
                labels: STATS.pannes.map(function (l) { return l.libelle; }),
                datasets: [{ label: 'Interventions', data: STATS.pannes.map(function (l) { return l.nb; }), backgroundColor: '#3A3D42', borderRadius: 3 }]
            },
            options: {
                indexAxis: 'y',
                plugins: { legend: { display: false } },
                scales: { x: { grid: { color: '#F0F0EE' }, ticks: { precision: 0 } }, y: { grid: { display: false } } }
            }
        });
    }
});

// Page de connexion : afficher / masquer le mot de passe
document.querySelectorAll('[data-voir]').forEach(function (bouton) {
    bouton.addEventListener('click', function () {
        var champ = document.getElementById(bouton.dataset.voir);
        var visible = champ.type === 'password';
        champ.type = visible ? 'text' : 'password';
        bouton.classList.toggle('actif', visible);
        bouton.setAttribute('aria-label', visible ? 'Masquer le mot de passe' : 'Afficher le mot de passe');
        champ.focus();
    });
});
