# Post-mortem - ORE-2042 (split-brain)

WADEFAÏ Jordane - 18/12/2026

## 1. Résumé
Le trafic Corosync entre les deux nœuds a été volontairement bloqué pour reproduire une partition du cluster. Le 18 décembre, n1 et n2 ont tous deux porté la VIP. Zabbix a détecté le split-brain 9 secondes après la modification. Le cluster a été rétabli sans redémarrage de VM.

## 2. Impact
La double VIP débute vers 10:26:21. La vérification à 10:29:01 confirme qu'elle est redevenue unique (au plus 2 min 40 s selon les pièces jointes). Les requêtes enregistrées par la sonde étaient à 200, mais les clients pouvaient atteindre l'un ou l'autre nœud selon leur cache ARP. Une écriture sur un nœud aurait donc pu être absente de l'autre. Aucun fichier dans uploads au constat. Retour à deux nœuds à 10:29:20.

## 3. Chronologie

Sources : fichier incidents/chrono-incident.txt (C), incidents/ORE-2042-diagnostic.txt (D), contenant les extraits de journaux Corosync/Pacemaker, les événements Zabbix et les relevés client.

| Heure | Événement | Source |
|---|---|---|
| 10:26:14 | Règle sur n2 bloquant UDP 5405 | C l. 11 |
| 10:26:17 | Perte du token Corosync (3000 ms) | D, journal Corosync |
| 10:26:21 | Membership séparé ; n2 démarre la VIP | D, journaux Corosync/Pacemaker |
| 10:26:22 | Sonde servie par n2 ; alerte cluster dégradé | D, sonde/alerts.log |
| 10:26:23 | Alerte split-brain | D, alerts.log |
| 10:26:24 | nginx démarré sur n2 | D, journal Pacemaker |
| 10:27:25 | Double VIP, deux MAC, 1 vote par nœud | C l. 12 / D |
| 10:27:27 | Sonde de nouveau servie par n1 | D, sonde client |
| 10:28:43 | Preuves conservées, standby sur n2 | C l. 13-14 |
| 10:29:01 | Une seule MAC ; règle fautive supprimée | C l. 15-16 |
| 10:29:04 | Split-brain RESOLVED | D, alerts.log |
| 10:29:07 | Cluster dégradé RESOLVED | D, alerts.log |
| Avant 10:29:20 | Total votes 2, knet connecté | D, section « Reformation » |
| 10:29:20 | n2 unstandby, les deux nœuds Online | C l. 17 |
| 10:30:48 | VIP unique, vérifications et --check OK | C l. 18 / D |

## 4. Cause racine
**Cause déclenchante :** filtrage du port Corosync UDP 5405 par nftables sur n2.

**Cause racine :** le cluster à deux membres est configuré pour continuer seul sans mécanisme de fencing ni arbitre. Une perte de communication peut donc entraîner deux porteurs pour la même VIP.

Les cinq pourquoi :
1. Pourquoi le client pouvait-il atteindre deux serveurs ? Les deux portaient la VIP.
2. Pourquoi n2 l'a-t-il démarrée ? Il ne recevait plus les messages de n1.
3. Pourquoi un nœud seul pouvait-il continuer ? two_node=1 et no-quorum-policy=ignore permettent de maintenir l'activité.
4. Pourquoi n2 n'a-t-il pas vérifié que n1 était arrêté ? STONITH était désactivé ; aucun fencing.
5. Pourquoi cette configuration était-elle encore présente ? La configuration pédagogique du TP2 n'avait pas été complétée par un arbitre et un mécanisme d'isolement avant la mise en exploitation.

## 5. Détection
L'alerte split-brain est apparue à 10:26:23, soit 9 secondes après la cause. L'alerte cluster dégradé est apparue une seconde avant. Le contrôle HTTP restait à 200. L'alerte sur la redondance est donc essentielle. Une dépendance entre les alertes pourrait réduire les notifications redondantes.

## 6. Résolution
Après collecte des preuves, n2 a été mis en standby pour arrêter la double activité. Une seule MAC a été vérifiée depuis adm. La règle fautive a été supprimée, Corosync a retrouvé ses deux membres, puis n2 a été remis en service. Les ressources sont restées sur n1. Vérifications finales : VIP unique, aucune alerte active et Ansible --check à changed=0.

## 7. Actions correctives

| Action | Responsable | Échéance |
|---|---|---|
| Mettre en place un qdevice/qnetd et appliquer no-quorum-policy=stop | Exploitation | Avant production |
| Activer un fencing adapté et tester la perte d'un nœud | Exploitation | Avant production |
| Gérer nftables par Ansible, autoriser UDP 5405 et vérifier le pare-feu actif | Exploitation | Avant production |
| Ajouter un lien Corosync indépendant | Réseau | Sprint suivant |
| Imposer une revue avant toute modification réseau ou pare-feu (non technique) | Responsable technique | Immédiat |
| Organiser un exercice régulier de diagnostic split-brain (non technique) | Responsable technique | Premier exercice sous un mois |

## 8. Bilan
La supervision a détecté un problème qui n'était pas visible au niveau HTTP. Le diagnostic a montré qu'un ping fonctionnel ne prouve pas que Corosync fonctionne correctement. Le rétablissement n'a nécessité aucun redémarrage. Pour une exploitation réelle, le fencing et le quorum doivent être renforcés et testés.
