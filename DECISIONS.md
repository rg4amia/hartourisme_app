# Décisions

Une ligne par décision. On n'efface pas une décision remplacée : on change son statut et on renvoie vers la nouvelle.

## Produit

| N° | Date | Décision | Raison | Contrepartie | Statut |
|---|---|---|---|---|---|
| P1 | 31/12/2026 | Acompte égal à la commission, solde réglé à l'hôte | Pas de reversement à gérer | Litiges à l'arrivée, contournement possible | Validée |
| P2 | 31/12/2026 | Paystack | Déjà intégré ; couvre Wave, Orange, MTN | Pas de Moov | Validée |
| P3 | 31/12/2026 | Commission seule, taux unique, sans abonnement | Offre plus simple pour les hôtes | Abonnements en cours à éteindre proprement | Validée |
| P4 | 31/12/2026 | Le site web reste en service, sur la même base | Continuité ; back-office existant | Toute évolution doit servir les deux | Validée |
| P5 | 31/12/2026 | Sur approbation : paiement après l'accord de l'hôte, 24 h pour répondre | Aucun remboursement en cas de refus | Dates retenues sans paiement | Validée |
| P6 | 31/12/2026 | Après l'accord, 12 h pour payer ; les 15 minutes ne s'appliquent qu'à la réservation instantanée | Le client n'est pas forcément sur son téléphone quand l'hôte accepte | Dates retenues plus longtemps | **À valider** |
| P7 | 31/12/2026 | Caution réglée directement entre client et hôte | Cohérent avec P1 | Pas d'arbitrage financier par la plateforme | **À valider** |

## Technique

| N° | Date | Décision | Raison | Statut |
|---|---|---|---|---|
| T1 | 31/12/2026 | Ajouter l'API au projet Laravel existant | Métier et back-office déjà présents | Validée |
| T2 | 31/12/2026 | Migrations additives, sauvegarde avant déploiement | Données réelles en production | Validée |
| T3 | 31/12/2026 | Contrainte d'exclusion PostgreSQL contre les doubles réservations | Reste vraie même si le code se trompe | Codée, non déployée |
| T4 | 31/12/2026 | Pièces d'identité sur disque privé, accès admin journalisé | Elles étaient publiques | Codée, non déployée |
| T5 | 31/12/2026 | GetX, limité à `presentation` et aux bindings | Demandé ; la version stable date d'environ un an, on limite donc la dépendance | Validée |
| T6 | 31/12/2026 | `Result` en `sealed class`, sans paquet | Le langage suffit | Validée |
| T7 | 31/12/2026 | Laravel 13 dans une livraison séparée, avant le 24/02/2027 | Ne pas mêler correctifs urgents et montée de version | Proposée |

## Points ouverts

| Sujet | Échéance |
|---|---|
| Fournisseur SMS pour l'OTP : comparatif et budget | Début de phase 2 |
| Avis juridique : BCEAO (encaissement d'un acompte) et ARTCI (loi 2013-450) | Avant la phase 5 |
| Logo vectoriel sans halo, pour l'icône de l'application | Phase 2 |
| Fin des abonnements en cours | Avant leur retrait |
| Moteur de lecture 360° : prototype sur un Android d'entrée de gamme | Début de phase 4 |
