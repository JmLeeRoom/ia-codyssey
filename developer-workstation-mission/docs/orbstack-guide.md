# OrbStack으로 개발 워크스테이션 과제 수행하기

> 대상: 서울캠퍼스의 `sudo` 권한이 제한된 macOS 환경  
> 문서 확인 기준일: 2026-07-29  
> 실제 제출 기록과 결과를 작성하는 곳: [`README.md`](../README.md)

## 1. 결론부터 이해하기

OrbStack은 이 과제에서 **Docker Desktop 또는 직접 설치한 Docker Engine의 역할**을 대신합니다.

```text
macOS 터미널
    │ docker build / run / ps / logs / volume / compose
    ▼
Docker CLI
    │ orbstack Docker context
    ▼
OrbStack 안의 Docker Engine
    │
    ▼
이미지 · 컨테이너 · 네트워크 · 볼륨
```

따라서 달라지는 부분은 Docker 환경을 준비하는 첫 단계뿐입니다.

- 하지 않는 것: `sudo`로 Docker 패키지 설치, `systemctl`로 Docker 데몬 제어
- 하는 것: OrbStack을 실행하고 `orbstack` context와 Docker Engine 연결을 확인
- 그다음: 과제에 적힌 `docker`, `docker compose` 명령을 그대로 사용
- 제출: OrbStack 앱 화면만 보여 주는 것이 아니라 **터미널 명령과 실제 출력**을 기록

