# NOTES

## Objectif
Script pour renouveler l'essai gratuit de CrossOver (14 jours) sur ce Mac (Apple Silicon, macOS).

## Décisions prises et pourquoi
- **Mécanisme trouvé par inspection** : CrossOver 26.3 (build 26.3.0.39832, version Python-based) calcule l'essai gratuit à partir de la clé `FirstRunDate` (type CFDate) dans les préférences `com.codeweavers.CrossOver` → `~/Library/Preferences/com.codeweavers.CrossOver.plist`. Vérifié via `strings` du binaire (`processFirstRun:`, `demoCheck`, messages "time limited trial") et `plutil -p`.
- **Reset = supprimer la clé `FirstRunDate`** avant relancement : CrossOver la recrée avec la date du jour ⇒ essai de 14 jours renouvelé. Approche la plus propre (pas de falsification de la date système, pas d'édition binaire du plist).
- L'app doit être **fermée avant** la suppression (cfprefsd peut réécrire l'ancienne valeur à la sortie).
- Sauvegarde automatique du plist avant modification (`.bak-YYYYMMDD-HHMMSS` à côté du plist).

## Fichiers modifiés / créés
- `/Users/elliottaquarone/Documents/untitled folder/renew-crossover-trial.sh` — script (modes : défaut = reset+relaunch, `--status`, `--no-relaunch`).
- Sauvegarde plist : `~/Library/Preferences/com.codeweavers.CrossOver.plist.bak-20261225-041627`.

## État / vérification
- Exécuté avec succès le 25/12/2026 : ancien FirstRunDate `2026-12-23` → nouveau `2026-12-25 03:16:28 +0000`. Essai renouvelé jusqu'au ~08/01/2027.
- `--status` vérifié : affiche les jours restants correctement.

## Bugs connus / limites
- Si CrossOver est mis à jour ou si CodeWeavers change le stockage de l'essai dans une future version, le mécanisme pourrait évoluer.
- L'app est installée 2 fois (Downloads + ~/Applications) et tourne en translocation (quarantaine) — sans impact sur le script, mais déplacer l'app dans /Applications supprimerait la translocation.

## Prochaine étape
- Utiliter le script tous les ~13 jours (`./renew-crossover-trial.sh`) ou planifier un launchd si l'utilisateur le souhaite.