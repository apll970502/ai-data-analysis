# 개발 환경 세팅 (macOS)

새 Mac에서 이 프로젝트 개발 환경을 그대로 옮겨오는 방법입니다.

## 사용법

```bash
git clone https://github.com/<계정>/ai-data-analysis.git
cd ai-data-analysis
./setup/setup.sh
```

여러 번 실행해도 안전합니다. 이미 된 단계는 건너뜁니다.

## 설치/설정되는 것

| 단계 | 내용 |
|---|---|
| Xcode CLT | 없으면 설치 창을 띄움 (설치 후 스크립트 재실행) |
| Homebrew | 없으면 설치, `~/.zprofile`에 PATH 등록 |
| `Brewfile` | git, gh, jq, tree, wget, uv, VS Code, D2Coding 폰트, VS Code 확장 |
| VS Code | `vscode/user-settings.json` → 사용자 설정 (기존 파일은 백업), `vscode/workspace/` → 프로젝트 `.vscode/` |
| Python | `uv`로 Python 3.14 `.venv` 생성, `requirements.txt` + ruff 설치, Jupyter 커널 등록 |
| Git / GitHub | 이름·이메일 미설정 시 입력받음, `gh` 브라우저 로그인, Git 인증 연결 |

## 설정을 바꿨을 때 이 폴더 갱신하기

```bash
cp ~/Library/Application\ Support/Code/User/settings.json setup/vscode/user-settings.json
cp .vscode/settings.json .vscode/extensions.json setup/vscode/workspace/
brew bundle dump --file=setup/Brewfile --force   # 새로 설치한 패키지 반영
```
