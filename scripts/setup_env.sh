#!/bin/bash

set -euo pipefail

# Run from the project root so uv finds pyproject.toml wherever the script is called from.
PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

install_uv() {
    case "$(uname -s)" in
        Linux*|Darwin*)
            if command -v curl &> /dev/null; then
                curl -LsSf https://astral.sh/uv/install.sh | sh
            elif command -v wget &> /dev/null; then
                wget -qO- https://astral.sh/uv/install.sh | sh
            else
                echo "❌ Neither curl nor wget is installed; install one and re-run."
                exit 1
            fi
            ;;
        MINGW*|MSYS*|CYGWIN*)
            powershell -NoProfile -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
            ;;
        *)
            echo "❌ Unsupported OS: $(uname -s)."
            echo "   Install uv manually: https://docs.astral.sh/uv/getting-started/installation/"
            exit 1
            ;;
    esac

    # The installer puts uv in ~/.local/bin, which this shell may not have on PATH yet.
    export PATH="$HOME/.local/bin:$PATH"

    if ! command -v uv &> /dev/null; then
        echo "❌ uv was installed but is not on PATH; open a new terminal and re-run."
        exit 1
    fi
}

echo "🔍 Checking for uv..."
if command -v uv &> /dev/null; then
    echo "  ✓ uv already installed ($(uv --version))"
else
    echo "📦 uv not found; installing..."
    install_uv
    echo "✅ Installed $(uv --version)"
fi

echo "🚀 Installing Python and dependencies from pyproject.toml..."
if [ -f uv.lock ]; then
    uv sync --locked
else
    echo "  ℹ️  No uv.lock yet; creating it."
    uv sync
fi
echo "✅ Environment ready in .venv (use 'uv run <cmd>' or activate .venv)."

echo "🔌 Installing VS Code extensions..."
bash "$PROJECT_ROOT/scripts/install_extensions.sh" || echo "⚠️  Extension install failed; continue and install them from the VS Code UI."

echo "🤖 Installing Claude Code CLI..."
if command -v claude &> /dev/null; then
    echo "  ✓ Claude Code already installed"
else
    curl -fsSL https://claude.ai/install.sh | bash \
        || echo "⚠️  Claude Code install failed; install it manually."
fi

echo "🧩 Installing the ai-project Claude plugin..."
export PATH="$HOME/.local/bin:$PATH"
if command -v claude &> /dev/null; then
    claude plugin marketplace add lydra4/ai-project-claude-plugin \
        || echo "  ℹ️  Marketplace already added or unreachable."
    claude plugin install ai-project@lydra4-plugins --scope project \
        || echo "⚠️  Plugin install failed; run: claude plugin install ai-project@lydra4-plugins --scope project"
else
    echo "⚠️  Claude Code not found; open a new terminal and re-run make setup."
fi

echo "🛠️ Setting up pre-commit..."
uv run pre-commit install
echo "✅ Pre-commit setup completed."

if uv run pre-commit run --all-files; then
    echo "✅ Pre-commit checks passed."
else
    echo "⚠️ Pre-commit checks failed; review the output above."
fi

echo "🧹 Cleaning uv..."
uv cache prune
echo "✨ Cleanup done."
