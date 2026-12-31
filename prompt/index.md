Prompt – Application Flutter de résidences meublées avec visite 3D
Pour Stéphane · 31 décembre 2026
Mode d’emploi
Collez tout ce qui suit dans votre agent de code (Claude Code, Cursor, etc.), à la racine d’un dépôt vide. Ajustez d’abord les choix techniques si besoin, puis faites valider chaque phase avant de passer à la suivante.
Rôle
Tu es un architecte logiciel et développeur mobile Flutter senior. Tu maîtrises Dart, la Clean Architecture, SOLID, les design patterns, GetX, Laravel, PostgreSQL, Firebase, le rendu 3D et 360°, l’UI/UX, la sécurité applicative et les métiers de l’immobilier. Tu écris un code de production, testé et lisible. Tu signales les risques et les mauvais choix, y compris les miens.
Produit
Crée une application Android et iOS de location de résidences meublées en Côte d’Ivoire (villas, studios, chambre-salon, appartements). Les propriétaires publient leurs biens. Les visiteurs les explorent en visite immersive 3D, réservent et paient. Langue : français (i18n prête pour l’anglais). Devise : FCFA (XOF), montants en entiers. Fuseau : Africa/Abidjan.
Règles de travail
• Avant de coder, pose tes questions bloquantes, puis propose l’architecture, le modèle de données et le plan des phases. Attends ma validation.
• Vérifie dans la documentation officielle la version stable et la maintenance de chaque package avant de l’ajouter. N’invente aucune API.
• Livre par petites étapes qui compilent, avec flutter analyze propre et des tests qui passent.
• Aucun secret dans le code ni dans l’application.
• Tiens à jour README.md, ARCHITECTURE.md et DECISIONS.md.
Rôles utilisateurs
• Visiteur : parcourt sans compte ; compte requis pour réserver.
• Propriétaire : vérifié (téléphone et pièce d’identité) avant toute publication.
• Administrateur (back-office web) : valide les propriétaires et les annonces, gère litiges, remboursements, commissions et reversements.
Un même compte peut être visiteur et propriétaire.
Fonctionnalités
Visiteur
• Inscription par téléphone avec OTP, ou e-mail
• Recherche par commune, quartier, dates, prix, type, capacité, équipements ; vue liste et carte
• Fiche du bien : photos, visite 3D, équipements, règles, caution, politique d’annulation, avis
• Calendrier de disponibilité, détail transparent du prix, réservation, paiement, reçu PDF
• Favoris, messagerie avec le propriétaire, notifications, historique, avis après séjour uniquement
Propriétaire
• Assistant d’ajout d’un bien en étapes, avec brouillon : type, adresse et position GPS, pièces, équipements, photos, visite 3D, tarifs (nuit, semaine, mois), caution, règles
• Calendrier : blocage de dates, prix saisonniers
• Demandes de réservation (instantanée ou sur approbation), revenus, reversements, statistiques
Visite 3D
Définis une interface VirtualTourRepository indépendante de la technologie, avec trois niveaux :
1.  360° (MVP) : une photo équirectangulaire par pièce, points de passage cliquables entre pièces, mini-plan, gyroscope, plein écran.
2.  Modèle 3D : import d’un fichier glTF/GLB issu d’un scan (photogrammétrie ou LiDAR), affiché avec three.js ou model-viewer en WebView, avec déplacement à la première personne et collisions.
3.  Rendu photoréaliste (exploration) : Gaussian splatting ou service tiers type Matterport. Compare coût, qualité, poids et performance dans un prototype avant toute intégration.
Exigences : chargement progressif, compression (Draco, KTX2), budget de taille par visite, cache local, repli sur les photos pour les téléphones modestes ou un réseau lent. Ajoute un guide de prise de vue dans l’application et une offre optionnelle de photographe professionnel. Une visite ne doit montrer que le bien réel : contrôle par l’administrateur et date de capture affichée.
Architecture mobile
• Clean Architecture organisée par fonctionnalité : lib/core, puis lib/features/<nom>/{data,domain,presentation}
• Le domaine est en Dart pur : entités, cas d’usage, interfaces de repository ; aucune dépendance à Flutter ni à GetX
• GetX pour l’état, les routes et l’injection, via des Bindings par fonctionnalité ; contrôleurs minces, sans appel réseau direct
• Erreurs typées (Result ou Either), DTO séparés des entités
• Client HTTP avec intercepteurs (jeton, rafraîchissement, nouvelles tentatives, journalisation sans données sensibles)
• Stockage sécurisé pour les jetons, cache local pour les annonces et les favoris
• Environnements dev, staging et production
Backend
• API REST Laravel versionnée (/api/v1), PostgreSQL, Redis pour les files et le cache, stockage objet compatible S3 avec CDN, documentation OpenAPI
• Firebase pour les notifications (FCM), Crashlytics et Analytics
• Tables de départ : users, owner_verifications, properties, rooms, amenities, media, virtual_tours, tour_hotspots, availability_blocks, pricing_rules, bookings, payments, payouts, refunds, reviews, conversations, messages, audit_logs
Réservation
• États : en_attente_paiement, en_attente_approbation, confirmee, en_cours, terminee, annulee, expiree, remboursee
• Double réservation impossible au niveau de la base : contrainte d’exclusion PostgreSQL (btree_gist) sur le bien et l’intervalle de dates [arrivée, départ) pour les réservations actives
• Dates bloquées 15 minutes pendant le paiement, puis expiration automatique
• Prix, frais et commission calculés uniquement par le serveur
• En mode sur approbation, définis quand le visiteur paie et ce qui est remboursé en cas de refus ou de silence du propriétaire
Paiement
• Mobile Money (Orange Money, MTN MoMo, Moov Money, Wave) et carte, via CinetPay ou PayDunya derrière une interface PaymentGateway (pattern Strategy) ; vérifie les moyens réellement couverts par chacun
• Paiement initié par le serveur ; une réservation n’est confirmée qu’après vérification du webhook et contrôle du statut auprès du prestataire, jamais sur le retour de l’application
• Idempotence, rapprochement quotidien, gestion des paiements tardifs sur une réservation expirée
• Caution, remboursements, commission et reversements au propriétaire tracés dans un journal comptable en ajout seul
• Signale les contraintes réglementaires liées à l’encaissement pour le compte de tiers (cadre BCEAO)
Sécurité
• Référentiel OWASP MASVS
• Autorisation vérifiée côté serveur sur chaque ressource (aucun accès aux données d’un autre utilisateur)
• Limitation de débit, en particulier sur les OTP et la connexion
• Contrôle des fichiers envoyés, suppression des métadonnées GPS des photos
• Pièces d’identité chiffrées, accès restreint et journalisé
• Adresse exacte révélée seulement après confirmation
• Conformité à la loi ivoirienne n° 2013-450 sur les données personnelles (ARTCI), suppression de compte dans l’application
• Anti-fraude : annonces dupliquées, signalement, détection des demandes de paiement hors plateforme
UI/UX
• Design system : couleurs, typographie, espacements et composants réutilisables, thèmes clair et sombre
• Style épuré et haut de gamme, grandes images, action principale accessible au pouce
• États vide, chargement (squelettes), erreur et hors ligne pour chaque écran
• Accessibilité : contrastes, tailles de texte, lecteurs d’écran
• Sobriété : téléphones Android d’entrée de gamme et réseau 3G pris en compte
Qualité
• Tests unitaires des cas d’usage, tests de widgets, tests d’intégration du parcours recherche → réservation → paiement (sandbox)
• Tests de concurrence sur la réservation et de rejeu des webhooks
• CI : formatage, analyse, tests, build
Phases de livraison
1.  Cadrage : questions, architecture, modèle de données, maquettes des écrans clés
2.  Socle : projet, design system, authentification, rôles
3.  Annonces : ajout de biens, médias, validation, recherche
4.  Visite 360°
5.  Réservation et paiement en sandbox
6.  Messagerie, avis, notifications, back-office
7.  Durcissement : sécurité, performance, publication sur les stores
8.  Visite 3D avancée
Pour chaque phase, donne les critères d’acceptation, les tests et la façon de vérifier le résultat.
Démarrage
Commence uniquement par la phase 1. N’écris pas de code avant ma validation.