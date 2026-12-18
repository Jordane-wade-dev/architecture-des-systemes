# Runbook d'astreinte - OréadeTrack

WADEFAÏ Jordane

## Informations utiles

| Machine | IP | Fonction |
|---|---|---|
| adm | 192.168.56.10 | Ansible et Zabbix (port 8080) |
| n1 | 192.168.56.11 | Nœud du cluster |
| n2 | 192.168.56.12 | Nœud du cluster |
| VIP | 192.168.56.100 | Accès au site |

Dépôt sur adm : `~/oreade-infra`. Les commandes Ansible se lancent depuis ce dossier. Noter l'heure avec `date` avant chaque action. Vérifier dans l'ordre : client, ressource, quorum, réseau, service local, système, conformité. Ne jamais redémarrer pour tester, ni restaurer de snapshot avant d'avoir trouvé la cause.

## Alerte : OreadeTrack : VIP indisponible - sévérité Haut

**Signification :** deux relevés /health consécutifs ne valent pas 200.  
**Impact :** service potentiellement indisponible.

**Premières vérifications :**
1. `curl -sv --max-time 3 http://192.168.56.100/health` puis tester aussi / : HTTP 200 attendu pour les deux.
2. `pcs status` : groupe oreade_web démarré, pas d'échec. `pcs constraint --full` : pas de contrainte temporaire oubliée.
3. `ip -4 -br addr` sur n1 et n2 : VIP sur un seul nœud. `ip neigh show 192.168.56.100` sur adm : MAC du porteur.
4. Sur le porteur : `systemctl status nginx`, `nginx -t`, `curl 127.0.0.1/health`, `journalctl -u nginx -n 30`, `df -h /`.

**Actions autorisées :** activer oreade_web si sa désactivation est confirmée ; corriger par Ansible après `--check --diff` ; nettoyer les échecs seulement après diagnostic.  
**À éviter :** démarrer nginx à la main, arrêter les deux nœuds ou modifier sa configuration localement.  
**Escalade :** responsable technique après 15 minutes sans rétablissement.

## Alerte : OreadeTrack : cluster degrade (moins de 2 noeuds en ligne) - sévérité Moyen

**Signification :** la redondance du cluster est réduite.  
**Impact :** le site peut rester accessible mais il n'y a plus de secours.

**Premières vérifications :**
1. `curl -s http://192.168.56.100/health` : ok.
2. `pcs status nodes`, `corosync-quorumtool -s` : n1 et n2 Online, Total votes 2.
3. `ping -c2 192.168.56.12` et tester l'autre nœud ; `systemctl is-active corosync pacemaker` : active.
4. `corosync-cfgtool -s` : lien connected. Si le ping passe mais pas Corosync, examiner `nft list ruleset` et les journaux.

**Actions autorisées :** démarrer le cluster du nœud absent si son arrêt est expliqué ; lever le standby seulement si la maintenance est finie.  
**À éviter :** redémarrer le nœud actif ; déplacer la VIP sans justification.  
**Escalade :** responsable technique dans l'heure, immédiatement si le site devient indisponible.

## Alerte : OreadeTrack : split-brain suspecte - sévérité Désastre

**Signification :** les deux nœuds portent la VIP ou chacun se voit comme le seul membre.  
**Impact :** risque d'incohérence de données, même si HTTP répond 200.

**Premières vérifications :**
1. `ip -4 -br addr` et `pcs status` sur les deux nœuds : VIP unique et même vue du cluster attendues.
2. Sur adm, `arping -c3 -I enp0s8 192.168.56.100` : une seule MAC attendue.
3. `corosync-quorumtool -s` : 2 votes attendus ; `corosync-cfgtool -s` : connected.
4. Examiner `nft list ruleset` (UDP 5405), `journalctl -u corosync` et les contenus de /var/www/oreade/uploads des deux côtés.

**Actions :** sauvegarder les preuves et escalader immédiatement. Identifier le porteur initial dans Zabbix. Neutraliser l'autre nœud sur ce nœud avec `pcs node standby` uniquement après validation du choix, vérifier une seule VIP, retirer la cause identifiée, attendre les deux votes puis lever le standby.  
**À éviter :** réparer le lien avant de neutraliser la double activité, redémarrer les deux nœuds ou supprimer des données.  
**Escalade :** responsable technique immédiatement ; décision de fusion des données à valider.

## Alerte : OreadeTrack : version servie differente de {$OREADE.VERSION} - sévérité Moyen

**Signification :** la VIP ne sert pas la version validée.  
**Impact :** service accessible, risque de comportement incorrect.

**Premières vérifications :**
1. `curl -sI http://192.168.56.100/ | grep -i X-App-Version` : 1.1 attendu.
2. Vérifier le porteur par `ip -4 -br addr`, consulter les versions sur les nœuds et `git log -3` ; vérifier si une mise à jour est en cours.
3. `ansible-playbook site.yml --check --diff` : pas de dérive ; contrôler la version de référence dans group_vars/web.yml et la macro Zabbix.

**Actions autorisées :** réappliquer le rôle sur le nœud concerné ; mettre à jour la macro seulement après validation d'une nouvelle version.  
**À éviter :** modifier la page à la main ou changer la macro pour masquer l'alerte.  
**Escalade :** responsable applicatif dans l'heure (immédiatement si erreurs clients).

## Alerte : OreadeTrack : page d'accueil en erreur - sévérité Haut

Fiche ajoutée après ORE-2041.

**Signification :** la page / répond avec une erreur, même si /health reste à 200.  
**Impact :** page inaccessible.

**Premières vérifications :**
1. Tester le code HTTP de / et /health depuis adm.
2. Sur le porteur : `tail -5 /var/log/nginx/error.log` et `ls -l /var/www/oreade/index.html` : 0644 attendu.
3. `ansible-playbook site.yml --check --diff --limit n1` (adapter au porteur) : identifier la dérive.
4. Vérifier aussi la résolution DNS/NAT avant de lancer Ansible : `curl -sI http://deb.debian.org`.

**Actions autorisées :** réappliquer le rôle sur le nœud après lecture du diff.  
**À éviter :** lancer un chmod à la main ou déplacer le service pour masquer l'erreur.  
**Escalade :** responsable technique après 15 minutes.

## Alerte : OreadeTrack : erreurs intermittentes sur la page d'accueil - sévérité Moyen

Fiche ajoutée après ORE-2043.

**Signification :** au moins trois erreurs HTTP sur trois minutes.  
**Impact :** une partie des requêtes échoue.

**Premières vérifications :**
1. `for i in $(seq 10); do curl -s -o /dev/null -w '%{http_code} ' --max-time 2 http://192.168.56.100/; done` : 200 répété attendu.
2. Tester directement le nœud porteur puis `curl 127.0.0.1/` sur ce nœud. Examiner access.log pour savoir si les requêtes atteignent nginx.
3. `tcpdump -nn -i enp0s8 'tcp port 80'` : vérifier les resets ; `nft list ruleset` : rechercher reject/drop/numgen.
4. `git log -5`, `git show` et `ansible-playbook site.yml --check --diff` : une configuration conforme peut provenir d'un code erroné.

**Actions autorisées :** corriger le rôle, enregistrer le correctif, faire un check puis redéployer.  
**À éviter :** vider tout le pare-feu, redémarrer nginx sans cause identifiée.  
**Escalade :** responsable technique dans les 30 minutes.

## Après intervention

Vérifier la page et /health (200), `pcs status` (2 nœuds), la VIP unique et les alertes résolues dans Zabbix. Contrôler `ansible-playbook site.yml --check` (changed=0). Noter la cause, l'heure et les commandes de correction.
