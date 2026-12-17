# TP1 Temps de reprise du service

Jordane Wadefai

Depuis `adm`, le script `watch-vip.sh` interroge la VIP `192.168.56.100` toutes les 0,5 s environ. Le code `000` indique que la sonde n’a reçu aucune réponse HTTP. La durée estimée correspond au nombre de sondes en échec multiplié par 0,5 s.

| Panne provoquée sur n1      | Sondes en échec relevées | Indisponibilité estimée |
| --------------------------- | -----------------------: | ----------------------: |
| Arrêt de Nginx              |                       10 |                   ≈ 5 s |
| Extinction brutale de la VM |                        6 |                   ≈ 3 s |

Les deux mesures sont inférieures à l’objectif de 10 s. Le comptage peut être vérifié sur adm avec les commandes suivantes.

```bash
grep -c ' 000$' /tmp/tp1-bascule-service.log
grep -c ' 000$' /tmp/tp1-bascule-serveur.log
```

**Arrêt de Nginx.** Le serveur n1 continue à émettre des annonces VRRP. Lorsque le contrôle HTTP détecte la panne, sa priorité passe de 150 à 90 avec le poids de −60. Avec sa priorité de 100, n2 prend la VIP. Un poids de −20 aurait laissé n1 à 130, au-dessus de n2, malgré la panne du service.

**Extinction de n1.** Les annonces VRRP cessent. Avec une annonce par seconde, n2 attend environ trois intervalles, plus une fraction liée à sa priorité, avant de prendre la VIP. Lors de cet essai, la reprise a été plus rapide que la détection de la panne applicative.

**Retour de n1.** Après le redémarrage de n1, j’ai vérifié qu’il avait repris la VIP. Sa priorité de 150 lui permet de redevenir maître par préemption, même si n2 assure déjà le service. Cette seconde bascule peut provoquer une brève interruption. Pour l’éviter, on peut configurer les deux instances avec un état initial `BACKUP` et activer `nopreempt`.
