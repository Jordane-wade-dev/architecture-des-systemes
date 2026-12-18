# TP2 : Cluster de haute disponibilité avec Pacemaker et Corosync

Jordane Wadefai

## Objectif

Construire un cluster actif/passif pour OréadeTrack à partir de l'environnement du TP1 et mesurer la reprise du service HTTP après plusieurs types de panne.

## 1. Environnement

Trois VM Debian 12 dans VirtualBox : adm (192.168.56.10) pour les tests, n1 (192.168.56.11) et n2 (192.168.56.12) pour le cluster `oreade-ha`. La VIP est 192.168.56.100/24 sur `enp0s8`. Keepalived a été désactivé avant la mise en place de Pacemaker. Les noms des machines ont été configurés dans `/etc/hosts`.

Versions relevées : Pacemaker 2.1.5, Corosync 3.1.7 et PCS 0.11.5.

## 2. Construction et configuration

Les deux nœuds ont rejoint le cluster et disposent du quorum. Nginx a été désactivé au démarrage systemd sur les deux serveurs, puis pris en charge par Pacemaker.

Le groupe `oreade_web` contient `oreade_vip` (IPaddr2) et `oreade_nginx` (systemd:nginx), dans cet ordre. Les propriétés utilisées pour le laboratoire sont `stonith-enabled=false`, `no-quorum-policy=ignore` et `resource-stickiness=100`. Pour Nginx, le seuil de migration est réglé à deux échecs et le délai d'expiration à 120 s.

Depuis adm, l'adresse virtuelle répond et `/health` renvoie `ok`.

## 3. Résultats

Les cinq scénarios ont été testés. Les indisponibilités estimées vont de 3 à 10 secondes. Le premier arrêt de Nginx a été suivi d'une reprise locale et le deuxième a déclenché une migration après deux échecs rapprochés. Après l'arrêt brutal de n2 et son redémarrage, les ressources sont restées sur n1. Aucune contrainte de déplacement résiduelle n'est présente.

Le cluster fonctionne dans le cadre du TP mais n'est pas sécurisé pour la production : absence de fencing, arbitrage à deux nœuds et absence de réplication des données applicatives.

## Livrables

- [État initial et quorum](tp2-cluster.txt)
- [Analyse du quorum à deux nœuds](tp2-two-node.md)
- [Configuration des ressources](tp2-ressources.txt)
- [Mesures de bascule](tp2-bascules.md)
- [Réponses aux questions](tp2-reponses.md)
- [Extrait des journaux](tp2-journal-poweroff.txt)
- [Logs HTTP](logs/)
- [Captures et explications](captures/README.md)

Un snapshot VirtualBox nommé `fin-TP2` a été pris sur chacune des trois VM (n1, n2 et adm). Le bonus facultatif n'a pas été réalisé.
