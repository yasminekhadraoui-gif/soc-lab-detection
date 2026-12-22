\# SOC Lab — Détection d'intrusion avec Suricata, Zeek, Wazuh, Splunk et Grafana



Laboratoire de détection et réponse (SOC) construit sur une maquette réseau virtualisée, combinant un IDS réseau (NIDS), un agent HIDS, un SIEM pour la corrélation d'alertes et un tableau de bord de supervision.



\## Architecture



```

┌─────────────┐      ┌──────────────┐      ┌────────────────┐

│    Kali     │ ───▶ │ Serveur-cible │ ───▶ │  Sonde-NIDS     │

│ (attaquant) │      │ (Apache/DVWA, │      │ (Suricata,      │

└─────────────┘      │  agent Wazuh) │      │  Zeek)          │

&#x20;                     └──────┬────────┘      └────────┬────────┘

&#x20;                            │                         │

&#x20;                            ▼                         ▼

&#x20;                     ┌─────────────────────────────────────┐

&#x20;                     │        Splunk (SIEM / corrélation)    │

&#x20;                     └──────────────┬────────────────────────┘

&#x20;                                    ▼

&#x20;                     ┌─────────────────────────────────────┐

&#x20;                     │   Wazuh-Grafana (manager + dashboards)│

&#x20;                     └─────────────────────────────────────┘

```



5 machines virtuelles, réseau d'attaque isolé (`192.168.10.0/24`) séparé du réseau de gestion (`192.168.20.0/24`), NAT coupé pendant les tests pour isoler le labo de l'extérieur.



\## Stack technique



\- \*\*NIDS\*\* : Suricata (règles locales + Emerging Threats Open) et Zeek (scripts de détection personnalisés, notices)

\- \*\*HIDS\*\* : Wazuh (FIM, SCA, règles locales custom sur les comptes et les webshells)

\- \*\*SIEM\*\* : Splunk (collecte via forwarders, recherches sauvegardées de corrélation)

\- \*\*Visualisation\*\* : Grafana (tableaux de bord vue d'ensemble, NIDS, HIDS)

\- \*\*Cible vulnérable\*\* : DVWA (Damn Vulnerable Web Application) sur Apache



\## Points forts du projet



\- \*\*Règles de détection personnalisées\*\* : au-delà des règles génériques, des règles locales Wazuh (ex. détection de création de compte suspecte, détection de webshell déposé dans `/var/www`) et une règle de corrélation Splunk combinant un scan réseau suivi d'une attaque par force brute dans une fenêtre de temps courte.

\- \*\*Scénarios d'attaque reproductibles\*\* : reconnaissance (Nmap), force brute SSH (Hydra), exploitation web (Nikto, sqlmap/injection SQL), persistance (création de compte, dépôt de webshell) — chacun avec ses alertes attendues documentées.

\- \*\*Mesure de l'efficacité d'une correction\*\* : un test initial a révélé un défaut de limitation (throttling) des alertes de corrélation (6 et 5 déclenchements pour une seule attaque) ; après correction de la configuration, le même scénario ne déclenche plus qu'une seule alerte par attaque — amélioration mesurée et documentée.

\- \*\*Diagnostic d'incident réel\*\* : au cours des tests, une rotation de logs mal gérée par Apache a empêché la remontée des alertes web vers Wazuh pendant plusieurs heures. Le problème a été diagnostiqué méthodiquement (vérification de la configuration, test isolé avec `wazuh-logtest`, comparaison des fichiers de logs) puis corrigé, démontrant une capacité de dépannage d'infrastructure en conditions réelles, pas seulement de configuration initiale.



\## Structure du dépôt



```

suricata/   configuration et règles locales (suricata.yaml, local.rules)

zeek/       configuration des nœuds et script de détection personnalisé (SOCScan)

wazuh/      configuration de l'agent (FIM, SCA) et règles locales (comptes, webshells)

splunk/     recherches sauvegardées de corrélation (R01-R10, A01-A05), configuration des forwarders

grafana/    exports JSON des tableaux de bord (vue d'ensemble, NIDS, HIDS)

systemd/    service de capture réseau en mode PROMISC

docs/       documentation complémentaire

```



\## Captures d'écran



\_À ajouter : un export du tableau de bord Grafana « Vue d'ensemble », et une capture d'une recherche Splunk montrant une alerte de corrélation déclenchée.\_



\## Contexte



Projet réalisé dans le cadre d'une formation en 3ᵉ année informatique, portant sur la mise en place d'un SOC complet : collecte, détection, corrélation et visualisation, avec une phase de test par scénarios d'attaque contrôlés pour valider la chaîne de bout en bout.

