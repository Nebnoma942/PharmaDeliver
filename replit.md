# PharmaDeliver

Plateforme de livraison de médicaments à domicile au Burkina Faso (lancement à Ouagadougou). Les clients commandent des médicaments, un livreur les achète physiquement en pharmacie et les livre à domicile.

## Run & Operate

- `pnpm --filter @workspace/api-server run dev` — run the API server (port 5000)
- `pnpm run typecheck` — full typecheck across all packages
- `pnpm run build` — typecheck + build all packages
- `pnpm --filter @workspace/api-spec run codegen` — regenerate API hooks and Zod schemas from the OpenAPI spec
- `pnpm --filter @workspace/db run push` — push DB schema changes (dev only)
- Required env: `DATABASE_URL` — Postgres connection string

## Stack

- pnpm workspaces, Node.js 24, TypeScript 5.9
- API: Express 5
- DB: PostgreSQL + Drizzle ORM
- Validation: Zod (`zod/v4`), `drizzle-zod`
- API codegen: Orval (from OpenAPI spec)
- Build: esbuild (CJS bundle)
- Paiement : LigdiCash (collecte + payout vers Mobile Money burkinabé)
- SMS OTP : Twilio (architecture modulaire pour migration vers opérateur local en phase 2)
- Temps réel / GPS : Socket.IO — fallback automatique HTTP polling toutes les 30s si mauvais réseau

## Where things live

- `artifacts/api-server/` — Backend Express API
- `lib/db/` — Schéma Drizzle + migrations PostgreSQL
- `lib/api-spec/` — Spec OpenAPI + hooks générés (Orval)

## Architecture decisions

- **Backend custom Express 5 + Drizzle** (pas NestJS) — compatible avec le workspace Replit actuel.
- **Séquestre LigdiCash** — le client paie l'intégralité (médicaments + livraison) au moment de la commande. Le payout vers la pharmacie est déclenché immédiatement après validation de chaque produit au comptoir.
- **Frais de livraison sanctuarisés** — jamais remboursés au client, quel que soit le scénario (protection économique du livreur).
- **Routage multi-pharmacies par le même livreur** — en cas de rupture partielle, l'algo cherche une Pharmacie B dans un rayon de **5 km** (paramètre admin configurable). Même livreur obligatoire.
- **Attribution de mission simultanée** — si 2 livreurs acceptent la même mission au même instant, attribution aléatoire (logique de lock backend).
- **Ordonnance** — les médicaments nécessitant une ordonnance déclenchent un upload photo obligatoire par le client avant validation du panier.

## Product

### Interfaces
1. **App Client** (React Native / Expo) — recherche médicaments, commande, suivi GPS temps réel, confirmation OTP + checklist
2. **App Livreur** (React Native / Expo) — inscription 5 étapes, missions, checklist comptoir, gains
3. **Dashboard Admin** (React web) — KPIs, gestion commandes/livreurs/pharmacies, paiements hebdomadaires

### Flux métier clé
Client paie → séquestre LigdiCash → livreur assigné → vérification produit par produit au comptoir → payout pharmacie → livraison → double confirmation (checklist + OTP) → commission livreur (60% frais livraison)

### Statuts commande
`EN_ATTENTE` → `CONFIRMEE` → `EN_ROUTE_PHARMACIE` → `MEDICAMENTS_RECUPERES` → `EN_ROUTE_CLIENT` → `LIVRE`  
(+ `ANNULE` possible avant `MEDICAMENTS_RECUPERES` | `ANNULE_LOGISTIQUE` si rupture totale)

## User preferences

- Langue de communication : Français
- Backend : Express 5 + Drizzle ORM (pas NestJS)
- Paiement : LigdiCash (pas CinetPay)
- Distance max Pharmacie B de secours : 5 km
- Attribution mission simultanée : aléatoire
- Médicaments sur ordonnance : upload photo de l'ordonnance obligatoire

## Gotchas

- Ne jamais rembourser les frais de livraison, même en cas de rupture totale de stock.
- Le bouton de confirmation livraison reste désactivé tant que tous les produits ne sont pas cochés ET que le code OTP n'est pas validé.
- Le payout LigdiCash vers la pharmacie est déclenché produit par produit (pas en fin de commande).
- Architecture SMS modulaire : `SmsService` avec provider swappable (Twilio en phase 1, opérateur local en phase 2).
- Vérifier que la Pharmacie B de secours est bien **ouverte** au moment exact de la réaffectation (croiser horaires + dates_garde).

## Pointers

- See the `pnpm-workspace` skill for workspace structure, TypeScript setup, and package details
- Brief technique complet : `attached_assets/debtifing_technique_1781786848577.docx`
