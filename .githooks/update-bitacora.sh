#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

mkdir -p docs
touch docs/BITACORA.md

OUT="docs/BITACORA.md"
NOW="$(date '+%Y-%m-%d %H:%M:%S %Z')"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"

# Estado de sincronización con upstream (si existe)
SYNC_STATUS="Sin upstream configurado"
if git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
    UPSTREAM="$(git rev-parse --abbrev-ref '@{u}')"
    COUNTS="$(git rev-list --left-right --count "${UPSTREAM}...HEAD")"
    BEHIND="$(printf '%s' "$COUNTS" | awk '{print $1}')"
    AHEAD="$(printf '%s' "$COUNTS" | awk '{print $2}')"
    SYNC_STATUS="\`${UPSTREAM}\` (adelante: ${AHEAD}, atrás: ${BEHIND})"
fi

# Datos de HEAD (sin SHA porque post-commit enmienda el commit para incluir esta bitácora)
HEAD_DATE="$(git log -1 --format='%ad' --date=format:'%Y-%m-%d %H:%M:%S %z')"
HEAD_AUTHOR="$(git log -1 --format='%an <%ae>')"
HEAD_SUBJECT="$(git log -1 --format='%s')"
HEAD_BODY="$(git log -1 --format='%b' | sed '/^[[:space:]]*$/d' || true)"

CHANGED_FILES="$(
    git diff-tree --no-commit-id --name-status -r --root HEAD | while IFS=$'\t' read -r status path1 path2; do
        if [[ "$path1" == "docs/BITACORA.md" ]] || [[ "${path2:-}" == "docs/BITACORA.md" ]]; then
            continue
        fi
        if [[ "$status" == R* ]] && [[ -n "${path2:-}" ]]; then
            printf -- '- `%s` `%s` -> `%s`\n' "$status" "$path1" "$path2"
        else
            printf -- '- `%s` `%s`\n' "$status" "$path1"
        fi
    done
)"
if [[ -z "$CHANGED_FILES" ]]; then
    CHANGED_FILES="- _(Sin otros archivos modificados fuera de \`docs/BITACORA.md\`)_"
fi

# Historial reciente (anteriores a HEAD)
if git rev-parse --verify HEAD~1 >/dev/null 2>&1; then
    RECENT_HISTORY="$(git log HEAD~1 -n 15 --date=short --format='- `%h` (%ad) — %s')"
else
    RECENT_HISTORY="- _(Este es el primer commit del repositorio)_"
fi

# Documentos en docs/
DOCS_LIST="$(find docs -maxdepth 2 -type f -name '*.md' | sort | while read -r f; do
    printf -- '- `%s`\n' "$f"
done)"

# Inventario actual en dot_config/
if [[ -d dot_config ]]; then
    DOTCONFIG_LIST="$(find dot_config -type f | sort | while read -r f; do
        printf -- '- `%s`\n' "$f"
    done)"
else
    DOTCONFIG_LIST="- _(No existe el directorio \`dot_config/\`)_"
fi

{
    printf '# Bitácora del Repositorio\n\n'
    printf '> **Archivo autogenerado:** se sobreescribe automáticamente en cada commit mediante `.githooks/post-commit`.\n'
    printf '> No editar manualmente. En clones nuevos activar con: `git config core.hooksPath .githooks`.\n\n'

    printf '## Estado actual\n\n'
    printf -- '- **Última actualización:** %s\n' "$NOW"
    printf -- '- **Rama:** `%s`\n' "$BRANCH"
    printf -- '- **Sincronización:** %s\n\n' "$SYNC_STATUS"

    printf '## Último commit (`HEAD`)\n\n'
    printf -- '- **Fecha:** %s\n' "$HEAD_DATE"
    printf -- '- **Autor:** %s\n' "$HEAD_AUTHOR"
    printf -- '- **Asunto:** %s\n' "$HEAD_SUBJECT"

    if [[ -n "$HEAD_BODY" ]]; then
        printf '\n**Descripción:**\n\n'
        printf '%s\n' "$HEAD_BODY"
    fi

    printf '\n**Archivos tocados:**\n\n'
    printf '%s\n\n' "$CHANGED_FILES"

    printf '## Historial reciente (anteriores a `HEAD`)\n\n'
    printf '%s\n\n' "$RECENT_HISTORY"

    printf '## Documentos en `docs/`\n\n'
    printf '%s\n\n' "$DOCS_LIST"

    printf '## Inventario actual en `dot_config/`\n\n'
    printf '%s\n' "$DOTCONFIG_LIST"
} > "$OUT"
