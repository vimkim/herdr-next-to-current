<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/readme/hero-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/readme/hero-light.svg">
    <img src="./assets/readme/hero-light.svg" width="100%" alt="herdr-next-to-current: 지금 있는 Herdr Space나 탭 바로 옆에 새 Space나 탭을 엽니다">
  </picture>
</p>

<p align="center"><a href="./README.md">English</a> · <strong>한국어</strong></p>

herdr-next-to-current는 터미널 멀티플렉서 Herdr용 Python CLI입니다. 명령을 실행한 Space 바로 아래에 새 Space를 만들거나, 명령을 실행한 탭 바로 오른쪽에 새 탭을 만듭니다. 현재 Space를 번호로 고른 행 앞으로 옮길 수도 있습니다. Herdr 소켓 API는 Space를 `workspaces`라고 부릅니다.

## 동작 방식

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/readme/how-it-works-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/readme/how-it-works-light.svg">
    <img src="./assets/readme/how-it-works-light.svg" width="100%" alt="herdr-next-to-current 데이터 흐름: CLI 호출과 Herdr 소켓, 소스 확인, 생성 또는 재정렬 대상 선택, 이동과 검증, 포커스, 종료 코드와 failures.log">
  </picture>
</p>

CLI는 먼저 명시한 옵션, `HERDR_*` 환경 변수, `pane.current` 순서로 명령을 실행한 Space나 탭을 찾고, 그 항목이 아직 있는지 확인합니다. `workspace`와 `tab`은 새 항목을 포커스 없이 만든 뒤 소스 옆으로 옮기고, 순서를 다시 읽어 위치를 검증합니다. 그다음 `--no-focus`가 없으면 새 항목에 포커스를 줍니다. `reorder`는 팝업이나 `--before`로 목적지를 고른 뒤 같은 이동과 검증 단계를 거칩니다. 종료 코드가 0이 아니면 `failures.log`에 기록을 하나 남깁니다.

## 빠른 시작

