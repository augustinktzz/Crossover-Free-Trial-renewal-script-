#!/bin/bash
#
# renew-crossover-trial.sh
# Renouvelle l'essai gratuit de CrossOver (macOS, Apple Silicon inclus).
#
# Principe : CrossOver calcule la durée de l'essai gratuit (14 jours) à
# partir de la clé "FirstRunDate" stockée dans les préférences
# com.codeweavers.CrossOver (~/Library/Preferences/com.codeweavers.CrossOver.plist).
# En supprimant cette clé avant le prochain lancement, CrossOver la recrée
# avec la date du jour => l'essai repart pour 14 jours.
#
# Usage :
#   ./renew-crossover-trial.sh            # renouvelle l'essai et relance CrossOver
#   ./renew-crossover-trial.sh --status   # affiche seulement l'état de l'essai
#   ./renew-crossover-trial.sh --no-relaunch  # renouvelle sans relancer l'app
#
set -u

TRIAL_DAYS=14
DOMAIN="com.codeweavers.CrossOver"
PLIST="$HOME/Library/Preferences/com.codeweavers.CrossOver.plist"

# --- Localise le bundle CrossOver -------------------------------------------
find_app() {
    for p in "$HOME/Applications/CrossOver.app" "/Applications/CrossOver.app"; do
        [ -d "$p" ] && { echo "$p"; return 0; }
    done
    return 1
}

# --- Affiche l'état courant de l'essai --------------------------------------
show_status() {
    local frd
    frd=$(defaults read "$DOMAIN" FirstRunDate 2>/dev/null)
    if [ -z "$frd" ]; then
        echo "ℹ️  Aucun 'FirstRunDate' trouvé : l'essai sera (re)compté à partir du prochain lancement."
        return 0
    fi
    echo "📅 FirstRunDate : $frd"
    # Parse "YYYY-MM-DD HH:MM:SS +0000" (UTC)
    local start_epoch now_epoch days_left
    start_epoch=$(date -j -u -f "%Y-%m-%d %H:%M:%S %z" "$frd" +%s 2>/dev/null)
    if [ -z "$start_epoch" ]; then
        echo "⚠️  Impossible de parser la date."
        return 0
    fi
    now_epoch=$(date -u +%s)
    days_left=$(( TRIAL_DAYS - ( (now_epoch - start_epoch) / 86400 ) ))
    if [ "$days_left" -gt 0 ]; then
        echo "⏳ Essai en cours : il reste environ $days_left jour(s) sur $TRIAL_DAYS."
    else
        echo "❌ Essai expiré depuis $(( -days_left )) jour(s)."
    fi
}

# --- Quitte CrossOver proprement et attend -----------------------------------
quit_crossover() {
    if ! pgrep -x "CrossOver" >/dev/null 2>&1; then
        return 0
    fi
    echo "👋 Fermeture de CrossOver..."
    osascript -e 'quit app "CrossOver"' 2>/dev/null
    for i in $(seq 1 20); do
        pgrep -x "CrossOver" >/dev/null 2>&1 || { echo "✅ CrossOver fermé."; return 0; }
        sleep 0.5
    done
    echo "⚠️  Fermeture lente, force via pkill..."
    pkill -x "CrossOver" 2>/dev/null
    sleep 1
}

main() {
    local relaunch=1
    case "${1:-}" in
        --status)      show_status; exit 0 ;;
        --no-relaunch) relaunch=0 ;;
        "")            ;;
        *)             echo "Usage: $0 [--status | --no-relaunch]"; exit 1 ;;
    esac

    local app
    app=$(find_app) || { echo "❌ CrossOver.app introuvable (vérifié ~/Applications et /Applications)."; exit 1; }
    echo "🖥️  CrossOver trouvé : $app"

    echo "--- État avant ---"
    show_status

    # 1. Sauvegarde des préférences
    if [ -f "$PLIST" ]; then
        local backup="$PLIST.bak-$(date +%Y%m%d-%H%M%S)"
        cp "$PLIST" "$backup"
        echo "💾 Sauvegarde : $backup"
    fi

    # 2. Quitte l'app (cfprefsd pourrait réécrire l'ancienne valeur sinon)
    quit_crossover

    # 3. Supprime la clé de départ de l'essai
    if defaults read "$DOMAIN" FirstRunDate >/dev/null 2>&1; then
        defaults delete "$DOMAIN" FirstRunDate
        echo "🗑️  Clé 'FirstRunDate' supprimée."
    else
        echo "ℹ️  Clé 'FirstRunDate' déjà absente."
    fi

    # 4. Relance CrossOver pour faire recréer la clé à jour
    if [ "$relaunch" -eq 1 ]; then
        echo "🚀 Relancement de CrossOver..."
        open "$app"
        sleep 3
        local new
        new=$(defaults read "$DOMAIN" FirstRunDate 2>/dev/null)
        if [ -n "$new" ]; then
            echo "--- État après ---"
            echo "📅 Nouveau FirstRunDate : $new"
            echo "✅ Essai gratuit renouvelé pour $TRIAL_DAYS jours !"
        else
            echo "⚠️  FirstRunDate pas encore recréée ; ouvre CrossOver, la clé sera remise à jour."
        fi
    else
        echo "✅ Fait. Ouvre CrossOver : l'essai repartira pour $TRIAL_DAYS jours."
    fi
}

main "$@"