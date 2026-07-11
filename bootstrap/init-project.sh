#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Uso: init-project.sh <caminho-do-projeto> [nome-do-servico]"
  echo "  O projeto deve ser irmao de LoopEngineer/ na mesma pasta-raiz"
  exit 1
fi

PROJECT_DIR="$(cd "$1" && pwd)"
SERVICE_NAME="${2:-$(basename "$PROJECT_DIR")}"
WORKSPACE_ROOT="$(dirname "$PROJECT_DIR")"
CLAUDE_ROOT="$WORKSPACE_ROOT/.claude"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOOP_ENGINEER_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ ! -d "$WORKSPACE_ROOT/LoopEngineer" ] && [ "$LOOP_ENGINEER_ROOT" != "$WORKSPACE_ROOT/LoopEngineer" ]; then
  echo "Aviso: LoopEngineer/ nao encontrado como irmao em $WORKSPACE_ROOT"
fi

TEMPLATE_DIR="$LOOP_ENGINEER_ROOT/templates"
CURSOR_DIR="$PROJECT_DIR/.cursor"
DATE="$(date +%Y-%m-%d)"

if [ ! -d "$CLAUDE_ROOT" ]; then
  echo ".claude/ nao encontrado. Executando init-claude-root.sh..."
  "$SCRIPT_DIR/init-claude-root.sh" "$WORKSPACE_ROOT"
fi

mkdir -p "$CURSOR_DIR/tasks"

copy_template() {
  local src="$1"
  local dest="$2"
  sed -e "s|{{SERVICE_NAME}}|$SERVICE_NAME|g" \
      -e "s|{{DATE}}|$DATE|g" \
      -e "s|{{STACK}}|a definir|g" \
      -e "s|{{RESPONSIBILITY}}|a definir|g" \
      -e "s|{{DESCRIPTION}}|a definir|g" \
      -e "s|{{DIRECTORY_TREE}}|.|g" \
      "$src" > "$dest"
}

copy_template "$TEMPLATE_DIR/project-index.md"        "$CURSOR_DIR/index.md"
copy_template "$TEMPLATE_DIR/project-identity.md"     "$CURSOR_DIR/project.md"
copy_template "$TEMPLATE_DIR/project-architecture.md" "$CURSOR_DIR/architecture.md"
copy_template "$TEMPLATE_DIR/project-integrations.md" "$CURSOR_DIR/integrations.md"
copy_template "$TEMPLATE_DIR/project-environment.md"    "$CURSOR_DIR/environment.md"
copy_template "$TEMPLATE_DIR/project-development.md"  "$CURSOR_DIR/development.md"
copy_template "$TEMPLATE_DIR/project-conventions.md"  "$CURSOR_DIR/conventions.md"
copy_template "$TEMPLATE_DIR/project-loop-engineer-config.json" "$CURSOR_DIR/loop-engineer.json"
copy_template "$TEMPLATE_DIR/project-AGENTS.md"       "$PROJECT_DIR/AGENTS.md"

touch "$CURSOR_DIR/tasks/.gitkeep"

if [ ! -e "$CURSOR_DIR/skills" ]; then
  ln -sf "$CLAUDE_ROOT/skills" "$CURSOR_DIR/skills"
fi
if [ ! -e "$CURSOR_DIR/rules" ]; then
  ln -sf "$CLAUDE_ROOT/rules" "$CURSOR_DIR/rules"
fi

echo ".cursor/ criado em $CURSOR_DIR"
echo "  ../.claude/ -> $CLAUDE_ROOT"
echo "  projectRef: ../$SERVICE_NAME"
echo "Proximo passo: invocar skill project-knowledge"