OrbStack은 Docker Engine, Docker CLI, Compose, buildx를 제공하며 표준 Docker 명령과 호환됩니다. 공식 문서는 [Docker containers](https://docs.orbstack.dev/docker/)에서 확인할 수 있습니다.

## 2. 이 저장소로 완성할 결과물

현재 저장소는 다음 실습 파일을 이미 갖춘 제출용 템플릿입니다.

```text
.
├── README.md                    # 실제 출력과 설명을 채울 최종 제출 문서
├── docs/
│   └── orbstack-guide.md       # 지금 읽고 있는 OrbStack 수행 가이드
├── Dockerfile                  # NGINX 커스텀 이미지
├── nginx/default.conf          # NGINX 설정과 /health
├── site/index.html             # 직접 꾸밀 웹 페이지
├── site/styles.css
├── compose.yaml                # 선택 보너스
├── logs/raw/                   # 공개하지 않을 원본 로그
├── logs/                       # 검토·마스킹한 제출 로그
├── evidence/                   # 브라우저와 VSCode 캡처
└── scripts/
    ├── sanitize-log.sh
    └── pre-submit-check.sh
```

최종 GitHub 저장소에서 평가자가 확인해야 하는 항목은 다음과 같습니다.

1. CLI 파일·디렉터리 조작과 권한 변경 전후
2. OrbStack의 Docker Engine 점검
3. `hello-world`, Ubuntu 컨테이너, 이미지·컨테이너 운영
4. 직접 작성한 Dockerfile의 빌드와 실행
5. `localhost:8080` 포트 매핑
6. 바인드 마운트 변경 즉시 반영
7. 컨테이너 삭제 전후 볼륨 데이터 유지
8. Git 설정, GitHub 저장소, VSCode 연동
9. 실제 트러블슈팅 2건 이상
10. 명령과 출력이 함께 보이는 로그 및 주소창이 보이는 브라우저 캡처

## 3. 전체 진행 순서

| 순서 | 할 일 | 최종 증거 | README 위치 |
|---:|---|---|---|
| 0 | OrbStack 설치·실행·연결 확인 | Docker context와 `docker info` | [Phase 0](../README.md#8-phase-0--실행-환경-준비-및-기록) |
| 1 | CLI와 권한 실습 | 파일·디렉터리 권한 전후 | [Phase 1](../README.md#9-phase-1--터미널-조작과-파일-시스템) |
| 2 | Docker 기본 운영 | `hello-world`, Ubuntu, 로그·통계 | [Phase 2](../README.md#10-phase-2--docker-설치-점검과-기본-운영) |
| 3 | 커스텀 웹 이미지 | build/run/health 로그 | [Phase 3](../README.md#11-phase-3--dockerfile과-커스텀-웹-서버) |
| 4 | 포트 매핑 | `curl`과 브라우저 화면 | [Phase 3](../README.md#115-브라우저-접속-증거) |
| 5 | 바인드 마운트 | `BEFORE` → `AFTER` | [Phase 4](../README.md#12-phase-4--바인드-마운트-즉시-반영-검증) |
| 6 | 이름 있는 볼륨 | 컨테이너 삭제 전후 동일 데이터 | [Phase 5](../README.md#13-phase-5--docker-볼륨-영속성-검증) |
| 7 | Git·GitHub·VSCode | 커밋, 원격 URL, 연동 캡처 | [Phase 6~7](../README.md#14-phase-6--git-설정과-로컬-버전-관리) |
| 8 | 문서화와 검수 | 트러블슈팅 2건, 검사 통과 | [최종 제출 체크](../README.md#21-최종-제출-체크) |

각 단계에서는 이 문서의 명령을 먼저 이해한 뒤, README의 해당 Phase에 있는 **기록용 전체 명령 블록**을 실행합니다. README의 `[PENDING]`은 예시 출력이 아니라 본인이 채워야 할 자리입니다.

## 4. OrbStack 준비

### 4.1 Mac과 CPU 확인

터미널에서 다음을 실행합니다.

```bash
sw_vers
uname -m
```

- 현재 OrbStack 공식 배포판은 **macOS 14.0 이상**을 지원합니다.
- `uname -m`이 `arm64`이면 Apple Silicon용, `x86_64`이면 Intel용 앱이 필요합니다.
- 캠퍼스 Mac에 OrbStack이 이미 있다면 새로 설치하지 말고 바로 실행합니다.
- 설치가 필요하면 캠퍼스 담당자의 설치 정책을 먼저 따릅니다.

공식 설치 경로는 두 가지입니다.

1. [OrbStack 다운로드 페이지](https://orbstack.dev/download)에서 CPU에 맞는 앱을 받아 실행
2. Homebrew가 이미 허용된 환경에서 다음 명령 실행

```bash
brew install orbstack
```

Homebrew 자체가 없거나 설치가 막혀 있다면 우회 설치를 시도하지 말고 담당자에게 요청합니다. OrbStack의 관리자 권한은 선택 사항이며, 공식 FAQ에 따르면 관리자 권한 없이도 기능을 사용할 수 있습니다.

### 4.2 OrbStack 시작

GUI 앱을 시작하는 방법:

```bash
open -a OrbStack
```

`orb` 명령이 이미 준비된 경우의 방법:

```bash
orb start
```

앱이 처음 실행될 때 초기 준비가 끝날 때까지 기다립니다. `orb start`와 `orb stop` 등 공식 CLI 사용법은 [Command line & CI usage](https://docs.orbstack.dev/headless)에 정리되어 있습니다.

### 4.3 Docker CLI와 context 확인

다음 명령을 순서대로 실행합니다.

```bash
command -v docker
docker --version
docker compose version
docker context ls
docker context show
```

정상 상태의 핵심은 다음 두 가지입니다.

- `docker` 명령이 존재합니다.
- 현재 context가 `orbstack`이고 `docker info`가 성공합니다.

현재 context가 다른 경우 먼저 `orbstack` context가 실제로 존재하는지 확인합니다.

```bash
docker context inspect orbstack >/dev/null
docker context use orbstack
docker context show
```

`docker context inspect orbstack`이 실패하면 이름을 임의로 만들지 말고 OrbStack 앱이 초기 설정을 마쳤는지 확인합니다. Docker Desktop이나 Colima도 설치된 Mac에서는 **지금 선택한 context가 이후 모든 Docker 명령의 대상을 결정**합니다.

### 4.4 엔진 연결 확인

```bash
docker info --format \
  'Server={{.ServerVersion}} OS={{.OperatingSystem}} OSType={{.OSType}} Arch={{.Architecture}}'
docker run --rm hello-world
```

두 명령이 모두 성공하면 준비가 끝났습니다.

- `docker --version` 성공: Docker CLI가 있다는 뜻
- `docker info` 성공: CLI가 OrbStack의 Docker Engine과 통신한다는 뜻
- `hello-world` 성공: 이미지 다운로드, 컨테이너 생성·실행, 출력 과정이 모두 된다는 뜻

`docker info`의 전체 출력은 프록시·레지스트리 등 불필요한 환경 정보가 포함될 수 있습니다. 화면에서 확인은 하되 공개 로그에는 과제에 필요한 필드만 남깁니다.

## 5. 명령과 출력을 증거로 남기는 방법

과제는 명령만 적거나 결과만 캡처하면 부족합니다. 명령과 출력이 한 기록 안에 함께 있어야 합니다.

프로젝트 루트에서 먼저 준비합니다.

```bash
pwd
test -f README.md && test -f Dockerfile && echo "project root confirmed"
mkdir -p logs/raw logs evidence practice
chmod +x scripts/sanitize-log.sh scripts/pre-submit-check.sh
```

단계별 기록은 macOS의 `script` 명령으로 시작합니다.

```bash
script logs/raw/03-docker-basic.txt
```

필요한 실습 명령을 실행한 뒤 기록 셸에서 종료합니다.

```bash
exit
```

그다음 공개용 복사본을 만듭니다.

```bash
./scripts/sanitize-log.sh \
  logs/raw/03-docker-basic.txt \
  logs/03-docker-basic.txt
```

주의 사항:

- `logs/raw/`는 Git에서 제외되는 원본 보관소입니다.
- `logs/*.txt`만 직접 열어 검토한 뒤 제출합니다.
- 자동 스크립트가 모든 개인정보를 찾는 것은 아닙니다.
- 사용자명, 호스트명, 홈 절대 경로, 이메일은 필요에 따라 마스킹합니다.
- 비밀번호, 토큰, 인증 코드 입력은 `script` 기록 밖에서 진행합니다.
- `~/.docker/config.json`, 전체 `env`, `printenv`, 개인키는 출력하거나 제출하지 않습니다.

## 6. Phase 1 — CLI와 권한 실습

OrbStack과 무관한 macOS 터미널 실습입니다. README의 Phase 1 블록을 그대로 수행하며 다음 명령이 모두 실제 로그에 있어야 합니다.

```bash
pwd
ls -la
mkdir
cd
touch
printf
cat
cp
mv
rm
rmdir
```

권한은 파일 하나와 디렉터리 하나에서 변경 전후를 비교합니다.

```bash
touch permission-file.txt
mkdir permission-directory
chmod 600 permission-file.txt
chmod 700 permission-directory
ls -ld permission-file.txt permission-directory
chmod 644 permission-file.txt
chmod 755 permission-directory
ls -ld permission-file.txt permission-directory
```

설명에 포함할 내용:

- `644`: 소유자는 읽기·쓰기, 그룹과 기타 사용자는 읽기
- `755`: 소유자는 읽기·쓰기·실행, 그룹과 기타 사용자는 읽기·실행
- 절대 경로는 `/`부터 시작하고, 상대 경로는 현재 작업 디렉터리를 기준으로 해석

실제 실습은 파일 충돌을 피하도록 README가 만드는 `practice/cli-lab-날짜시간/` 안에서 수행합니다.

## 7. Phase 2 — Docker 기본 운영

### 7.1 점검 결과 기록

README의 Phase 2 기록 세션에서 다음 결과를 남깁니다.

```bash
docker --version
docker context ls
docker context show
docker info
docker run --rm hello-world
docker pull ubuntu:24.04
docker images
```

서울캠퍼스에서는 `systemctl status docker` 대신 `docker info` 성공으로 엔진 동작을 증명합니다.

### 7.2 Ubuntu와 `attach` 관찰

```bash
docker rm -f devlab-ubuntu 2>/dev/null || true
docker run -dit --name devlab-ubuntu ubuntu:24.04 bash
docker ps --filter 'name=^/devlab-ubuntu$'
docker attach --detach-keys="ctrl-x" devlab-ubuntu
```

컨테이너 셸에서 다음을 실행합니다.

```bash
pwd
ls -la
echo "inside attach"
cat /proc/1/comm
```

이번에는 `exit`하지 말고 **Ctrl-X**를 눌러 attach 연결만 끊습니다. 호스트로 돌아와 실행 상태를 확인합니다.

```bash
docker ps --filter 'name=^/devlab-ubuntu$'
```

### 7.3 `exec` 관찰

```bash
docker exec -it devlab-ubuntu bash
```

컨테이너 셸에서 다음을 실행하고 `exit`합니다.

```bash
echo "inside exec"
exit
```

호스트에서 다시 확인합니다.

```bash
docker ps --filter 'name=^/devlab-ubuntu$'
```

`exec`로 만든 셸만 끝났으므로 컨테이너의 주 프로세스가 살아 있으면 컨테이너도 계속 실행됩니다. 반면 PID 1인 주 셸에 `attach`한 뒤 그 셸에서 `exit`하면 컨테이너가 종료됩니다. README의 Phase 2에는 이 차이를 순서대로 관찰하는 전체 명령이 있습니다.

### 7.4 필수 운영 명령

```bash
docker ps
docker ps -a
docker logs devlab-ubuntu
docker stats --no-stream devlab-ubuntu
docker stop devlab-ubuntu
docker start devlab-ubuntu
docker images
```

`docker stats`는 기본적으로 계속 갱신되므로 제출 기록에는 `--no-stream`을 사용합니다. Ubuntu 셸이 터미널에만 출력하고 Docker 로그로 보내지 않은 경우 `docker logs`가 비어 있거나 적을 수 있으며, 그것도 관찰 결과로 설명하면 됩니다.

## 8. Phase 3 — Dockerfile, 이미지, 포트 매핑

### 8.1 웹 콘텐츠를 본인 결과물로 바꾸기

제공된 예시를 그대로 제출하지 말고 최소한 다음 파일의 제목, 설명, 색상 등을 본인 결과물로 수정합니다.

```text
site/index.html
site/styles.css
```

`Dockerfile`은 다음 요소를 사용합니다.

- `nginx:1.30-alpine` 베이스 이미지
- 직접 작성한 NGINX 설정과 정적 콘텐츠 복사
- 컨테이너 포트 `80`
- `/health`를 확인하는 `HEALTHCHECK`

README에는 베이스 이미지를 고른 이유와 각 커스텀 포인트의 목적을 본인의 말로 작성합니다.

### 8.2 이미지 빌드

반드시 `Dockerfile`이 있는 프로젝트 루트에서 실행합니다.

```bash
pwd
test -f Dockerfile && echo "Dockerfile exists"
docker build -t workstation-web:1.0 .
docker image ls workstation-web
```

### 8.3 포트 매핑 실행

```bash
docker rm -f devlab-web 2>/dev/null || true
docker run -d \
  --name devlab-web \
  -p 127.0.0.1:8080:80 \
  workstation-web:1.0
docker port devlab-web
docker ps --filter 'name=^/devlab-web$'
```

`127.0.0.1:8080:80`의 뜻:

- `127.0.0.1`: 이 Mac에서만 접속
- `8080`: 브라우저와 `curl`이 접속하는 호스트 포트
- `80`: NGINX가 듣는 컨테이너 포트

`EXPOSE 80`만으로는 Mac에서 접속할 수 없습니다. `-p`가 호스트와 컨테이너 사이의 실제 연결을 만듭니다.

### 8.4 접속 검증과 캡처

```bash
curl --retry 10 --retry-delay 1 --retry-connrefused -fsS -i \
  http://localhost:8080/
curl --retry 10 --retry-delay 1 --retry-connrefused -fsS -i \
  http://localhost:8080/health
sleep 12
docker inspect devlab-web \
  --format 'Status={{.State.Status}} Health={{.State.Health.Status}}'
docker logs --tail 20 devlab-web
docker stats --no-stream devlab-web
```

성공 기준:

- `/`가 `HTTP/1.1 200 OK`와 본인이 수정한 페이지를 반환
- `/health`가 `ok`를 반환
- 컨테이너가 `running`, 잠시 후 `healthy`

브라우저에서 `http://localhost:8080`을 열고 다음 조건으로 캡처합니다.

- 주소창의 `localhost:8080`과 웹 화면이 한 장에 함께 보임
- 계정 프로필, 다른 탭, 북마크, 알림 등 개인정보는 제외
- 파일명은 `evidence/port-mapping-browser.png`

OrbStack 앱에서 해당 컨테이너의 포트·로그를 추가로 볼 수 있지만, 앱 화면은 위 CLI 로그와 브라우저 캡처를 대체하지 않습니다.

## 9. Phase 4 — 바인드 마운트

OrbStack에서는 Mac 경로를 별도의 공유 폴더 등록 없이 컨테이너에 바인드 마운트할 수 있습니다. 공식 설명은 [Volumes & mounts](https://docs.orbstack.dev/docker/file-sharing)에서 확인할 수 있습니다.

프로젝트 루트에서 실행합니다.

```bash
mkdir -p practice/bind-site
printf '%s\n' '<h1>Bind mount: BEFORE</h1>' \
  > practice/bind-site/index.html
docker rm -f devlab-bind 2>/dev/null || true
docker run -d \
  --name devlab-bind \
  --mount "type=bind,source=$PWD/practice/bind-site,target=/usr/share/nginx/html,readonly" \
  -p 127.0.0.1:8081:80 \
  workstation-web:1.0
docker inspect devlab-bind \
  --format '{{range .Mounts}}Type={{.Type}} Destination={{.Destination}} RW={{.RW}}{{println}}{{end}}'
curl --retry 10 --retry-delay 1 --retry-connrefused -fsS \
  http://localhost:8081/
```

컨테이너를 다시 빌드하거나 재시작하지 않고 Mac 파일만 바꿉니다.

```bash
printf '%s\n' '<h1>Bind mount: AFTER</h1>' \
  > practice/bind-site/index.html
cat practice/bind-site/index.html
curl --retry 3 --retry-delay 1 --retry-connrefused -fsS \
  http://localhost:8081/
docker exec devlab-bind cat /usr/share/nginx/html/index.html
```

성공 기준:

- 첫 응답은 `BEFORE`, 두 번째 응답은 `AFTER`
- 변경 사이에 `docker build`와 `docker restart`를 사용하지 않음
- `docker inspect` 결과에 `Type=bind`, `RW=false`

바인드 마운트는 Mac에서 편집하는 소스 코드에 적합합니다. 컨테이너의 I/O가 많은 영속 데이터에는 다음 단계의 이름 있는 볼륨이 더 적합합니다.

## 10. Phase 5 — Docker 볼륨 영속성

새 이름의 볼륨을 만들고 같은 터미널에서 연속으로 실행합니다.

```bash
DEVLAB_VOLUME="devlab-data-$(date +%Y%m%d%H%M%S)"
echo "$DEVLAB_VOLUME"
docker volume create "$DEVLAB_VOLUME"
docker run -d \
  --name devlab-volume-before \
  --mount "type=volume,source=$DEVLAB_VOLUME,target=/data" \
  ubuntu:24.04 \
  sleep infinity
docker exec devlab-volume-before bash -lc \
  'echo "volume-persistence-ok" > /data/proof.txt; cat /data/proof.txt; sha256sum /data/proof.txt'
docker inspect devlab-volume-before \
  --format '{{range .Mounts}}Type={{.Type}} Name={{.Name}} Destination={{.Destination}}{{println}}{{end}}'
```

첫 번째 컨테이너를 삭제합니다. 볼륨은 삭제하지 않습니다.

```bash
docker rm -f devlab-volume-before
docker ps -a --filter 'name=^/devlab-volume-before$'
```

같은 볼륨을 두 번째 컨테이너에 읽기 전용으로 연결합니다.

```bash
docker run --rm \
  --name devlab-volume-after \
  --mount "type=volume,source=$DEVLAB_VOLUME,target=/data,readonly" \
  ubuntu:24.04 \
  bash -lc 'cat /data/proof.txt; sha256sum /data/proof.txt'
docker volume inspect "$DEVLAB_VOLUME" \
  --format 'Name={{.Name}} Driver={{.Driver}}'
```

성공 기준:

- 삭제 전후 모두 `volume-persistence-ok`
- 삭제 전후 체크섬이 동일
- 첫 컨테이너 삭제 후에도 `docker volume inspect` 성공
- 마운트 형식이 `Type=volume`

OrbStack 실행 중에는 Finder의 OrbStack 항목 또는 `~/OrbStack/docker/volumes/볼륨이름`에서 볼륨 파일을 관찰할 수도 있습니다. 다만 Docker 명령에는 이 표시 경로가 아니라 `DEVLAB_VOLUME` 같은 **볼륨 이름**을 사용합니다.

## 11. Phase 6~7 — Git, GitHub, VSCode

OrbStack은 Docker 실행 환경이고, Git과 GitHub를 대신하지 않습니다.

```text
Git     = Mac에서 파일 변경 이력과 커밋 관리
GitHub  = 원격 저장소 공개·공유·협업
VSCode  = 파일 편집과 GitHub 로그인·게시를 돕는 도구
```

공개 가능한 이름과 GitHub의 noreply 이메일로 설정합니다.

```bash
git --version
git config --global user.name "YOUR_PUBLIC_NAME"
git config --global user.email "YOUR_GITHUB_NOREPLY_EMAIL"
git config --global init.defaultBranch main
git config --list | grep -E \
  '^(user\.name|user\.email|init\.defaultbranch)='
```

프로젝트 루트가 맞는지 확인한 뒤 이 폴더만 저장소로 만듭니다.

```bash
pwd
test -f README.md && test -f Dockerfile && echo "project root confirmed"
git init -b main
git branch --show-current
```

README의 `[PENDING]`에 실제 결과를 채우고, 검토한 제출용 로그와 캡처만 stage합니다.

```bash
git add \
  README.md docs Dockerfile compose.yaml .dockerignore .gitignore \
  nginx site evidence logs scripts
git status --short
./scripts/pre-submit-check.sh --security-only
git diff --cached
git commit -m "chore: add developer workstation lab"
```

VSCode에서는 다음 순서로 연결합니다.

1. `code .`으로 프로젝트 폴더 열기
2. VSCode의 **Sign in with GitHub**로 로그인
3. Source Control에서 **Publish Branch** 또는 **Publish to GitHub**
4. 과제 공개 규칙에 맞는 저장소 생성
5. `git remote -v`, `git status --short --branch`로 확인
6. VSCode와 GitHub 연동 화면을 `evidence/vscode-github-link.png`로 저장

브라우저 인증 코드, 토큰, 이메일이 보이는 로그인 화면은 캡처하지 않습니다.

## 12. 선택 보너스 — Compose

OrbStack에는 Docker Compose가 포함되어 있으므로 별도 `docker-compose` 설치가 필요하지 않습니다. 현재 저장소의 `compose.yaml`은 `web`과 `probe`를 함께 실행합니다.

```bash
docker compose version
docker compose config
docker compose up -d --build
docker compose ps
docker compose logs --tail 20
docker compose exec probe wget -qO- http://web/health
curl --retry 10 --retry-delay 1 --retry-connrefused -fsS \
  http://localhost:8080/health
docker compose down
```

여기서 `probe`가 `http://web/health`로 접속하는 것은 같은 Compose 네트워크에서 서비스 이름 `web`이 주소처럼 동작하기 때문입니다.

볼륨 영속성 증거를 유지해야 할 때는 의미를 확인하지 않고 `docker compose down -v`를 실행하지 않습니다.

## 13. OrbStack에서 자주 생기는 문제

### 13.1 `Cannot connect to the Docker daemon ... .orbstack/run/docker.sock`

의미: Docker CLI는 OrbStack을 보고 있지만 OrbStack이 실행되지 않았습니다.

```bash
open -a OrbStack
# 또는
orb start
docker context show
docker info
```

그래도 실패하면:

```bash
orb logs docker
orb restart docker
docker info
```

캠퍼스 장비에서 재시작으로 해결되지 않으면 `orb logs docker`의 민감정보를 검토한 뒤 담당자에게 문의합니다.

### 13.2 `docker: command not found`

먼저 앱을 실행하고 새 터미널을 엽니다. 그래도 없으면 다음을 확인합니다.

```bash
test -x "$HOME/.orbstack/bin/docker" && echo "OrbStack Docker CLI exists"
export PATH="$HOME/.orbstack/bin:$PATH"
docker --version
```

이 `export`는 현재 터미널에만 적용됩니다. 관리형 Mac의 영구 PATH 설정은 캠퍼스 지침을 따릅니다.

### 13.3 Docker Desktop 또는 Colima의 컨테이너가 보임

원인: 다른 Docker context를 사용하고 있습니다.

```bash
docker context ls
docker context use orbstack
docker context show
docker info
```

과제 중에는 OrbStack과 Docker Desktop을 동시에 실행할 필요가 없습니다. 다른 런타임을 삭제하기보다는 중지하고 context를 명확히 확인합니다.

### 13.4 `port is already allocated`

원인: 다른 컨테이너나 프로그램이 호스트 포트를 이미 사용합니다.

```bash
docker ps --format 'table {{.Names}}\t{{.Ports}}'
lsof -nP -iTCP:8080 -sTCP:LISTEN
```

다른 사용자의 프로세스를 종료하지 말고 과제 컨테이너의 호스트 포트만 바꿉니다.

```bash
docker run -d \
  --name devlab-web-8082 \
  -p 127.0.0.1:8082:80 \
  workstation-web:1.0
```

이 경우 README와 브라우저 캡처에도 실제 포트 `8082`를 기록합니다.

### 13.5 바인드 마운트 변경이 보이지 않음

```bash
pwd
test -f practice/bind-site/index.html
docker inspect devlab-bind \
  --format '{{json .Mounts}}'
docker logs devlab-bind
```

`Source`가 현재 프로젝트의 실제 절대 경로인지 확인하고, 틀렸다면 정확한 `$PWD`에서 컨테이너를 다시 만듭니다.

### 13.6 Apple Silicon에서 아키텍처 오류

공식 NGINX, Ubuntu, Alpine 이미지는 여러 아키텍처를 제공하므로 보통 별도 설정이 필요 없습니다. 실제로 `exec format error` 같은 오류가 확인된 경우에만 해당 컨테이너나 빌드에 플랫폼을 지정합니다.

```bash
uname -m
docker run --rm --platform linux/amd64 alpine uname -m
docker build --platform linux/amd64 -t workstation-web:amd64 .
```

모든 Docker 명령에 영향을 주는 `DOCKER_DEFAULT_PLATFORM`을 습관적으로 설정하지 않습니다. 플랫폼을 강제했다면 이유와 결과를 트러블슈팅에 기록합니다.

## 14. OrbStack 앱에서 확인할 수 있는 것

OrbStack 앱은 실습 상태를 눈으로 교차 확인할 때 유용합니다.

- 실행·중지된 컨테이너와 Compose 프로젝트
- 컨테이너 로그와 터미널
- 포트 포워딩과 바인드 마운트
- 이미지와 볼륨
- 웹 서비스 브라우저 열기

터미널에서도 파일을 관찰할 수 있습니다.

```text
~/OrbStack/docker/containers/<컨테이너 이름>
~/OrbStack/docker/images/<이미지 태그>
~/OrbStack/docker/volumes/<볼륨 이름>
```

`~/OrbStack`은 OrbStack이 실행 중일 때 제공하는 데이터 보기 경로입니다. 이 경로를 바인드 마운트나 볼륨 이름 대신 사용하지 않습니다.

## 15. 제출 직전 체크

### 15.1 README 내용

- [ ] 프로젝트 목표와 실행 환경을 실제 값으로 작성
- [ ] Docker 실행 환경에 `OrbStack`을 명시
- [ ] 모든 `[PENDING]`을 실제 결과 또는 본인의 설명으로 교체
- [ ] CLI와 권한 변경 전후 로그 연결
- [ ] `docker --version`, `docker info`, `images`, `ps -a`, `logs`, `stats` 결과 연결
- [ ] Dockerfile 베이스와 커스텀 포인트 설명
- [ ] 빌드·실행·`curl` 결과 연결
- [ ] 주소창과 화면이 함께 보이는 포트 매핑 캡처 연결
- [ ] 바인드 마운트 `BEFORE`/`AFTER` 연결
- [ ] 볼륨의 컨테이너 삭제 전후 결과 연결
- [ ] Git/GitHub/VSCode 증거 연결
- [ ] 문제 → 가설 → 확인 → 해결 → 재검증 형식의 트러블슈팅 2건

### 15.2 보안과 Git 상태

```bash
./scripts/pre-submit-check.sh
git status --short --branch
git remote -v
git log -1 --oneline
```

- 검사 결과의 실패가 0건이어야 합니다.
- 작업 트리가 깨끗하고 `main`이 원격 브랜치를 추적해야 합니다.
- GitHub에서 README의 로그와 두 PNG 링크가 모두 열려야 합니다.
- 시크릿 창 또는 로그아웃 상태에서도 제출 저장소가 열려야 합니다.
- 토큰, 비밀번호, 개인키, 인증 코드가 어디에도 없어야 합니다.

## 16. 실습 종료

증거를 모두 저장한 뒤에는 이 과제가 만든 컨테이너만 이름을 확인해 정리합니다.

```bash
docker ps -a --filter 'name=^/devlab-'
docker rm -f \
  devlab-ubuntu devlab-web devlab-bind \
  2>/dev/null || true
```

볼륨과 이미지는 평가 재현이 끝날 때까지 유지해도 됩니다. `docker system prune`, 전체 볼륨 삭제, 출처를 모르는 컨테이너의 강제 삭제는 사용하지 않습니다.

OrbStack 자체를 종료하려면:

```bash
orb stop
```

다음 실습 때는 `orb start` 후 `docker context show`와 `docker info`부터 다시 확인합니다.

## 17. 공식 참고 자료

- [OrbStack 다운로드와 현재 macOS 요구 사항](https://orbstack.dev/download)
- [OrbStack Quick start](https://docs.orbstack.dev/quick-start)
- [OrbStack 설치와 Docker context](https://docs.orbstack.dev/install)
- [OrbStack Docker containers](https://docs.orbstack.dev/docker/)
- [OrbStack CLI 사용법](https://docs.orbstack.dev/headless)
- [OrbStack 볼륨과 바인드 마운트](https://docs.orbstack.dev/docker/file-sharing)
- [OrbStack 컨테이너·이미지·볼륨 파일 보기](https://docs.orbstack.dev/features/native-files)
- [OrbStack FAQ](https://docs.orbstack.dev/faq)
- [Dockerfile 개요](https://docs.docker.com/build/concepts/dockerfile/)
- [Docker 포트 매핑](https://docs.docker.com/engine/network/port-publishing/)
- [Docker 바인드 마운트](https://docs.docker.com/engine/storage/bind-mounts/)
- [Docker 볼륨](https://docs.docker.com/engine/storage/volumes/)
