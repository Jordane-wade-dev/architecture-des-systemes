# Captures du TP1

**Figure 1.** n1 porte la VIP en plus de son adresse propre.

![adresses-n1](01-adresses-n1.png)

**Figure 2.** Keepalived est actif sur n2, qui porte uniquement son adresse propre.

![adresses-n2](02-adresses-n2.png)

**Figure 3.** Les deux serveurs répondent directement. Pendant le diagnostic, la VIP échoue et pointe vers une autre adresse MAC que n1.

![diagnostic-vip](03-diagnostic-vip.png)

**Figure 4.** Le serveur DHCP du réseau privé utilise la même adresse que la VIP.

![conflit-dhcp](04-conflit-dhcp.png)

**Figure 5.** Le DHCP du réseau privé est désactivé.

![dhcp-desactive](05-dhcp-desactive.png)

**Figure 6.** Depuis PowerShell, la VIP répond 200 et identifie n2.

![vip-depuis-windows](06-vip-depuis-windows.png)

**Figure 7.** Le comptage affiché pour la panne de service est de 10.

![comptage-service](07-comptage-service.png)

**Figure 8.** Le journal de la panne serveur donne 6 sondes en échec.

![comptage-serveur](08-comptage-serveur.png)

**Figure 9.** Le CSV est créé sur n1 puis lu via la VIP avec un code 200.

![export-cree-sur-n1](09-export-cree-sur-n1.png)

**Figure 10.** Depuis adm, la même URL renvoie 404 sur n2, puis 200 sur n1 avec le contenu du CSV.

![export-n2-puis-n1](10-export-n2-puis-n1.png)
