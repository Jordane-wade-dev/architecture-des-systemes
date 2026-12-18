# TP2 : Mesures des bascules

Jordane Wadefai

Depuis adm, `watch-vip.sh` sonde la VIP toutes les 0,5 s environ. Les codes 000 ou 500 à 509 sont comptés par la commande `grep -c ' 000\| 50[0-9]' fichier.log`. Le RTO estimé est le nombre de sondes en échec multiplié par 0,5 s selon la méthode du TP. Il s'agit d'une estimation de l'interruption HTTP côté client, et non d'une mesure exacte à la milliseconde.

| Scénario | Sondes en échec | RTO estimé | Détection | Visible du client ? |
|---|---:|---:|---|---|
| Standby n1 | 6 | ≈ 3 s | Demande administrative | Oui, interruption brève |
| Move vers n1 | 6 | ≈ 3 s | Déplacement demandé | Oui, interruption brève |
| Premier kill Nginx | 20 | ≈ 10 s | Moniteur Nginx (15 s) ; redémarrage local | Oui |
| Deuxième kill Nginx | 7 | ≈ 3,5 s | Moniteur et seuil de deux échecs ; migration vers n2 | Oui |
| Extinction brutale de n2 | 14 | ≈ 7 s | Perte du jeton Corosync et changement d'appartenance | Oui |

Les cinq comptages ont été vérifiés à partir des [logs exportés](logs/). Les mesures des deux kills sont également visibles dans la [capture du comptage](captures/11-comptage-kill.png).

Lors du poweroff, n2 était actif : il a donc été éteint plutôt que n1. Le [journal](tp2-journal-poweroff.txt) indique un timeout du jeton de 3000 ms puis la perte de n2 à 03:58:07. N1 a repris la VIP et Nginx. À 04:05:03, n2 a réintégré le cluster ; les ressources sont restées sur n1. Les avertissements de fencing montrent la limite du laboratoire.
