# TP3 : Réponses aux questions

**WADEFAI Jordane**

## Mission 2.2 : Simulation et différences de configuration

L'exécution du playbook avec `--check --diff` permet de visualiser les modifications prévues avant leur application.

Sur le nœud n2, la capture de la simulation montre notamment l'ajout du commentaire indiquant que la configuration est gérée par Ansible ainsi que l'ajout de l'en-tête HTTP :

```nginx
# Fichier gere par Ansible - toute modification locale sera ecrasee
add_header X-App-Version "1.0" always;
```

Ces modifications permettent d'identifier la version déployée et de centraliser la gestion de la configuration.

Voir la [capture 6](captures/06-simulation-diff.png). Les différences non visibles dans la capture et absentes du journal exporté ne sont pas reconstituées.

## Mission 3.3 : Mise à jour progressive

**Quelle est la différence entre `serial: 1` et `max_fail_percentage: 0` ?**

`serial: 1` impose une exécution sur un seul nœud à la fois. Cela permet de maintenir l'autre nœud disponible pendant la mise à jour.

`max_fail_percentage: 0` interrompt le déploiement dès qu'une erreur non tolérée survient, afin d'éviter de poursuivre la mise à jour sur les autres nœuds.

Ces paramètres sont complémentaires : le premier contrôle l'ordre du déploiement, tandis que le second contrôle son interruption en cas d'échec.

**Que se passerait-il sans `crm_resource --wait` ?**

Ansible pourrait poursuivre le déploiement avant que Pacemaker ait terminé le déplacement des ressources ou la stabilisation du cluster.

Cela risquerait de provoquer une interruption du service ou une modification de Nginx alors que celui-ci est encore actif.

Cette commande permet donc de synchroniser les opérations d'Ansible avec celles du cluster.
