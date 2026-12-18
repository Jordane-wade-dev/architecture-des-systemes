# TP3 : Automatisation de l'administration système avec Ansible

**WADEFAI Jordane**

## 1. Objectif

L'objectif de ce TP est d'automatiser la configuration du service OréadeTrack à l'aide d'Ansible, de vérifier l'idempotence des déploiements et de réaliser une mise à jour progressive sur un cluster à haute disponibilité.

## 2. Environnement

| Machine | Adresse IP | Rôle |
|---|---|---|
| adm | 192.168.56.10 | Contrôleur Ansible |
| n1 | 192.168.56.11 | Nœud du cluster |
| n2 | 192.168.56.12 | Nœud du cluster |
| VIP | 192.168.56.100 | Accès au service web |

- Debian 12
- Ansible Core 2.14.18
- Git 2.39.5
- Nginx
- Pacemaker et Corosync

## 3. Préparation et inventaire

Un compte d'automatisation `ansible` a été créé sur les deux nœuds. L'authentification SSH repose sur une clé ED25519 et permet l'exécution des commandes avec élévation de privilèges sans saisie de mot de passe.

L'inventaire contient deux groupes, `web` et `cluster`. Les tests Ansible ont renvoyé `pong` sur les deux machines.

## 4. Déploiement et idempotence

Le rôle `web` permet de centraliser l'installation des paquets, la configuration de Nginx et le déploiement de la page OréadeTrack.

Une simulation a été effectuée avec les options `--check --diff` afin d'identifier les différences entre la configuration existante et celle attendue.

Après application du playbook, une nouvelle exécution a donné les résultats suivants :

| Nœud | ok | changed | failed |
|---|---:|---:|---:|
| n1 | 11 | 0 | 0 |
| n2 | 11 | 0 | 0 |

Ces résultats confirment l'idempotence du rôle.

## 5. Mise à jour progressive

Le playbook `rolling-update.yml` permet de mettre à jour les nœuds successivement en coordination avec Pacemaker.

Chaque nœud est placé en standby avant le déploiement de la version 1.1, puis réintégré au cluster après vérification.

Les deux nœuds ont été mis à jour sans erreur d'exécution.

## 6. Mesure de disponibilité

| Résultat | Valeur |
|---|---:|
| Réponses HTTP 200 | 371 |
| Erreurs HTTP 5xx | 0 |
| Absences de réponse (000) | 12 |
| Indisponibilité cumulée estimée | 6 secondes |

Les 383 sondes enregistrées entre 07:07:30.966 et 07:10:48.130 comportent deux séries de six échecs. Au rythme d'environ une sonde toutes les 0,5 seconde, cela représente environ trois secondes par bascule, soit six secondes cumulées. Le taux de sondes réussies est de 96,87 % sur cette période.

La mise à jour progressive a permis de limiter l'interruption du service. Cependant, une disponibilité totale n'a pas été atteinte, puisque douze requêtes n'ont obtenu aucune réponse.

## 7. Conclusion

L'automatisation avec Ansible facilite la gestion des configurations, réduit les interventions manuelles et garantit la reproductibilité du déploiement.

La version 1.1 d'OréadeTrack est présente sur les deux nœuds. Le cluster est opérationnel et Nginx reste sous le contrôle de Pacemaker.

## 8. Livrables

- [Projet Ansible (archive sans .git)](tp3-oreade-infra.tgz)
- [Inventaire et tests](tp3-inventaire.txt)
- [Idempotence](tp3-idempotence.txt)
- [Journal du rolling update](tp3-rolling.log)
- [Comptage des sondes](tp3-rolling-comptage.txt)
- [Exécution du rolling update](tp3-rolling-playbook.txt)
- [Vérifications finales](tp3-verifications.txt)
- [Historique Git](tp3-git-log.txt)
- [Réponses aux questions](tp3-reponses.md)
- [Captures d'écran et explications](captures/README.md)

La sortie texte initiale de la simulation et le premier récapitulatif d'application n'ont pas été conservés dans le fichier d'idempotence. La capture 6 présente la fin de la simulation ; les captures 7 et 8 et le journal exporté attestent du second passage. La mission bonus n'a pas été traitée.

## 9. Snapshots

Les snapshots VirtualBox `fin-TP3` ont été pris sur adm, n1 et n2.
