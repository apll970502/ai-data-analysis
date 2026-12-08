#!/usr/bin/env bash
# 새 Mac에서 이 프로젝트 개발 환경을 한 번에 세팅하는 스크립트
# 사용: 프로젝트 폴더에서  ./setup/setup.sh
# 여러 번 실행해도 안전합니다 (이미 된 단계는 건너뜀).
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SETUP_DIR="$PROJECT_DIR/setup"
VSCODE_USER_DIR="$HOME/Library/Application Support/Code/User"
PYTHON_VERSION="3.14"
KERNEL_NAME="ai-data-analysis"

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$1"; }
ok()   { printf '    \033[32m✓ %s\033[0m\n' "$1"; }

# 1. Xcode Command Line Tools ─────────────────────────────
step "Xcode Command Line Tools"
if xcode-select -p >/dev/null 2>&1; then
  ok "이미 설치됨"
else
  xcode-select --install || true
  echo "    설치 창에서 '설치'를 누르고, 끝나면 이 스크립트를 다시 실행하세요."
  exit 1
fi

# 2. Homebrew ─────────────────────────────────────────────
step "Homebrew"
if ! command -v brew >/dev/null 2>&1 && [ ! -x /opt/homebrew/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
if ! grep -q 'brew shellenv' "$HOME/.zprofile" 2>/dev/null; then
  echo 'eval "$(/opt/homebrew/bin/brew shellenv zsh)"' >> "$HOME/.zprofile"
fi
ok "$(brew --version | head -1)"

# 3. Brewfile (CLI 도구, VS Code, 폰트) ──────────────────
step "Homebrew 패키지 설치 (Brewfile)"
# VS Code 확장은 'code' 명령이 생긴 뒤 설치되도록 두 번 실행
brew bundle --file="$SETUP_DIR/Brewfile" || brew bundle --file="$SETUP_DIR/Brewfile"
ok "Brewfile 완료"

# 4. VS Code 설정 ─────────────────────────────────────────
step "VS Code 사용자 설정"
mkdir -p "$VSCODE_USER_DIR"
target="$VSCODE_USER_DIR/settings.json"
if [ -f "$target" ] && ! cmp -s "$target" "$SETUP_DIR/vscode/user-settings.json"; then
  cp "$target" "$target.backup.$(date +%Y%m%d%H%M%S)"
  ok "기존 설정 백업함"
fi
cp "$SETUP_DIR/vscode/user-settings.json" "$target"
ok "사용자 설정 적용"

mkdir -p "$PROJECT_DIR/.vscode"
cp "$SETUP_DIR/vscode/workspace/"*.json "$PROJECT_DIR/.vscode/"
ok "프로젝트 .vscode 설정 적용"

# 5. Python 가상환경 + 패키지 ─────────────────────────────
step "Python 가상환경 (.venv, Python $PYTHON_VERSION)"
cd "$PROJECT_DIR"
if [ ! -x .venv/bin/python ]; then
  uv venv --python "$PYTHON_VERSION" .venv
fi
uv pip install --python .venv/bin/python -r requirements.txt ruff
ok "패키지 설치 완료"

.venv/bin/python -m ipykernel install --user --name "$KERNEL_NAME" \
  --display-name "Python ($KERNEL_NAME)" >/dev/null
ok "Jupyter 커널 'Python ($KERNEL_NAME)' 등록"

# 6. Git 사용자 정보 ──────────────────────────────────────
step "Git 사용자 정보"
if [ -z "$(git config --global user.name || true)" ]; then
  read -rp "    Git 이름: " name && git config --global user.name "$name"
fi
if [ -z "$(git config --global user.email || true)" ]; then
  read -rp "    Git 이메일: " email && git config --global user.email "$email"
fi
ok "$(git config --global user.name)"

# 7. GitHub 로그인 ────────────────────────────────────────
step "GitHub 로그인"
if gh auth status >/dev/null 2>&1; then
  ok "이미 로그인됨"
else
  echo "    브라우저가 열리면 GitHub에 로그인하고, 복사된 코드를 붙여넣으세요."
  gh auth login -h github.com -p https -w -c
fi
gh auth setup-git
ok "Git이 GitHub 로그인 정보를 사용하도록 설정"

step "완료! VS Code를 재시작하고 노트북 커널로 'Python ($KERNEL_NAME)'을 선택하세요."