Linux 또는 WSL, Python 3.11 이상, [uv](https://docs.astral.sh/uv/), [just](https://just.systems/), protocol 22를 쓰는 Herdr 0.9.3 또는 0.9.5가 필요합니다.

```sh
git clone https://github.com/vimkim/herdr-next-to-current.git ~/gh/herdr-next-to-current
cd ~/gh/herdr-next-to-current && just sync
herdr-next-to-current tab
```

마지막 명령은 Herdr 패널 안에서 실행합니다. 체크아웃에서 `just --choose`를 실행하면 개발용 레시피를 메뉴에서 고를 수 있습니다.

## 사용법

```sh
herdr-next-to-current workspace
herdr-next-to-current workspace --label review --cwd ~/project --no-focus
herdr-next-to-current tab
herdr-next-to-current tab --label review --cwd ~/project --no-focus
herdr-next-to-current tab --env KEY=VALUE
herdr-next-to-current reorder
herdr-next-to-current reorder --before 2
herdr-next-to-current reorder --before-id WORKSPACE_ID --json
herdr-next-to-current reorder --to-end
```

| 옵션 | 대상 | 효과 |
| --- | --- | --- |
| `--label TEXT` | `workspace`, `tab` | 새 Space나 탭의 레이블을 정합니다. |
| `--cwd DIR` | `workspace`, `tab` | 이 디렉터리에서 시작합니다. 생략하면 Herdr의 디렉터리 정책을 따릅니다. |
| `--env KEY=VALUE` | `workspace`, `tab` | 실행할 프로세스에 환경 변수를 넘깁니다. 여러 개면 옵션을 반복합니다. |
| `--no-focus` | `workspace`, `tab` | 포커스를 지금 위치에 그대로 둡니다. |
| `--before NUMBER` | `reorder` | 번호가 붙은 사이드바 행 앞으로 옮깁니다. |
| `--before-id ID` | `reorder` | 이 ID를 가진 Space 앞으로 옮깁니다. |
| `--to-end` | `reorder` | 목록 맨 끝으로 옮깁니다. |
| `--json` | 전체 | 결과를 JSON으로 출력합니다. |
| `--quiet` | 전체 | 성공하면 아무것도 출력하지 않습니다. |

CLI는 소스를 한 번만 확인합니다. 그래서 같은 소스에서 연달아 만든 항목은 가장 최근 것이 소스 바로 옆에 옵니다. 공개 포커스는 세션 전체에 적용됩니다. 재정렬해도 기존 패널과 프로세스는 그대로 남습니다.

탭의 경우 B에서 명령을 실행하면 `[A, B, C]`가 `[A, B, NEW, C]`가 됩니다. 소스가 마지막 탭이면 새 탭도 맨 끝에 붙습니다. 탭을 배치할 때 Space나 Space 그룹은 움직이지 않습니다.

`reorder` 팝업은 펼친 사이드바 행에 모두 번호를 붙이고, 현재 Space도 목록에 넣으며, 맨 끝을 뜻하는 `N+1` 선택지를 더합니다. 번호를 입력하고 Enter를 누르면 옮깁니다. Backspace로 번호를 고치고 PgUp, PgDn으로 스크롤하며 `r`로 새로 고치고 Esc나 `q`로 취소합니다. 목록 구성이나 순서, 그룹이 바뀌면 팝업이 선택을 지우고 다시 묻습니다. 레이블은 식별자가 아닙니다. Git worktree 그룹은 설명과 함께 목록에 보이지만, 이번 릴리스에서는 그룹에 속한 Space를 옮기거나 그 앞으로 옮길 수 없습니다.

## 소스와 세션

명시한 선택자가 가장 먼저 적용됩니다. 소켓을 직접 지정하면 소스도 직접 지정해야 합니다.

```sh
herdr-next-to-current --socket /path/to/session.sock --source-workspace ID workspace
herdr-next-to-current --socket /path/to/session.sock --source-workspace ID --source-tab TAB_ID tab
```

`--socket`, `--source-workspace`, `--source-tab`은 하위 명령 앞에 씁니다. `--json`, `--quiet`와 작업별 옵션은 하위 명령 뒤에 씁니다.

Space 명령에서 사용자 정의 셸 명령과 팝업 명령은 `HERDR_ACTIVE_WORKSPACE_ID`와 `HERDR_SOCKET_PATH`를 씁니다. 패널 명령은 `HERDR_PANE_ID`를 `pane.current`로 조회하므로, 패널을 옮긴 뒤에도 현재 Space를 정확히 찾습니다. 패널 ID가 없으면 `HERDR_WORKSPACE_ID`를 씁니다. 컨텍스트가 오래됐거나 없으면 실패하고, 서버 전체의 포커스로 대신 고르지 않습니다. Herdr 밖에서는 `--socket`과 `--source-workspace`를 모두 넘겨야 합니다.

탭 명령에는 workspace ID와 탭 ID가 모두 필요합니다. 사용자 정의 명령은 `HERDR_ACTIVE_WORKSPACE_ID`와 `HERDR_ACTIVE_TAB_ID`를 넘깁니다. 패널 명령은 `pane.current`를 한 번 호출해 두 ID를 모두 얻습니다. 패널 ID가 없으면 `HERDR_WORKSPACE_ID`와 `HERDR_TAB_ID`가 둘 다 있어야 합니다. 사용자 정의 명령의 컨텍스트가 불완전하면 상속받은 패널 변수로 넘어가지 않고 실패합니다. 탭 선택자를 직접 줄 때는 `--source-workspace`와 `--source-tab`이 둘 다 필요하고, 이 값이 상속받은 컨텍스트보다 우선합니다.

탭을 만들 때 `--cwd`를 생략하면 Herdr는 확인한 workspace의 활성 탭과 패널을 기준으로 디렉터리 정책을 적용합니다. 소켓 API로는 이 정책을 명령을 실행한 탭에 고정할 수 없으니, 정확한 디렉터리가 필요하면 `--cwd`를 쓰세요.

## 결과

기본 출력은 사람이 읽는 한 줄입니다. `--quiet`는 성공 출력을 숨깁니다. `--json`은 상태, 소스 ID, 알 수 있는 경우 새 ID, 완료한 단계, 오류, 종료 코드를 출력합니다.

| 종료 코드 | 의미 |
| --- | --- |
| 0 | 완료, 이미 제자리, 또는 변경 전에 취소 |
| 2 | 사용법, 컨텍스트, 그룹, 지원하지 않는 서버 오류, 또는 변경 전 실패 |
| 3 | 새 Space나 탭은 남았지만 배치나 포커스를 마치지 못함 |
| 4 | 변경 결과를 알 수 없음. 다시 시도하기 전에 세션을 확인 |

생성 응답을 받지 못해도 다시 시도하거나 새 ID를 짐작하지 않습니다. 이동 응답을 받지 못하면 순서를 다시 읽어 결과를 확인합니다. 소켓마다 잠금을 걸어 이 도구의 실행을 하나씩 처리하지만, 다른 클라이언트는 여전히 세션을 바꿀 수 있고 이 도구는 이동을 반복하며 맞서지 않습니다. 생성을 마치지 못한 항목을 자동으로 닫지도 않습니다.

실패는 `$XDG_STATE_HOME/herdr-next-to-current/failures.log`에 남고, 기본 위치는 `~/.local/state/herdr-next-to-current/`입니다. 로그와 회전된 사본 하나는 각각 64 KiB를 넘지 않습니다. Herdr가 알림을 받을 수 있으면 로그 위치를 담은 알림도 띄웁니다. 알림이 실패해도 원래 오류는 그대로 보고합니다. 팝업에서 이동이 실패하면 팝업은 열린 채로 남고, 결과가 불확실한 이동이 있었다면 나중에 취소해도 4로 끝납니다.

## 설치와 단축키

`just sync`는 기본 `main` 체크아웃에서 `uv tool install --reinstall .`을 실행합니다. 작업용 worktree나 다른 브랜치에서는 실행을 거부합니다. 설치한 명령은 소스 체크아웃이나 `.venv` 없이 동작합니다. 버전을 올리지 않았더라도 소스를 바꿀 때마다 `just sync`를 실행하세요. 이전에 editable 방식으로 설치했다면 이때 일반 설치로 바뀝니다.

평소 쓰는 명령을 건드리지 않고 다른 위치에 설치하려면 `UV_TOOL_DIR`와 `UV_TOOL_BIN_DIR`를 지정하고 `uv tool install --reinstall .`을 실행합니다. `uv tool dir --bin`은 명령이 설치된 디렉터리를 보여 주고, `uv tool update-shell`은 그 디렉터리를 `PATH`에 추가합니다. 제거는 `uv tool uninstall herdr-next-to-current`로 합니다. 도구 설치는 `uv.lock`과 별개로 의존성을 해석하며, 이 패키지에는 서드파티 런타임 의존성이 없습니다.

chezmoi 연동은 Alt+C에 조용한 Space 생성을, Alt+Shift+C에 재정렬 팝업을 연결합니다. 따로 준비한 Alt+T 변경은 조용한 인접 탭 생성을 실행합니다. 연동 설정은 이 키에서 Herdr 기본 생성 기능을 꺼서 단축키를 가로채지 못하게 합니다. Alt+W, 기존 workspace 위아래 이동 도우미, 탭 이동 키는 그대로 쓸 수 있습니다. 부트스트랩은 사용 중이거나 변경 사항이 있거나 토픽 브랜치에 있는 체크아웃을 건드리지 않고, 다시 시도할 수 있는 설치를 건너뛰면 실패를 반환합니다. 매일 업데이트는 예상한 GitHub origin의 `origin/main`을 추적하는 깨끗한 기본 `main`에서만 돌고, 앞서 있거나 갈라진 체크아웃은 건너뜁니다. 실제로 적용하기 전에 [연동과 검증 노트](docs/verification.md)를 읽어 보세요.

## 개발

```sh
just check      # ruff, fake Unix socket and PTY tests, wheel and sdist build
just test-live  # opt-in live test against a disposable Herdr server
```

`just test-live`는 `HERDR_LIVE_TEST=1`을 설정하며 `PATH`에 `herdr`가 있어야 합니다. 이 테스트는 임시 디렉터리에 자체 Herdr 서버, PTY 클라이언트 두 개, 설정, 상태, 소켓을 따로 만들기 때문에 작업 중인 세션은 건드리지 않습니다. 단축키 전달, 팝업 컨텍스트, cwd, 배치, 포커스, 재정렬, 인접 탭, 패널과 프로세스 식별을 검사합니다. 터미널이 단축키를 가로채는지는 실제 사용하는 터미널에서 따로 확인해야 합니다.

`just readme-diagrams`는 Archify로 `assets/readme/source/how-it-works.json`에서 다이어그램 SVG를 다시 만듭니다. Archify 스킬이 `~/.claude/skills/archify`에 없으면 `ARCHIFY`를 지정하세요.

[PLAN.md](PLAN.md)는 구현 계약을 기록합니다. [workspace API 근거](docs/workspace-order-evidence.md)는 버전별 사이드바 투영과 ID 기준 이동을 설명합니다. [탭 API 근거](docs/tab-order-evidence.md)는 탭 삽입 방식과, 생성, 이동, 포커스를 따로 요청할 때의 한계를 정리합니다.
