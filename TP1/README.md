# TP1 Préparation du laboratoire OréadeTrack

Jordane Wadefai

## Résultats du TP
Les mesures donnent environ 5 s pour l’arrêt de Nginx et 3 s pour l’extinction de n1. Après la bascule, n2 répond sur la VIP et renvoie un code 404 pour l’export stocké sur n1.

- [Tests HTTP initiaux](tp1-mission1.txt) et [répartition des adresses IP](tp1-vip.txt)
- [Mesures de reprise](tp1-rto.md) et [limites observées ou déduites](tp1-limites.md)
- [Captures des essais](captures/)

## 1. Objectif

J’ai testé la disponibilité du site OréadeTrack depuis la machine `adm`. J’ai utilisé la même adresse virtuelle (VIP) avant et après chaque panne pour vérifier que `n2` pouvait prendre le relais de `n1`.

## 2. Mise en place

### 2.1 Machines

Avant l’installation, j’ai vérifié l’espace disponible sur le portable. J’ai ensuite préparé trois machines virtuelles Debian 12 dans VirtualBox. J’ai utilisé `adm` pour lancer les tests et `n1` et `n2` pour héberger le site. Le compte `oreade` m’a permis de transférer les fichiers par SSH depuis Windows.

### 2.2 Réseau

J’ai utilisé une première carte réseau en mode NAT pour accéder aux dépôts Debian et une seconde sur le réseau privé hôte pour relier Windows aux trois VM.

| Machine ou service | Adresse sur le réseau privé |
|---|---|
| adm | 192.168.56.10/24 |
| n1 | 192.168.56.11/24 |
| n2 | 192.168.56.12/24 |
| www.oreade.lab (VIP) | 192.168.56.100/24 |

### 2.3 Adressage

J’ai attribué une adresse fixe à chaque VM sur l’interface `enp0s8`. Une fois Keepalived actif, j’ai exécuté la commande suivante sur les deux serveurs pour savoir lequel portait la VIP.

```bash
ip -4 addr show enp0s8
```

Sur `n1`, j’ai relevé deux adresses, `192.168.56.11` et `192.168.56.100`. Sur `n2`, seule l’adresse `192.168.56.12` apparaissait.

### 2.4 Résolution des noms

Sur `adm`, j’ai renseigné les noms des deux serveurs et du site dans `/etc/hosts`.

```text
192.168.56.11 n1.oreade.lab n1
192.168.56.12 n2.oreade.lab n2
192.168.56.100 www.oreade.lab
```

Les commandes `ping -c 3 n1` et `ping -c 3 n2` m’ont permis de vérifier que chaque nom correspondait à la bonne adresse. Les deux serveurs ont répondu aux trois requêtes.

### 2.5 Vérifications HTTP

J’ai installé `curl` sur `adm`, puis interrogé les deux serveurs. Sur `/health`, chacun a répondu `200 OK`. L’en-tête `X-Served-By` m’a permis d’identifier le serveur qui avait traité la requête.

Lors d’un essai, les deux serveurs répondaient sur leurs adresses individuelles, mais la connexion à la VIP échouait. Depuis PowerShell, j’ai vérifié la configuration de VirtualBox et constaté que son serveur DHCP utilisait lui aussi `192.168.56.100`. J’ai désactivé le DHCP du réseau privé, puis vérifié que la VIP répondait de nouveau depuis Windows.

### 2.6 Suivi depuis adm

Depuis PowerShell, j’ai copié le script de suivi sur `adm` avec la commande suivante.

```powershell
scp .\watch-vip.sh oreade@192.168.56.10:/home/oreade/
```

Le script a interrogé la VIP environ toutes les 0,5 seconde. Chaque ligne affichait l’heure de la sonde et le code obtenu. Un code `200` indiquait que le site répondait. Le script affichait `000` lorsque curl ne recevait aucune réponse HTTP.

## 3. Mesures de bascule

Pour le premier essai, j’ai lancé le suivi sur `adm` et enregistré les résultats avec `tee`. Après plusieurs réponses `200`, j’ai arrêté Nginx sur `n1` avec `systemctl stop nginx`. Quand le service a de nouveau répondu, j’ai vérifié que l’en-tête indiquait `X-Served-By: n2`.

```bash
bash ~/watch-vip.sh | tee /tmp/tp1-bascule-service.log
```

J’ai ensuite redémarré Nginx et vérifié que `n1` avait repris la VIP. Pour le second essai, j’ai lancé un nouveau journal, puis éteint brutalement la VM `n1` depuis VirtualBox.

```bash
bash ~/watch-vip.sh | tee /tmp/tp1-bascule-serveur.log
```

J’ai relevé 10 sondes en échec lors de l’arrêt de Nginx et 6 lors de l’extinction de la VM. Avec une sonde toutes les 0,5 seconde, j’ai estimé l’interruption à environ 5 secondes dans le premier cas et 3 secondes dans le second.

Enfin, j’ai demandé le même fichier CSV avant et après la bascule. Sur `n2`, le site répondait, mais le fichier renvoyait une erreur `404`. Lorsque `n1` a repris la VIP, la même URL a renvoyé `200 OK` et le contenu du CSV. J’ai ainsi vérifié que la bascule maintenait l’accès au site sans répliquer le fichier déposé sur `n1`.
