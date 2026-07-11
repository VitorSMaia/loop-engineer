#!/usr/bin/env bash
set -euo pipefail

# Cria ../.claude/ na pasta-raiz (mesma pasta onde ficam LoopEngineer e os projetos).
# Uso: init-claude-root.sh [pasta-raiz]
#      Se omitido, usa o pai de LoopEngineer/

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOOP_ENGINEER_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ -n "${1:-}" ]; then
  WORKSPACE_ROOT="$(cd "$1" && pwd)"
else
  WORKSPACE_ROOT="$(dirname "$LOOP_ENGINEER_ROOT")"
fi

CLAUDE_ROOT="$WORKSPACE_ROOT/.claude"
TEMPLATE_DIR="$LOOP_ENGINEER_ROOT/templates"

mkdir -p "$CLAUDE_ROOT/rules"

copy_template() {
  local src="$1"
  local dest="$2"
  cp "$src" "$dest"
}

copy_template "$TEMPLATE_DIR/code-claude-loop-engineer-rule.mdc" "$CLAUDE_ROOT/rules/loop-engineer.mdc"
copy_template "$TEMPLATE_DIR/code-claude-loop-engineer-config.json" "$CLAUDE_ROOT/loop-engineer.json"

if [ ! -e "$CLAUDE_ROOT/skills" ]; then
  ln -sf "$LOOP_ENGINEER_ROOT/skills" "$CLAUDE_ROOT/skills"
fi

echo ".claude/ criado em $CLAUDE_ROOT"
echo "  skills -> $LOOP_ENGINEER_ROOT/skills"
echo "  Pasta-raiz: $WORKSPACE_ROOT (LoopEngineer + projetos sao irmaos aqui)"
echo "Proximo passo: init-project.sh em cada microserviço"
