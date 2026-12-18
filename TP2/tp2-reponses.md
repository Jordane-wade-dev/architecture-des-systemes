# TP2 : Réponses aux questions

Jordane Wadefai

## Mission 1.3 : Quorum

La directive `two_node: 1` permet au survivant d'un cluster à deux nœuds de conserver le quorum avec un seul vote. Sans troisième vote ni fencing, une coupure du réseau peut toutefois conduire les deux côtés à activer les mêmes ressources. Voir [l'analyse du quorum](tp2-two-node.md).

## Mission 2.4 : Réponse aux limites du TP1

| Élément | Limite du TP1 traitée |
|---|---|
| Groupe `oreade_web` | L'ordre et la colocation des ressources sont imposés : démarrage de la VIP puis de Nginx, arrêt en sens inverse, sur un seul nœud à la fois lorsque le cluster fonctionne normalement. |
| `resource-stickiness=100` | Une ressource déjà active est favorisée sur son nœud actuel. Le retour d'un serveur ne provoque donc pas nécessairement une nouvelle bascule, contrairement à la préemption VRRP du TP1. |
| `migration-threshold=2` | Après deux échecs de Nginx comptabilisés sur le même nœud, Pacemaker peut déplacer le groupe. Le premier échec est traité par un redémarrage local. |

Le groupe respecte l'ordre de déclaration demandé dans le TP. Il ne garantit pas à lui seul que le service HTTP répond avant que la VIP soit annoncée. La réplication des fichiers déposés reste également à traiter : le groupe ne synchronise pas le contenu des deux serveurs.

Les échecs expirent après 120 secondes sans nouvel échec. Lors d'un premier essai, j'ai dépassé ce délai : les deux arrêts ont été traités comme des échecs indépendants. J'ai refait les deux essais plus rapidement et observé le compteur à 2 ainsi que le déplacement vers n2.

## Mission 3.1 : Contraintes de déplacement

`pcs resource move-with-constraint oreade_web n1` crée une préférence de localisation persistante pour n1 (score INFINITY observé). Une commande ban crée une interdiction de localisation. Il faut supprimer ces contraintes après le test avec :

```bash
pcs resource clear oreade_web
pcs constraint --full
```

Sinon, les décisions futures du cluster restent influencées par la contrainte manuelle : une ressource peut être ramenée vers un nœud préféré ou empêchée de revenir sur un nœud pourtant disponible. Dans mon essai, la contrainte `cli-prefer-oreade_web` a été supprimée et aucune contrainte explicite ne subsistait.
