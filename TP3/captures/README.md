# TP3 : Captures d'écran

**WADEFAI Jordane**

## Mission 1 : Préparation du contrôleur et inventaire

### Figure 1 : Versions installées sur adm

Ansible Core 2.14.18 et Git 2.39.5 sont installés sur le contrôleur.

![Versions Ansible et Git](01-versions.png)

### Figure 2 : Compte d'automatisation sur n1

Le compte ansible a été créé et la permission du fichier sudoers a été corrigée en 0440. La validation finale de visudo réussit.

![Validation sudoers sur n1](02-sudoers-n1.png)

### Figure 3 : Compte d'automatisation sur n2

Le même compte est configuré sur n2 et la syntaxe sudoers est validée.

![Validation sudoers sur n2](03-sudoers-n2.png)

### Figure 4 : Authentification SSH

La clé publique du contrôleur a été copiée sur les deux nœuds. Les tests de sudo sans mot de passe renvoient les noms n1 et n2.

![Tests SSH et sudo](04-ssh-sudo.png)

### Figure 5 : Inventaire et communication avec les nœuds

Les deux groupes de l'inventaire contiennent n1 et n2. Le module ping renvoie pong pour chacun et crm_node confirme leur appartenance au cluster.

![Inventaire et tests](05-inventaire.png)

## Mission 2 : Déploiement idempotent

### Figure 6 : Simulation du rôle web

La fin du diff montre l'ajout du commentaire de gestion Ansible et de l'en-tête X-App-Version sur n2. La simulation prévoit quatre modifications sur chaque nœud, sans échec ni hôte inaccessible.

![Diff et récapitulatif de simulation](06-simulation-diff.png)

### Figure 7 : Seconde exécution du playbook

Le récapitulatif indique ok=11 et changed=0 sur n1 comme sur n2. La configuration ne nécessite plus de modifications.

![Preuve d'idempotence](07-idempotence.png)

### Figure 8 : État du service en version 1.0

Pacemaker gère toujours le groupe oreade_web. La VIP renvoie l'en-tête X-App-Version: 1.0 ainsi que X-Served-By: n1.

![Service en version 1.0](08-version-1-0.png)

### Figure 9 : Version de référence

Le premier commit Git enregistre l'état du projet en version 1.0. Le contrôle syntaxique de rolling-update.yml réussit.

![Premier commit et syntaxe du playbook](09-git-reference.png)

## Mission 3 : Mise à jour progressive

### Figure 10 : Déploiement de la version 1.1

Le second nœud est remis en service, le cluster se stabilise et le contrôle de santé par la VIP réussit. Le récapitulatif final indique ok=20, changed=4, failed=0 et unreachable=0 sur les deux nœuds.

![Récapitulatif du rolling update](10-rolling-update.png)

### Figure 11 : Mesure de disponibilité

Le comptage du journal de surveillance indique 371 réponses HTTP 200, 12 sondes sans réponse et aucune erreur HTTP 5xx.

![Comptage des sondes](11-comptage-http.png)

### Figure 12 : Version 1.1 et état des membres du cluster

L'en-tête de la VIP indique 1.1. Après correction d'une erreur de guillemets dans la première commande grep, chaque nœud renvoie version 1.1. Les deux nœuds sont en ligne et aucun n'est en standby.

![Vérification finale de la version et des nœuds](12-version-1-1.png)

### Figure 13 : Historique Git et vérifications finales

Le deuxième commit enregistre la mise à jour. Aucune contrainte résiduelle n'est présente et le démarrage automatique de Nginx est désactivé sur les deux nœuds : le service reste piloté par Pacemaker.

![Vérifications finales et Git](13-verifications-finales.png)
