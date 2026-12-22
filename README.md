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



<<<<<<< HEAD
=======
### Grafana : vue d'ensemble
>>>>>>> 2eba401 (Ajout des captures et des exports Grafana)

Alertes Suricata par sévérité, total des alertes, alertes Wazuh de niveau 7 ou plus et activité dans le temps. Le premier indicateur Wazuh (195) était gonflé par les installations de paquets (règles dpkg 2902 et 2904). Après exclusion, il tombe à 40 et reflète les vrais événements de sécurité.

![Vue d'ensemble avant correction](docs/captures/01-grafana-vue-ensemble-avant.png)
![Vue d'ensemble après correction](docs/captures/02-grafana-vue-ensemble-apres.png)

### Grafana : tableau NIDS

![Tableau NIDS](docs/captures/03-grafana-nids.png)

### Splunk

[Décris ici la capture 04, par exemple : recherches enregistrées ou alertes déclenchées.]

![[Légende 04]](docs/captures/04-splunk-recherches.png)

### Scénarios d'attaque

Alertes visibles dans Splunk après les scénarios de test.

![Scénario 1 : scan réseau détecté par Suricata et Zeek](docs/captures/05-scenario-a.png)

![Scénario 2 : force brute SSH détectée par Wazuh](docs/captures/06-scenario-b.png)

![Scénario 3 : attaque web détectée par Suricata](docs/captures/07-scenario-c.png)


\## Contexte



Projet réalisé dans le cadre d'une formation en 3ᵉ année informatique, portant sur la mise en place d'un SOC complet : collecte, détection, corrélation et visualisation, avec une phase de test par scénarios d'attaque contrôlés pour valider la chaîne de bout en bout.

