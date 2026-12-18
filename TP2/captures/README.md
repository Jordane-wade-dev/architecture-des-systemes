# Captures du TP2

Les captures ont été recadrées afin de conserver les sorties utiles et d'écarter notamment les commandes contenant le mot de passe de laboratoire.

| Figure | Preuve |
|---|---|
| [01](01-cluster.png) | Appartenance au cluster, lien knet et quorum à deux nœuds. |
| [02](02-proprietes.png) | Propriétés et stickiness. |
| [03](03-groupe.png) | Groupe VIP/Nginx démarré sur n1. |
| [04](04-n1-actif.png) | N1 porte la VIP ; Nginx actif mais désactivé au boot. |
| [05](05-n2-secours.png) | N2 sans VIP, Nginx inactif et désactivé. |
| [06](06-validation-http.png) | Tests HTTP et résolution des noms depuis adm. |
| [07](07-standby-retour.png) | Standby de n1 et maintien du groupe sur n2 après unstandby. |
| [08](08-move-contrainte.png) | Déplacement sur n1 et contrainte de localisation. |
| [09](09-contrainte-supprimee.png) | Suppression de la contrainte. |
| [10](10-double-kill.png) | Deux échecs et groupe déplacé sur n2. |
| [11](11-comptage-kill.png) | Comptage des indisponibilités des deux kills. |
| [12](12-poweroff.png) | N2 hors ligne, groupe repris par n1. |
| [13](13-retour-n2.png) | Les deux nœuds sont en ligne ; le groupe reste sur n1. |
| [14](14-journal-poweroff.png) | Timeout Corosync, perte de n2 et réintégration. |
| [15](15-validation-finale-logs.png) | Dernier health check, liste des logs, comptage standby. |
| [16](16-comptage-move.png) | Comptage des six sondes en échec du déplacement. |
