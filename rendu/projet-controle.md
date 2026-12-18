# Lot 4 - Contrôle de la version de l'application

WADEFAÏ Jordane

## 1. Objectif
J'ai choisi de vérifier que la version affichée par la VIP est bien la version attendue (1.1). En cas de mise à jour interrompue, une version différente peut être servie même si le service répond avec un code HTTP 200.

## 2. Configuration

| Élément | Valeur |
|---|---|
| Hôte | adm |
| Item | `oreade.vip.version` (agent Zabbix passif, caractère) |
| Collecte | En-tête HTTP X-App-Version de la VIP ; curl limité à 2 s |
| Intervalle | 30 s |
| Macro | `{$OREADE.VERSION}` = 1.1 |
| Déclencheur | OreadeTrack : version servie differente de {$OREADE.VERSION} |
| Expression | `count(/adm/oreade.vip.version,#3,"ne","{$OREADE.VERSION}")=3` |
| Récupération | `last(/adm/oreade.vip.version)="{$OREADE.VERSION}"` |
| Sévérité | Moyen |

La sévérité est moyenne : le site répond mais son contenu n'est pas celui attendu. Le déclencheur dépend de l'alerte « VIP indisponible ».

## 3. Test

Sur n1, qui porte la VIP, une version 1.2 a été déployée temporairement :

```bash
ansible-playbook site.yml --limit n1 -e oreade_app_version=1.2
ansible-playbook site.yml --limit n1
```

| Événement | Heure |
|---|---|
| Déploiement 1.2 | 03:19:13 |
| PROBLEM | 03:20:48 |
| Retour à 1.1 | 03:21:51 |
| RESOLVED | 03:22:18 |

L'alerte indique bien la version 1.2 et disparaît après le retour à 1.1. Voir captures 08 et 09 et `tp4-alerts.log`.

## 4. Limites
Pour éviter les alertes sur une mise à jour normale ou une réponse isolée, le déclencheur attend trois mesures non conformes. La dépendance sur la VIP évite une alerte supplémentaire si le site est en panne. La macro doit être mise à jour lors d'une nouvelle version validée. Ce contrôle ne voit que le nœud actif ; Ansible permet de vérifier la configuration du nœud passif.
