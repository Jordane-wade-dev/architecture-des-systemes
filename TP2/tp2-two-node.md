# TP2 : Quorum à deux nœuds

Jordane Wadefai

Dans `/etc/corosync/corosync.conf`, la section quorum contient :

```text
quorum {
    provider: corosync_votequorum
    two_node: 1
}
```

Dans un cluster de deux nœuds possédant chacun un vote, le quorum classique exige deux votes sur deux. La perte d'un seul nœud empêcherait donc le survivant d'atteindre la majorité.

La directive `two_node: 1` abaisse le seuil de quorum à un vote pour permettre au nœud survivant de continuer à fonctionner seul. Le mode à deux nœuds active normalement aussi l'attente de tous les nœuds au premier démarrage (wait_for_all).

Cette configuration ne constitue pas un arbitrage fiable en cas de partition réseau : les deux nœuds peuvent se croire seuls et vouloir porter simultanément la VIP et Nginx. Dans ce TP, le fencing est désactivé et la perte du quorum est ignorée ; il existe donc un risque de split-brain. La coupure électrique simulée n'est pas une simulation de partition réseau.

Une solution de production doit associer une politique de quorum appropriée (par exemple un troisième vote fourni par un qdevice) à un mécanisme de fencing opérationnel pour garantir l'exclusivité des ressources. Le qdevice seul ne garantit pas l'isolation physique du nœud concurrent.

Preuve : [configuration et état initial](tp2-cluster.txt), [journal de la disparition et du retour de n2](tp2-journal-poweroff.txt).
