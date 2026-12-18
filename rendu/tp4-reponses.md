# TP4 - Supervision avec Zabbix

WADEFAÏ Jordane

## 1. Éléments supervisés

J'ai utilisé l'hôte adm pour vérifier le service depuis l'extérieur du cluster. Les agents de n1 et n2 permettent de suivre l'état des deux nœuds.

| Hôte | Clé Zabbix | Intervalle | Résultat attendu |
|---|---|---:|---|
| adm | `oreade.vip.http` | 10 s | 200 pour /health |
| adm | `oreade.vip.version` | 30 s | 1.1 |
| n1 et n2 | `cluster.nodes.online` | 15 s | 2 |
| n1 et n2 | `cluster.vip.local` | 15 s | 1 sur le porteur ; 0 sur l'autre |
| n1 et n2 | `agent.ping` | 30 s | 1 |

Trois déclencheurs sont configurés pour le service, la redondance et le split-brain :

- **VIP indisponible (Haut)** : deux relevés consécutifs de /health différents de 200.
- **Cluster dégradé (Moyen)** : un nœud voit moins de deux membres ou aucune donnée ne remonte depuis 60 secondes.
- **Split-brain suspecté (Désastre)** : les deux nœuds portent la VIP, ou les deux se voient seuls.

Le tableau de bord est nommé « Oreade - Exploitation ». Les notifications sont envoyées vers `/var/log/zabbix/alerts.log` par le média « Oreade - fichier » (script `notify-file.sh`) et l'action « Oreade - astreinte ».

## 2. Vérification du système d'alerte

```bash
pcs resource disable oreade_web
pcs resource enable oreade_web
```

Désactivation : 03:16:32 ; alerte PROBLEM : 03:16:48 (16 s). Réactivation : 03:17:53 ; RESOLVED : 03:17:57.

On retrouve l'alerte et sa résolution dans `tp4-alerts.log` ainsi que dans les captures 05 à 07.

## 3. Quelles sont les deux situations détectées par le déclencheur split-brain ?

- Si les deux valeurs `cluster.vip.local` sont à 1, n1 et n2 possèdent tous les deux la VIP. Deux machines répondent alors pour la même adresse.
- Si les deux valeurs `cluster.nodes.online` sont à 1, chaque nœud ne voit que lui-même. Les deux agents restent joignables mais Corosync ne communique plus entre les nœuds.

Dans les deux cas, la redondance n'est plus correctement gérée. Avec les paramètres du lab (deux nœuds, no-quorum-policy=ignore et STONITH désactivé), les ressources peuvent démarrer des deux côtés.

## 4. Pourquoi l'agent Zabbix est-il enabled et nginx disabled ?

L'agent Zabbix doit démarrer sur chaque machine, même si elle est passive : c'est systemd qui le lance au démarrage.

nginx est géré par Pacemaker. Son démarrage par systemd est désactivé pour éviter qu'il tourne indépendamment du cluster sur les deux nœuds. C'est Pacemaker qui démarre nginx sur le nœud portant la VIP.

**Preuves :** `tp4-agents.txt`, `tp4-alerts.log`, captures 01 à 09.
