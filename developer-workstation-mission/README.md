# 내 컴퓨터에 개발자용 작업실 꾸미기

리눅스 CLI, Docker, Git/GitHub를 직접 사용해 재현 가능한 개발 워크스테이션을 구축하고, 명령과 실제 결과로 동작을 증명하는 40시간 입문 미션입니다.

| 분야 | 구분 | 학습시간 |
|---|---|---:|
| 입학연수 | 개발 입문 | 40시간 |

> **제출 전 필독**
>
> 이 README는 실행 가능한 **실습 안내서 겸 제출 문서 템플릿**입니다. 대괄호 안의 미완료 표시와 대문자로 된 사용자 값은 실제 수행 결과가 아닙니다. 각 명령을 본인 환경에서 직접 실행한 뒤 실제 출력과 스크린샷으로 교체해야 합니다. 예시 출력이나 다른 사람의 결과를 제출하지 않습니다.

- 제출 저장소: **<https://github.com/JmLeeRoom/ia-codyssey/tree/main/developer-workstation-mission>**
- 최종 수행일: **[PENDING — YYYY-MM-DD]**
- 학습자: **[PENDING — 공개 가능한 이름 또는 닉네임]**

## 1. 미션 목표

이 미션의 목표는 도구 설치 자체가 아니라 다음 흐름을 스스로 설명하고 재현하는 것입니다.

1. 터미널에서 경로, 파일, 디렉터리, 권한을 다룬다.
2. Docker 이미지로부터 격리된 컨테이너를 실행하고 상태를 관찰한다.
3. 직접 작성한 Dockerfile로 정적 웹 서버 이미지를 만든다.
4. 호스트 포트와 컨테이너 포트를 연결해 웹 서비스에 접속한다.
5. 바인드 마운트로 호스트 변경 사항이 즉시 반영되는지 확인한다.
6. 이름 있는 Docker 볼륨으로 컨테이너 삭제 후에도 데이터가 유지되는지 확인한다.
7. Git으로 로컬 이력을 관리하고 GitHub/VSCode로 원격 협업 환경을 연결한다.
8. 수행 과정과 트러블슈팅을 재현 가능한 기술 문서로 남긴다.

## 2. 가장 먼저 할 일

현재 프로젝트는 다른 자료와 섞지 않은 **독립 폴더**에서 진행합니다. 특히 상위 폴더에 다른 문서나 압축 파일이 있다면 상위 폴더에서 `git init` 또는 `git add .`를 실행하지 않습니다.

```bash
cd developer-workstation-mission
pwd
ls -la
chmod +x scripts/sanitize-log.sh scripts/pre-submit-check.sh
```

이후 모든 Docker 빌드와 Git 명령은 `README.md`와 `Dockerfile`이 보이는 이 폴더에서 실행합니다.

실습 중 결과를 기록할 때는 명령과 출력이 함께 남도록 `script`를 사용합니다. 원본에는 셸 프롬프트의 사용자명·호스트명·절대 경로가 들어갈 수 있으므로 Git에서 제외되는 `logs/raw/`에 먼저 저장합니다.

```bash
mkdir -p logs/raw
script logs/raw/00-session-example.txt
pwd
ls -la
exit
./scripts/sanitize-log.sh \
  logs/raw/00-session-example.txt \
  logs/00-session-example.txt
```

`exit`은 기록 세션을 끝냅니다. 마스킹 스크립트는 홈 경로와 일반적인 `user@host` 프롬프트만 치환하며 모든 민감정보를 찾는 도구는 아닙니다. 제출용 로그를 직접 열어 프롬프트, 절대 경로, 이메일, 토큰, ANSI 제어문자를 확인하고 필요한 부분은 `[USER]`, `[HOST]`, `[REDACTED]`로 바꿉니다. 로그인, 토큰 발급, 비밀번호 입력은 기록 세션 밖에서 진행합니다.

## 3. 40시간 학습 계획

| 구간 | 시간 | 학습 및 수행 내용 | 완료 증거 |
|---|---:|---|---|
| 준비와 보안 원칙 | 2시간 | 제출 구조, 증거 규칙, 민감정보 기준 이해 | 폴더 구조와 체크리스트 |
| 리눅스 경로·권한 이론 | 5시간 | 절대/상대 경로, `r/w/x`, 숫자 권한 | 개념 설명 |
| CLI 및 권한 실습 | 6시간 | 파일·디렉터리 조작, 권한 전후 비교 | 명령/출력 로그 |
| Docker 구조와 환경 점검 | 6시간 | 이미지/컨테이너, OrbStack 또는 Docker Engine | 버전·정보 로그 |
| Docker 기본 운영 | 5시간 | `hello-world`, Ubuntu, `attach`, `exec`, 로그·통계 | 운영 로그 |
| Dockerfile·웹·포트 | 6시간 | 커스텀 이미지, NGINX, `8080:80`, 브라우저 접속 | 빌드 로그와 화면 |
| 스토리지 | 4시간 | 바인드 마운트와 이름 있는 볼륨 | 변경·영속성 로그 |
| Git/GitHub/VSCode | 3시간 | 설정, 커밋, 원격 저장소, VSCode 로그인 | Git 로그와 화면 |
| 문서화·트러블슈팅·검수 | 3시간 | 사례 2건, 보안 검사, 최종 재현 점검 | 완성 README |
| **합계** | **40시간** |  |  |

## 4. 핵심 개념

### 4.1 한눈에 보는 원리

| 개념 | 설명 | 이 미션의 예 |
|---|---|---|
| 절대 경로 | 파일 시스템의 시작점부터 적은 전체 경로입니다. 현재 위치와 무관하게 같은 대상을 가리킵니다. | `/Users/student/developer-workstation-mission` |
| 상대 경로 | 현재 작업 디렉터리를 기준으로 해석하는 경로입니다. | `site/index.html`, `../other-folder` |
| Docker 이미지 | 애플리케이션과 실행에 필요한 파일을 담은 읽기 전용 템플릿입니다. | `workstation-web:1.0` |
| Docker 컨테이너 | 이미지로부터 만들어진 실행 인스턴스입니다. 같은 이미지로 여러 컨테이너를 만들 수 있습니다. | `devlab-web` |
| 격리 | 컨테이너별 프로세스·파일 시스템·네트워크 공간을 분리해 호스트와 다른 컨테이너의 영향을 줄입니다. | NGINX가 컨테이너 내부에서 실행됨 |
| 포트 매핑 | 호스트로 들어온 요청을 컨테이너 내부 포트로 전달합니다. | `127.0.0.1:8080` → 컨테이너 `80` |
| 바인드 마운트 | 특정 호스트 경로를 컨테이너 경로에 직접 연결합니다. 소스 수정 즉시 반영에 적합합니다. | `practice/bind-site` → `/usr/share/nginx/html` |
| Docker 볼륨 | Docker가 관리하는 저장 공간입니다. 컨테이너의 생명 주기와 분리되어 데이터를 유지합니다. | `devlab-data-날짜시간` |
| Git | 내 컴퓨터에서 변경 이력, 커밋, 브랜치를 관리하는 분산 버전 관리 도구입니다. | `git add`, `git commit` |
| GitHub | Git 저장소를 원격에 보관하고 공유·리뷰·협업하는 서비스입니다. | 공개 과제 저장소 |

### 4.2 파일 권한 읽는 법

권한 문자열 `-rwxr-xr-x`는 파일 종류 1자리와 권한 9자리로 구성됩니다.

```text
-+---+---+---+
| |소유자|그룹|기타|
+-+---+---+---+
| |rwx|r-x|r-x|
+-+---+---+---+
```

- `r`(read) = 4: 파일 내용 또는 디렉터리 목록을 읽는 권한
- `w`(write) = 2: 파일 내용을 수정하는 권한. 디렉터리에서 항목을 생성·삭제하려면 일반적으로 `w`와 경로 접근용 `x`가 함께 필요
- `x`(execute) = 1: 파일 실행 권한. 디렉터리에서는 내부 경로로 접근·통과하는 권한
- 세 숫자의 순서는 **소유자 / 그룹 / 기타 사용자**입니다.

| 표기 | 계산 | 결과 | 일반적인 용도 |
|---|---|---|---|
| `644` | `6=4+2`, `4=4`, `4=4` | `rw-r--r--` | 일반 텍스트 파일 |
| `755` | `7=4+2+1`, `5=4+1`, `5=4+1` | `rwxr-xr-x` | 공개적으로 접근 가능한 디렉터리·실행 파일 |
| `600` | `6=4+2`, `0`, `0` | `rw-------` | 소유자만 읽고 쓰는 파일 |
| `700` | `7=4+2+1`, `0`, `0` | `rwx------` | 소유자만 접근하는 디렉터리 |

### 4.3 `attach`, `exec`, 종료의 차이

| 동작 | 의미 | 주 프로세스에 미치는 영향 |
|---|---|---|
| `docker attach` | 컨테이너의 기존 주 프로세스(PID 1) 입출력에 연결 | 연결 상태에서 `exit`하거나 종료 신호를 보내면 컨테이너가 끝날 수 있음 |
| `docker exec` | 실행 중인 컨테이너 안에 새 프로세스를 실행 | 새 셸에서 `exit`해도 PID 1이 살아 있으면 컨테이너 유지 |
| `docker stop` | PID 1에 정상 종료 신호를 보낸 뒤 필요하면 강제 종료 | 컨테이너가 중지 상태가 됨 |
| `docker rm` | 중지된 컨테이너 메타데이터와 쓰기 계층 삭제 | 이름 있는 볼륨은 `-v`와 무관하게 유지되며 별도 `docker volume rm`이 필요. `-v`는 연결된 익명 볼륨 제거에 사용 |

## 5. 저장소 구조

이 미션은 제출 저장소 [`ia-codyssey`](https://github.com/JmLeeRoom/ia-codyssey)의 `developer-workstation-mission/` 서브폴더에 있습니다. 아래 구조의 `.`은 이 미션 폴더를 가리키며, 모든 명령의 기준 위치입니다.

```text
.
├── README.md
├── Dockerfile
├── compose.yaml
├── .dockerignore
├── .gitignore
├── nginx/
│   └── default.conf
├── site/
│   ├── index.html
│   └── styles.css
├── evidence/
│   ├── port-mapping-browser.png   # 직접 캡처 후 추가
│   └── vscode-github-link.png     # 직접 캡처 후 추가
├── logs/
│   ├── raw/                       # 원본 기록, Git 제외
│   └── *.txt                      # 검토·마스킹한 제출 로그
├── practice/                      # 실습 중 생성, Git 제외
└── scripts/
    ├── sanitize-log.sh
    └── pre-submit-check.sh
```

- `Dockerfile`: NGINX 기반 커스텀 이미지 정의
- `.dockerignore`: `Dockerfile`, `nginx/`, `site/`만 빌드 컨텍스트에 허용
- `nginx/default.conf`: `80` 포트, `/health`, 보안 헤더 설정
- `site/`: 이미지에 포함할 정적 웹 소스
- `evidence/`: 검토를 마친 제출용 스크린샷
- `logs/raw/`: 검토 전 원본 터미널 로그. `.gitignore`로 공개 저장소에서 제외
- `logs/*.txt`: `sanitize-log.sh` 실행 후 사람이 다시 검토한 제출용 로그
- `practice/`: CLI·마운트 실습용 임시 파일
- `compose.yaml`: 선택 보너스인 Compose 멀티 컨테이너 실행 설정

## 6. 전체 수행 체크리스트

완료 증거를 붙인 뒤에만 `[x]`로 변경합니다.

- [ ] **필수** 실행 환경 기록
- [ ] **필수** CLI 파일·디렉터리 조작
- [ ] **필수** 파일 1개와 디렉터리 1개의 권한 변경 전후 비교
- [ ] **필수** Docker 버전과 엔진 상태 점검
- [ ] **필수** `hello-world` 실행
- [ ] **필수** Ubuntu 컨테이너의 `attach`, `exec`, 종료 차이 관찰
- [ ] **필수** 이미지·컨테이너 목록, 로그, 리소스 통계 확인
- [ ] **필수** Dockerfile 기반 커스텀 이미지 빌드
- [ ] **필수** `8080:80` 포트 매핑과 `curl` 검증
- [ ] **필수** 주소창과 응답이 함께 보이는 브라우저 캡처
- [ ] **필수** 바인드 마운트 변경 전후 비교
- [ ] **필수** 컨테이너 삭제 전후 Docker 볼륨 영속성 비교
- [ ] **필수** Git 사용자 정보와 기본 브랜치 설정
- [ ] **필수** GitHub 공개 저장소와 VSCode 연동
- [ ] **필수** 트러블슈팅 2건 이상
- [ ] **필수** README 재현성·민감정보 최종 점검
- [ ] **선택** Docker Compose 멀티 컨테이너와 서비스 이름 통신

## 7. 증거 매트릭스

| ID | 요구사항 | 핵심 검증 명령 | 성공 기준 | 결과 위치 |
|---|---|---|---|---|
| E-01 | 실행 환경 | `uname`, `docker --version`, `docker info` | 호스트·클라이언트·서버 정보 출력 | [환경 로그](logs/01-environment.txt), [Docker 로그](logs/03-docker-basic.txt) |
| E-02 | CLI 조작 | `pwd`, `ls`, `mkdir`, `cp`, `mv`, `rm`, `cat`, `touch` | 모든 명령 정상 수행 | [CLI·권한 로그](logs/02-cli-permissions.txt) |
| E-03 | 권한 | `chmod`, `ls -ld` | 파일·디렉터리 모드 전후 변화 | [CLI·권한 로그](logs/02-cli-permissions.txt) |
| E-04 | 기본 Docker | `hello-world`, Ubuntu, `attach`, `exec` | 실행과 상태 차이 확인 | [Docker 기본 로그](logs/03-docker-basic.txt) |
| E-05 | Docker 운영 | `images`, `ps -a`, `logs`, `stats --no-stream` | 이미지·상태·로그·통계 출력 | [Docker 기본 로그](logs/03-docker-basic.txt) |
| E-06 | 커스텀 이미지 | `docker build`, `docker run` | 이미지와 컨테이너 실행 성공 | [웹 서버 로그](logs/04-web-server.txt) |
| E-07 | 포트 매핑 | `curl -i http://localhost:8080` | HTTP 200과 웹 콘텐츠 | [웹 서버 로그](logs/04-web-server.txt), [브라우저 증거](evidence/port-mapping-browser.png) |
| E-08 | 바인드 마운트 | 변경 전후 `curl`, `docker inspect` | 재빌드 없이 응답 변경, `Type=bind` | [바인드 마운트 로그](logs/05-bind-mount.txt) |
| E-09 | 볼륨 | 삭제 전후 `cat`, `sha256sum` | 같은 데이터와 체크섬, `Type=volume` | [볼륨 로그](logs/06-volume.txt) |
| E-10 | Git/GitHub | `git config --list`, `git remote -v` | `main`, 원격 URL, 동기화 상태 | [Git 로그](logs/07-git.txt), [VSCode/GitHub 증거](evidence/vscode-github-link.png) |
| E-11 | 트러블슈팅 | 진단·재검증 명령 | 사례 2건의 원인과 해결 확인 | [트러블슈팅](#17-트러블슈팅) |

## 8. Phase 0 — 실행 환경 준비 및 기록

### 8.1 환경 선택

#### 서울캠퍼스 macOS: OrbStack

시스템 정책상 `sudo` 권한이 제한된 경우 Docker 데몬을 직접 설치하거나 제어하지 않습니다. OrbStack 앱을 실행하면 Docker Engine과 CLI 연동이 준비됩니다.

```bash
open -a OrbStack
```

OrbStack이 없다면 공식 다운로드 페이지에서 앱을 내려받아 열거나, Homebrew가 이미 준비된 개인 Mac에서는 `brew install orbstack`을 사용할 수 있습니다. 교육장 Mac에서는 캠퍼스 설치 정책을 우선합니다.

#### 일반 Linux 또는 개인 PC

교육장이나 회사가 관리하는 PC에서는 임의 설치보다 제공된 Docker 환경과 관리자 지침을 우선합니다. 개인 Linux라면 배포판에 맞는 Docker 공식 설치 문서를 사용합니다. systemd 기반 Linux에서 Docker Engine이 이미 설치됐다면 다음처럼 상태를 확인할 수 있습니다.

```bash
systemctl is-active docker
```

Rootless Docker라면 사용자 서비스일 수 있습니다.

```bash
systemctl --user is-active docker
```

Docker 소켓 오류가 발생해도 `/var/run/docker.sock`에 `chmod 666`을 적용하지 않습니다. 관리자에게 권한 구성을 요청하거나 공식 Rootless Docker 절차를 확인합니다.

Git과 VSCode도 설치되어 있어야 합니다. `git --version`이 실패하면 Git 공식 설치 안내를, VSCode가 없다면 VSCode 공식 다운로드를 사용합니다. 설치 명령은 OS와 관리 정책마다 달라 이 문서에서 임의의 `sudo` 명령으로 고정하지 않습니다.

### 8.2 실행 명령

```bash
mkdir -p logs/raw
script logs/raw/01-environment.txt
date
pwd
uname -srm
printf 'SHELL=%s\n' "${SHELL:-unknown}"
if [ -n "${SHELL:-}" ]; then "$SHELL" --version 2>&1 | head -n 1; fi
printf 'TERM_PROGRAM=%s\n' "${TERM_PROGRAM:-unknown}"
git --version
case "$(uname -s)" in
  Darwin) sw_vers ;;
  Linux) cat /etc/os-release ;;
  *) printf '%s\n' 'Record the OS version with the platform command.' ;;
esac
exit
./scripts/sanitize-log.sh \
  logs/raw/01-environment.txt \
  logs/01-environment.txt
```

`uname -srm`은 커널·릴리스·아키텍처만 출력해 `uname -a`에 포함될 수 있는 호스트명 노출을 피합니다. `pwd`의 홈 경로와 일반적인 셸 프롬프트는 제출용 로그에서 `[HOME]`, `[USER]@[HOST]`로 마스킹합니다.

### 8.3 실제 환경

| 항목 | 실제 값 |
|---|---|
| OS / 버전 | [PENDING — 실제 값] |
| CPU 아키텍처 | [PENDING — `arm64` 또는 `x86_64` 등] |
| Shell / 버전 | [PENDING — 실제 값] |
| 터미널 | [PENDING — Terminal, iTerm2, VSCode Terminal 등] |
| Docker 실행 환경 | [PENDING — OrbStack 또는 Docker Engine/Desktop] |
| Docker 버전 | [PENDING — 실제 값] |
| Git 버전 | [PENDING — 실제 값] |

### 8.4 실제 출력

```text
[PENDING — 위 명령을 직접 실행한 뒤 핵심 출력을 붙여넣기]
```

성공 기준은 OS, 아키텍처, 셸 경로·버전, 터미널, Git 버전을 식별하고 공개 로그에서 사용자명과 호스트명을 제거한 것입니다. Docker 정보는 Phase 2에서 한 번만 수집합니다.

## 9. Phase 1 — 터미널 조작과 파일 시스템

### 9.1 파일·디렉터리 조작

프로젝트 루트에서 아래 명령을 순서대로 실행합니다.

```bash
script logs/raw/02-cli-permissions.txt
pwd
ls -la
DEVLAB_CLI_DIR="practice/cli-lab-$(date +%Y%m%d%H%M%S)"
printf 'CLI practice directory: %s\n' "$DEVLAB_CLI_DIR"
mkdir -p "$DEVLAB_CLI_DIR"
cd "$DEVLAB_CLI_DIR"
pwd
mkdir source
cd source
touch command-note.txt
printf '%s\n' 'developer workstation CLI practice' > command-note.txt
cat command-note.txt
cp command-note.txt command-note-copy.txt
ls -la
mv command-note-copy.txt renamed-note.txt
ls -la
rm renamed-note.txt
ls -la
cd ..
mkdir empty-directory
ls -la
rmdir empty-directory
ls -la
cd ../..
pwd
```

이 순서로 다음 요구사항을 한 번씩 명확하게 증명합니다.

| 요구 작업 | 사용 명령 |
|---|---|
| 현재 위치·숨김 파일 포함 목록 | `pwd`, `ls -la` |
| 디렉터리 생성·이동 | `mkdir`, `cd` |
| 빈 파일 생성·내용 기록·확인 | `touch`, `printf`, `cat` |
| 복사 | `cp` |
| 이름 변경 | `mv` |
| 파일·빈 디렉터리 삭제 | `rm`, `rmdir` |

### 9.2 권한 변경 전후 비교

아직 `script` 기록 세션 안에서 계속 실행합니다.

```bash
cd "$DEVLAB_CLI_DIR"
touch permission-file.txt
mkdir permission-directory
chmod 600 permission-file.txt
chmod 700 permission-directory
printf '%s\n' '--- BEFORE ---'
ls -ld permission-file.txt permission-directory
chmod 644 permission-file.txt
chmod 755 permission-directory
printf '%s\n' '--- AFTER ---'
ls -ld permission-file.txt permission-directory
cd ../..
exit
./scripts/sanitize-log.sh \
  logs/raw/02-cli-permissions.txt \
  logs/02-cli-permissions.txt
```

성공 기준:

- 파일이 `-rw-------`에서 `-rw-r--r--`로 바뀝니다.
- 디렉터리가 `drwx------`에서 `drwxr-xr-x`로 바뀝니다.
- 파일과 디렉터리 앞 문자는 각각 `-`, `d`입니다.

### 9.3 실제 출력과 해석

```text
[PENDING — CLI 명령과 권한 BEFORE/AFTER 실제 출력을 붙여넣기]
```

- 절대 경로로 확인한 대상: **[PENDING]**
- 같은 대상을 가리키는 상대 경로: **[PENDING]**
- 실제 실습 디렉터리: **[PENDING]**
- 권한 변경 결과 해석: **[PENDING — 본인의 말로 2~3문장]**

## 10. Phase 2 — Docker 설치 점검과 기본 운영

### 10.1 설치·엔진 점검

`docker --version`은 CLI 존재 여부를, `docker info`는 Docker Engine과 실제 통신이 되는지를 확인합니다.

```bash
script logs/raw/03-docker-basic.txt
docker --version
docker context ls
docker context show
DOCKER_ENDPOINT="$(docker context inspect "$(docker context show)" --format '{{.Endpoints.docker.Host}}')"
case "$DOCKER_ENDPOINT" in
  unix://*|npipe://*)
    echo "local Docker endpoint type confirmed"
    docker info --format 'Server={{.ServerVersion}} OS={{.OperatingSystem}} OSType={{.OSType}} Arch={{.Architecture}} Containers={{.Containers}} Images={{.Images}}'
    ;;
  *)
    echo "STOP: remote Docker endpoint detected; verify the context before continuing"
    exit 1
    ;;
esac
```

`ssh://` 또는 `tcp://` 같은 원격 endpoint가 감지되면 여기서 멈춥니다. 이후의 컨테이너·볼륨 삭제가 원격 서버에 적용될 수 있으므로 OrbStack 또는 로컬 Docker context를 선택한 뒤 다시 확인합니다. 존재를 확인하지 않은 context 이름을 추측해 변경하지 않습니다.

전체 `docker info`에는 환경에 따라 호스트명, 프록시, 레지스트리 정보 등이 포함될 수 있습니다. 과제 요구에 따라 로컬에서 전체 명령도 확인하되, 공개 README에는 위처럼 필요한 필드만 남기는 것이 안전합니다. `docker --version`만 성공하고 `docker info`가 실패하면 CLI만 있고 엔진은 실행되지 않는 상태일 수 있습니다.

### 10.2 `hello-world`와 이미지 확인

```bash
docker run --rm hello-world
docker pull ubuntu:24.04
docker image ls
```

확인할 점:

- `hello-world`가 클라이언트 → 데몬 → 이미지 다운로드 → 컨테이너 실행 흐름을 완료합니다.
- `docker pull`은 이미지를 내려받고, `docker image ls` 또는 `docker images`는 로컬 이미지 목록을 보여 줍니다.
- `--rm`을 사용한 `hello-world` 컨테이너는 종료 직후 자동 삭제되므로 `docker ps -a`에 남지 않는 것이 정상입니다.

### 10.3 Ubuntu 컨테이너에서 `attach` 관찰

아래 정리 명령은 이름이 정확히 `devlab-ubuntu`인 이 과제용 컨테이너만 대상으로 합니다.

```bash
docker rm -f devlab-ubuntu 2>/dev/null || true
docker run -dit --name devlab-ubuntu ubuntu:24.04 bash
docker ps --filter 'name=^/devlab-ubuntu$'
docker attach --detach-keys="ctrl-x" devlab-ubuntu
```

연결된 컨테이너 셸에서 다음을 실행합니다.

```bash
pwd
ls -la
printf 'attach shell PID=%s\n' "$$"
cat /proc/1/comm
```

`exit`을 입력하지 말고 **Ctrl-X**를 눌러 연결만 끊습니다. VSCode가 기본 Docker 분리 키인 `Ctrl-p`, `Ctrl-q`를 가로채는 경우를 피하기 위해 이번 명령에서 분리 키를 바꿨습니다. 분리 후 컨테이너가 계속 실행 중인지 확인합니다.

```bash
docker ps --filter 'name=^/devlab-ubuntu$'
```

### 10.4 Ubuntu 컨테이너에서 `exec` 관찰

```bash
docker exec -it devlab-ubuntu bash
```

새로 열린 컨테이너 셸에서 다음을 실행하고 `exit`합니다.

```bash
printf 'exec shell PID=%s\n' "$$"
printf 'PID 1 command: '
tr '\0' ' ' < /proc/1/cmdline
printf '\n'
exit
```

호스트 터미널로 돌아온 뒤 PID 1 컨테이너가 계속 실행되는지 확인합니다.

```bash
docker ps --filter 'name=^/devlab-ubuntu$'
docker exec devlab-ubuntu bash -lc 'echo "one-off exec command"; ls -la /tmp'
```

이제 `attach`로 PID 1 셸에 다시 연결하고 이번에는 셸에서 `exit`을 입력합니다.

```bash
docker attach --detach-keys="ctrl-x" devlab-ubuntu
```

연결된 컨테이너 셸:

```bash
echo "exiting PID 1 shell"
exit
```

호스트에서 종료 상태를 확인합니다.

```bash
docker ps -a --filter 'name=^/devlab-ubuntu$'
```

### 10.5 운영 명령

```bash
docker start devlab-ubuntu
docker logs devlab-ubuntu
docker stats --no-stream devlab-ubuntu
docker ps
docker stop devlab-ubuntu
docker ps -a --filter 'name=^/devlab-ubuntu$'
docker start devlab-ubuntu
docker exec devlab-ubuntu echo "container restarted"
docker stop devlab-ubuntu
docker images
docker ps -a
exit
./scripts/sanitize-log.sh \
  logs/raw/03-docker-basic.txt \
  logs/03-docker-basic.txt
```

`docker stats`는 기본적으로 계속 갱신되는 스트림이므로 제출 로그에는 `--no-stream`을 사용해 한 번의 결과만 남깁니다.

### 10.6 실제 출력과 관찰

```text
[PENDING — hello-world, 이미지 목록, Ubuntu 실행, logs, stats, stop/start의 핵심 실제 출력 붙여넣기]
```

- `attach`에서 분리한 직후 컨테이너 상태: **[PENDING]**
- `exec` 셸에서 `exit`한 직후 컨테이너 상태: **[PENDING]**
- PID 1 셸에서 `exit`한 직후 컨테이너 상태: **[PENDING]**
- 두 동작의 차이: **[PENDING — 본인의 말로 3~5문장]**
- `docker logs` 결과가 비어 있거나 적었던 이유: **[PENDING — 관찰한 경우 작성]**

## 11. Phase 3 — Dockerfile과 커스텀 웹 서버

### 11.1 선택한 베이스와 커스텀 포인트

이 프로젝트는 작은 정적 웹 서버에 적합한 안정 계열 `nginx:1.30-alpine`을 베이스 이미지로 사용합니다. `latest` 대신 버전 계열을 명시해 베이스가 예고 없이 큰 버전으로 바뀌는 범위를 줄였습니다.

| 파일 또는 설정 | 적용 내용 | 목적 |
|---|---|---|
| [`Dockerfile`](Dockerfile) | `FROM nginx:1.30-alpine` | 검증된 NGINX 실행 환경 재사용과 버전 계열 고정 |
| [`nginx/default.conf`](nginx/default.conf) | `listen 80`, `/health`, 헤더 설정 | 서비스 포트와 헬스 엔드포인트를 명시 |
| [`site/index.html`](site/index.html) | 미션 전용 한국어 페이지 | 기본 NGINX 화면이 아닌 커스텀 콘텐츠 증명 |
| [`site/styles.css`](site/styles.css) | 반응형 스타일 | 소스 디렉터리 전체가 이미지에 포함됨을 증명 |
| `HEALTHCHECK` | 컨테이너 내부 `/health` 요청 | 프로세스 존재뿐 아니라 HTTP 응답 상태 확인 |
| `LABEL` | 이미지 제목과 설명 | 이미지의 목적을 메타데이터로 기록 |

`EXPOSE 80`은 컨테이너가 사용할 포트를 문서화하는 이미지 메타데이터입니다. 이것만으로 호스트에 포트가 공개되지는 않으며, 실제 연결은 `docker run -p`가 만듭니다.

### 11.2 이미지 빌드

반드시 `Dockerfile`이 있는 프로젝트 루트에서 실행합니다.

```bash
script logs/raw/04-web-server.txt
pwd
test -f Dockerfile && echo "Dockerfile exists"
docker build -t workstation-web:1.0 .
docker image ls workstation-web
docker image inspect workstation-web:1.0 --format 'Id={{.Id}} Created={{.Created}}'
```

### 11.3 포트 매핑으로 실행

먼저 같은 이름의 이전 실습 컨테이너만 정리한 뒤 실행합니다.

```bash
docker rm -f devlab-web 2>/dev/null || true
docker run -d \
  --name devlab-web \
  -p 127.0.0.1:8080:80 \
  workstation-web:1.0
docker port devlab-web
docker ps --filter 'name=^/devlab-web$'
```

포트 표현의 의미:

```text
127.0.0.1 : 8080 : 80
호스트 주소   호스트   컨테이너
```

- 브라우저와 `curl`은 호스트의 `localhost:8080`에 접속합니다.
- Docker가 요청을 컨테이너의 NGINX `80` 포트로 전달합니다.
- `127.0.0.1`에만 바인딩해 같은 네트워크의 다른 기기에 불필요하게 공개하지 않습니다.
- 제시된 참고 예시의 `8080:5000`은 기본 NGINX 포트와 맞지 않습니다. NGINX 설정을 별도로 `5000`으로 바꾸지 않았다면 `8080:80`이 맞습니다.

### 11.4 HTTP와 상태 검증

컨테이너의 HTTP 소켓이 준비될 때까지 연결 거부를 최대 10회 재시도합니다.

```bash
curl --retry 10 --retry-delay 1 --retry-connrefused -fsS -i \
  http://localhost:8080/
curl --retry 10 --retry-delay 1 --retry-connrefused -fsS -i \
  http://localhost:8080/health
sleep 12
docker inspect devlab-web --format 'Status={{.State.Status}} Health={{.State.Health.Status}}'
docker logs --tail 20 devlab-web
docker stats --no-stream devlab-web
exit
./scripts/sanitize-log.sh \
  logs/raw/04-web-server.txt \
  logs/04-web-server.txt
```

성공 기준:

- `/` 응답 상태가 `HTTP/1.1 200 OK`이고 커스텀 페이지 내용이 포함됩니다.
- `/health` 응답 본문이 `ok`입니다.
- `docker inspect`의 상태가 `running`, 헬스 상태가 `healthy`입니다.
- `docker port`에서 `80/tcp`가 호스트 `127.0.0.1:8080`과 연결됩니다.

### 11.5 브라우저 접속 증거

1. 브라우저에서 `http://localhost:8080`을 엽니다.
2. **주소창의 `localhost:8080`과 커스텀 웹 화면이 한 장에 같이 보이도록** 캡처합니다.
3. 계정 프로필, 북마크, 다른 탭, 알림 등 불필요한 개인정보는 캡처 범위에서 제외합니다.
4. 파일을 `evidence/port-mapping-browser.png`로 저장합니다.
5. 아래 자리의 문장을 실제 이미지 링크로 교체합니다.

**[PENDING — 캡처 추가 후 `![포트 매핑 접속 성공](evidence/port-mapping-browser.png)`로 교체]**

### 11.6 실제 출력

```text
[PENDING — build, image ls, run, port, curl, health, logs, stats의 실제 핵심 출력 붙여넣기]
```

## 12. Phase 4 — 바인드 마운트 즉시 반영 검증

바인드 마운트용 콘텐츠는 이미지에 포함된 `site/`를 직접 덮어쓰지 않고 `practice/bind-site/`에서 별도로 만듭니다.

### 12.1 변경 전 파일과 컨테이너 생성

프로젝트 루트에서 실행합니다. `--mount`는 존재하지 않는 소스 경로를 오류로 알려 주므로 경로 오타를 발견하기 쉽습니다.

```bash
script logs/raw/05-bind-mount.txt
pwd
mkdir -p practice/bind-site
printf '%s\n' '<h1>Bind mount: BEFORE</h1>' > practice/bind-site/index.html
cat practice/bind-site/index.html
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

### 12.2 호스트 파일 변경 후 즉시 재확인

컨테이너 재시작이나 이미지 재빌드 없이 호스트 파일만 바꿉니다.

```bash
printf '%s\n' '<h1>Bind mount: AFTER</h1>' > practice/bind-site/index.html
cat practice/bind-site/index.html
curl --retry 3 --retry-delay 1 --retry-connrefused -fsS \
  http://localhost:8081/
docker exec devlab-bind cat /usr/share/nginx/html/index.html
docker ps --filter 'name=^/devlab-bind$'
exit
./scripts/sanitize-log.sh \
  logs/raw/05-bind-mount.txt \
  logs/05-bind-mount.txt
```

성공 기준:

- 첫 `curl`에는 `BEFORE`, 두 번째 `curl`에는 `AFTER`가 표시됩니다.
- 변경 사이에 `docker build`나 `docker restart`를 실행하지 않습니다.
- `docker inspect` 결과가 `Type=bind`, `RW=false`입니다.
- `readonly`는 컨테이너가 호스트 실습 파일을 수정하지 못하게 하지만, 호스트에서 바꾼 내용은 컨테이너에서 바로 보입니다.

이 절차는 macOS OrbStack과 Ubuntu 계열을 기준으로 합니다. SELinux enforcing 환경에서 403 또는 권한 오류가 나면 `getenforce`와 `docker logs devlab-bind`로 확인하고, 보안 정책을 끄지 말고 배포판 지침에 맞는 볼륨 레이블(`:Z` 등)을 트러블슈팅으로 적용합니다.

### 12.3 실제 출력과 결론

```text
[PENDING — inspect와 BEFORE/AFTER 실제 출력을 붙여넣기]
```

결론: **[PENDING — 바인드 마운트가 개발 중 소스 변경에 적합한 이유를 본인의 말로 작성]**

## 13. Phase 5 — Docker 볼륨 영속성 검증

바인드 마운트와 달리 이름 있는 볼륨의 실제 저장 경로는 Docker가 관리합니다. 핵심은 첫 번째 컨테이너를 **삭제한 뒤**, 같은 볼륨을 연결한 두 번째 컨테이너가 데이터를 읽는지 확인하는 것입니다.

기존 볼륨의 데이터로 잘못 성공 판정을 하지 않도록 실행 시각이 포함된 새 볼륨 이름을 만듭니다. 아래 블록은 변수 값이 유지되도록 같은 터미널 세션에서 연속 실행합니다.

### 13.1 첫 번째 컨테이너에서 데이터 생성

```bash
script logs/raw/06-volume.txt
DEVLAB_VOLUME="devlab-data-$(date +%Y%m%d%H%M%S)"
printf 'Volume name: %s\n' "$DEVLAB_VOLUME"
docker volume create "$DEVLAB_VOLUME"
docker volume ls --filter "name=$DEVLAB_VOLUME"
docker rm -f devlab-volume-before 2>/dev/null || true
docker run -d \
  --name devlab-volume-before \
  --mount "type=volume,source=$DEVLAB_VOLUME,target=/data" \
  ubuntu:24.04 \
  sleep infinity
docker exec devlab-volume-before bash -lc \
  'printf "%s\n" "volume-persistence-ok" > /data/proof.txt && cat /data/proof.txt && sha256sum /data/proof.txt'
docker inspect devlab-volume-before \
  --format '{{range .Mounts}}Type={{.Type}} Name={{.Name}} Destination={{.Destination}} RW={{.RW}}{{println}}{{end}}'
```

### 13.2 첫 번째 컨테이너 삭제

```bash
docker rm -f devlab-volume-before
docker ps -a --filter 'name=^/devlab-volume-before$'
```

필터 결과에 컨테이너 행이 없으면 삭제가 확인된 것입니다. 컨테이너만 삭제했으며 `docker volume rm`은 실행하지 않습니다.

### 13.3 두 번째 컨테이너에서 같은 데이터 확인

```bash
docker run --rm \
  --name devlab-volume-after \
  --mount "type=volume,source=$DEVLAB_VOLUME,target=/data,readonly" \
  ubuntu:24.04 \
  bash -lc 'cat /data/proof.txt && sha256sum /data/proof.txt'
docker volume inspect "$DEVLAB_VOLUME" \
  --format 'Name={{.Name}} Driver={{.Driver}}'
exit
./scripts/sanitize-log.sh \
  logs/raw/06-volume.txt \
  logs/06-volume.txt
```

성공 기준:

- 첫 번째와 두 번째 컨테이너에서 모두 `volume-persistence-ok`가 출력됩니다.
- 삭제 전후 `sha256sum` 값이 같습니다.
- 첫 번째 컨테이너가 삭제된 뒤에도 `docker volume inspect`가 성공합니다.
- 마운트 검사 결과가 `Type=volume`입니다.

### 13.4 실제 출력과 결론

- 이번 실습의 실제 볼륨 이름: **[PENDING]**

```text
[PENDING — 볼륨 생성, Type=volume, 첫 컨테이너 데이터/체크섬, 삭제 확인, 두 번째 컨테이너 데이터/체크섬 붙여넣기]
```

결론: **[PENDING — 컨테이너와 볼륨의 생명 주기가 분리되는 의미를 본인의 말로 작성]**

증거 수집이 끝날 때까지 볼륨을 유지합니다. 나중에 삭제하려면 먼저 정확한 이름을 출력해 확인한 뒤 해당 볼륨 하나만 제거합니다.

```bash
docker volume ls --filter name=devlab-data-
```

목록에서 본인이 만든 정확한 이름을 확인한 경우에만 `docker volume rm <정확한 볼륨 이름>` 형식으로 삭제합니다.

## 14. Phase 6 — Git 설정과 로컬 버전 관리

### 14.1 사용자 정보와 기본 브랜치

사용자 정보는 다른 프로젝트의 커밋에 영향을 주지 않도록 **이 저장소에만**(`--global` 없이) 설정합니다. 개인 이메일 노출을 피하기 위해 GitHub **Settings → Emails**에 표시되는 `noreply` 주소를 사용합니다.

```bash
script logs/raw/07-git.txt
git --version
git config --global init.defaultBranch main
git config user.name "JmLeeRoom"
git config user.email "101026074+JmLeeRoom@users.noreply.github.com"
git config --list | grep -E '^(user\.name|user\.email|init\.defaultbranch)='
```

`git config --list`의 전체 결과에는 프록시나 인증 도우미 관련 설정이 있을 수 있으므로, 제출 문서에는 과제에서 요구하는 세 항목만 필터링해 기록합니다.

### 14.2 저장소 구조와 위치 확인

이 미션은 Codyssey 제출 저장소 [`ia-codyssey`](https://github.com/JmLeeRoom/ia-codyssey)의 **서브폴더**로 관리합니다. 저장소를 먼저 `clone`하고 미션 폴더를 그 안으로 옮겼기 때문에 `git init`은 실행하지 않습니다.

```text
ia-codyssey/                           ← Git 저장소 루트
├── README.md                          ← 미션 목차
└── developer-workstation-mission/     ← 이 미션 (아래 명령의 기준 위치)
```

Git 명령은 저장소 안이면 어느 위치에서도 동작하므로, 모든 작업은 계속 미션 폴더에서 실행합니다.

```bash
pwd
test -f README.md && test -f Dockerfile && echo "mission folder confirmed"
git rev-parse --show-toplevel
git branch --show-current
git remote -v
git status --short
exit
./scripts/sanitize-log.sh \
  logs/raw/07-git.txt \
  logs/07-git.txt
```

기록 세션을 완전히 닫은 다음에만 파일을 stage합니다. 열려 있는 로그를 먼저 stage하면 이후 기록이 커밋에 포함되지 않아 작업 트리가 다시 변경 상태가 됩니다.

### 14.3 최초 보안 검사와 로컬 커밋

Phase 0~5의 실제 출력과 포트 매핑 스크린샷을 README에 반영하고 제출용 로그를 직접 검토한 뒤 실행합니다.

```bash
chmod +x scripts/sanitize-log.sh scripts/pre-submit-check.sh
git add \
  README.md Dockerfile compose.yaml .dockerignore .gitignore \
  nginx site evidence logs scripts
git status --short
git diff --cached --stat
./scripts/pre-submit-check.sh --security-only
git diff --cached
git commit -m "chore: add developer workstation lab"
git log -1 --oneline
```

`--security-only` 검사는 최초 공개 전 대표적인 토큰·개인키 패턴과 Git stage 내용을 확인합니다. 스크린샷 내부 문자열은 검사하지 못하므로 직접 확대해 봅니다. 전체 `git diff --cached`는 기록 세션 밖에서 검토해, 민감정보를 발견했을 때 그 내용이 로그에 다시 저장되지 않도록 합니다.

### 14.4 실제 출력

```text
[PENDING — 필터링한 git config, main 브랜치, status, commit, log 실제 출력 붙여넣기]
```

## 15. Phase 7 — GitHub 및 VSCode 연동

### 15.1 VSCode에서 로그인하고 저장소 게시

GitHub 웹에서 공개 저장소 [`ia-codyssey`](https://github.com/JmLeeRoom/ia-codyssey)를 먼저 만들고 `clone`했으므로 `origin`은 이미 연결돼 있습니다. VSCode의 **Publish to GitHub**는 저장소를 새로 만드는 기능이므로 **중복 실행하지 않습니다.** 남은 작업은 push 인증을 위한 GitHub 로그인입니다.

```bash
git remote -v      # origin이 이미 등록돼 있는지 먼저 확인
```

VSCode에서 계정을 연결합니다.

1. VSCode에서 저장소 루트(`ia-codyssey`) 폴더를 엽니다. **File → Open Folder**를 사용하거나 터미널에서 `code ~/ia-codyssey`를 실행합니다.
2. 왼쪽 아래 **계정 아이콘 → Sign in with GitHub**를 선택합니다.
3. 브라우저에서 GitHub 로그인 후 **Authorize Visual Studio Code**를 승인하고 VSCode로 돌아옵니다.
4. **Source Control**(`Ctrl+Shift+G`)에서 변경 사항을 확인하고 **Sync / Push**를 실행합니다. 인증은 VSCode가 처리하므로 터미널에 토큰을 입력하지 않습니다.
5. 터미널에서 push 하려면 아래를 사용합니다.

```bash
git push -u origin main
```

원격 URL에 토큰이나 비밀번호를 넣지 않습니다(`https://토큰@github.com/...` 형태 금지). 인증 정보는 Git 히스토리에 영구히 남습니다.

> **VSCode Remote-SSH 환경 주의**
>
> 이 미션은 로컬 PC의 VSCode가 SSH로 원격 서버에 접속한 상태에서 수행했습니다. 서버에는 GUI가 없으므로(`DISPLAY` 미설정) 서버 터미널에서 브라우저를 여는 인증은 동작하지 않습니다. GitHub 로그인은 **로컬 VSCode 창에서** 진행되고 브라우저도 로컬 PC에서 열리며, 인증 결과는 VSCode가 SSH 채널로 원격 Git에 전달합니다.
>
> 같은 원리로 포트 매핑 접속 확인도 VSCode의 포트 포워딩을 사용합니다. 서버에서 `-p 127.0.0.1:8080:80`으로 실행하면 로컬 PC 브라우저의 `http://localhost:8080`으로 접속됩니다. 자동 포워딩이 안 되면 VSCode 하단 **PORTS → Forward a Port**에 `8080`을 추가합니다.

### 15.2 연동 결과 기록과 증거

최초 게시가 끝나면 Git 기록 세션을 이어서 원격 상태를 수집합니다.

```bash
script -a logs/raw/07-git.txt
git remote -v
git branch --show-current
git status --short --branch
git log -1 --oneline
exit
./scripts/sanitize-log.sh \
  logs/raw/07-git.txt \
  logs/07-git.txt
```

- `git remote -v`에 의도한 GitHub 저장소만 표시됩니다.
- 현재 브랜치는 `main`입니다.
- `git status --short --branch`가 원격 추적 브랜치를 보여 줍니다.
- VSCode Source Control 화면과 연결된 GitHub 저장소를 확인할 수 있습니다.

VSCode와 GitHub 연결 상태를 캡처하되 토큰, 인증 코드, 이메일, 불필요한 계정 정보는 제외하고 `evidence/vscode-github-link.png`로 저장합니다.

- 실제 GitHub 저장소: **<https://github.com/JmLeeRoom/ia-codyssey/tree/main/developer-workstation-mission>**
- VSCode/GitHub 증거: **[PENDING — 캡처 추가 후 `![VSCode GitHub 연동 성공](evidence/vscode-github-link.png)`로 교체]**

### 15.3 실제 출력

```text
[PENDING — remote, branch, status, log 실제 출력 붙여넣기. 이메일은 필요하면 일부 마스킹]
```

### 15.4 최종 증거 커밋과 푸시

다음 항목을 먼저 README에 반영합니다.

1. 실제 GitHub URL과 Git/원격 명령 출력
2. `evidence/vscode-github-link.png` 이미지 링크
3. 모든 필수 실제 출력과 트러블슈팅 2건
4. 전체 수행 체크리스트의 완료 표시
5. 보너스를 하지 않았다면 보너스 결과 자리표시자 삭제

그다음 최종 증거를 stage하고 전체 검사를 실행합니다.

```bash
git add README.md evidence logs scripts
./scripts/pre-submit-check.sh
git diff --cached --stat
git diff --cached
git commit -m "docs: add execution evidence"
git push
git status --short --branch
./scripts/pre-submit-check.sh
```

첫 번째 전체 검사는 아직 stage된 변경 때문에 작업 트리 경고가 날 수 있지만 필수 실패는 없어야 합니다. 커밋·푸시 후 두 번째 검사는 필수 실패가 0건이고 작업 트리가 깨끗해야 합니다. GitHub 웹페이지에서 최종 README, 로그, 두 스크린샷이 모두 보이는지 다시 확인합니다.

## 16. 재현 방법

평가자는 다음 최소 절차로 커스텀 웹 서버를 재현할 수 있습니다.

```bash
git clone https://github.com/JmLeeRoom/ia-codyssey.git
cd ia-codyssey/developer-workstation-mission
docker build -t workstation-web:1.0 .
docker run -d \
  --name devlab-web-review \
  -p 127.0.0.1:8080:80 \
  workstation-web:1.0
curl --retry 10 --retry-delay 1 --retry-connrefused -fsS -i \
  http://localhost:8080/
curl --retry 10 --retry-delay 1 --retry-connrefused -fsS -i \
  http://localhost:8080/health
docker rm -f devlab-web-review
```

개인 PC에 종속될 수 있는 부분:

- 저장소의 절대 경로는 사람마다 다르므로 바인드 마운트에서 `$PWD`를 사용합니다.
- 호스트 `8080` 포트가 이미 사용 중이면 `8082:80`처럼 **호스트 쪽 숫자만** 바꾸고 문서와 캡처에도 실제 포트를 기록합니다.
- Apple Silicon과 x86_64 모두 지원하는 공식 다중 아키텍처 이미지를 사용합니다. 실제 아키텍처 오류가 확인된 경우에만 `--platform`을 추가하고 이유를 트러블슈팅에 남깁니다.
- 서울캠퍼스 macOS에서는 Docker 데몬을 직접 제어하지 않고 OrbStack 앱을 실행합니다.

## 17. 트러블슈팅

실제로 겪은 문제를 우선 기록합니다. 문제가 없었다면 아래처럼 안전한 실패를 직접 재현할 수 있지만, 반드시 **“학습 목적으로 의도적으로 재현”**이라고 사실대로 표시하고 수업의 인정 기준도 확인합니다. 오류 메시지와 해결 후 재검증 결과는 본인이 실행한 실제 출력이어야 합니다.

### TS-01: 존재하지 않는 바인드 마운트 소스

- 구분: **[PENDING — 실제 오류 / 학습 목적 재현]**
- 발생 환경·시각: **[PENDING]**
- 문제 현상: **[PENDING]**
- 원인 가설: **[PENDING]**

안전한 재현과 진단:

```bash
DEVLAB_MISSING_DIR="$PWD/practice/intentionally-missing-$(date +%Y%m%d%H%M%S)"
test ! -e "$DEVLAB_MISSING_DIR" && echo "source path is absent"
docker run --rm \
  --mount "type=bind,source=$DEVLAB_MISSING_DIR,target=/data" \
  ubuntu:24.04 \
  ls -la /data
pwd
test -d "$DEVLAB_MISSING_DIR" || echo "bind source directory does not exist"
```

올바른 소스 경로를 만든 뒤 같은 형태로 재검증합니다.

```bash
mkdir -p "$DEVLAB_MISSING_DIR"
printf '%s\n' 'bind-source-fixed' > "$DEVLAB_MISSING_DIR/proof.txt"
docker run --rm \
  --mount "type=bind,source=$DEVLAB_MISSING_DIR,target=/data,readonly" \
  ubuntu:24.04 \
  cat /data/proof.txt
```

- 확인 과정과 확정 원인: **[PENDING]**
- 해결 방법: **[PENDING]**
- 재검증 결과:

```text
[PENDING — 실패 메시지와 해결 후 실제 출력]
```

- 재발 방지: **[PENDING — 예: 실행 전 `pwd`, `test -d` 확인]**

### TS-02: 호스트 포트 중복

- 구분: **[PENDING — 실제 오류 / 학습 목적 재현]**
- 발생 환경·시각: **[PENDING]**
- 문제 현상: **[PENDING]**
- 원인 가설: **[PENDING]**

실패 조건을 확실히 만들기 위해 이 실습 전용 컨테이너가 먼저 `18080` 포트를 점유하게 합니다. 두 컨테이너 모두 `-d`로 실행하므로 포트가 예상과 달리 비어 있어도 터미널을 무기한 점유하지 않습니다.

```bash
docker rm -f devlab-port-holder devlab-port-conflict 2>/dev/null || true
docker run -d \
  --name devlab-port-holder \
  -p 127.0.0.1:18080:80 \
  workstation-web:1.0
docker run -d --rm \
  --name devlab-port-conflict \
  -p 127.0.0.1:18080:80 \
  workstation-web:1.0
docker ps --format 'table {{.Names}}\t{{.Ports}}'
```

점유 컨테이너를 임의로 종료하는 대신 새 컨테이너의 호스트 포트를 `18081`로 바꿔 해결합니다.

```bash
docker rm -f devlab-port-resolved 2>/dev/null || true
docker run -d \
  --name devlab-port-resolved \
  -p 127.0.0.1:18081:80 \
  workstation-web:1.0
curl --retry 10 --retry-delay 1 --retry-connrefused -fsS -i \
  http://localhost:18081/health
docker rm -f devlab-port-holder devlab-port-conflict devlab-port-resolved 2>/dev/null || true
```

- 확인 과정과 확정 원인: **[PENDING]**
- 해결 방법: **[PENDING]**
- 재검증 결과:

```text
[PENDING — 18080 포트 할당 실패와 18081 성공 실제 출력]
```

- 재발 방지: **[PENDING — 예: 실행 전 `docker ps`와 사용 포트 확인]**

### 17.1 추가 진단표

| 현상 | 우선 가설 | 확인 | 안전한 해결 방향 |
|---|---|---|---|
| `Cannot connect to the Docker daemon` | OrbStack/Engine 미실행 또는 context 오류 | `docker context ls`, `docker info` | 앱 실행, 실제 context 확인, 관리자 지침 준수 |
| Docker 소켓 `permission denied` | 사용자 권한 구성 문제 | `docker info`, 관리자 정책 확인 | 소켓 `chmod 666` 금지, 관리자 또는 Rootless 구성 검토 |
| 컨테이너 이름 충돌 | 같은 이름의 컨테이너 존재 | `docker ps -a --filter name=...` | 본인 실습 컨테이너인지 확인 후 삭제하거나 새 이름 사용 |
| `curl` 연결 실패 | 컨테이너 중지·포트 오기 | `docker ps`, `docker port`, `docker logs` | 상태와 `8080:80` 순서 확인 |
| 바인드 변경 미반영 | 다른 호스트 경로 마운트 | `pwd`, `docker inspect`의 `Mounts` | 정확한 `$PWD` 경로로 컨테이너 재생성 |
| SELinux 환경의 마운트 403 | 호스트 파일 레이블 불일치 | `getenforce`, `docker logs` | 정책을 끄지 말고 배포판 지침에 맞는 `:Z` 레이블 검토 |
| 볼륨 데이터 없음 | 두 컨테이너가 다른 볼륨 사용 | 볼륨 이름 출력, `docker inspect` | 같은 이름 있는 볼륨 연결, `down -v` 사용 금지 |

## 18. 선택 보너스 — Docker Compose

[`compose.yaml`](compose.yaml)은 웹 서버와 상태 확인용 `probe` 두 서비스를 같은 기본 네트워크에서 실행합니다. `probe`는 호스트 포트가 아니라 Compose 서비스 이름 `web`으로 접속하므로 서비스 디스커버리를 확인할 수 있습니다.

수동으로 실행한 `devlab-web`이 `8080`을 쓰고 있다면 먼저 본인 실습 컨테이너인지 확인하고 중지합니다.

```bash
docker compose version
docker ps --filter 'name=^/devlab-web$'
docker stop devlab-web 2>/dev/null || true
docker compose config
docker compose up -d --build
docker compose ps
docker compose logs --tail 20
docker compose exec probe wget -qO- http://web/health
curl --retry 10 --retry-delay 1 --retry-connrefused -fsS -i \
  http://localhost:8080/health
docker compose down
```

호스트 포트를 설정으로 분리한 효과는 다음처럼 확인할 수 있습니다.

```bash
WORKSTATION_HOST_PORT=8082 docker compose up -d
curl --retry 10 --retry-delay 1 --retry-connrefused -fsS -i \
  http://localhost:8082/health
docker compose ps
docker compose logs --tail 20
docker compose down
```

- `up`: 정의된 서비스 생성·실행
- `ps`: Compose 프로젝트 컨테이너 상태 확인
- `logs`: 서비스 로그 확인
- `down`: 컨테이너와 기본 네트워크 종료·삭제

볼륨 증거가 필요한 프로젝트에서는 의미를 확인하지 않고 `docker compose down -v`를 실행하지 않습니다.

보너스 실제 결과:

```text
[PENDING — 보너스를 수행한 경우에만 실제 출력 기록. 수행하지 않으면 이 블록과 체크 항목을 삭제]
```

## 19. 보안 및 개인정보 보호

### 19.1 공개 저장소에 포함하지 않을 것

- GitHub Personal Access Token, API 토큰, 비밀번호, 인증 코드
- `.env` 실제 파일과 자격 증명 파일
- SSH 개인키 (`id_rsa`, `id_ed25519`, `*.pem`, `*.key`)
- `~/.docker/config.json` 내용
- `gh auth token`, 전체 `env`, `printenv`, `set` 출력
- 토큰이 포함된 Git remote URL
- 검토하지 않은 전체 셸 기록
- 계정 프로필, 이메일, 내부 호스트명, 사설 IP 등이 불필요하게 보이는 스크린샷

SSH 보너스를 수행한다면 GitHub에는 `.pub` 공개키만 등록하고 개인키는 절대 열람·캡처·커밋하지 않습니다.

### 19.2 제출 전 자동·수동 검사

검사 스크립트는 필수 파일, 남은 자리표시자, 필수 로그·스크린샷, Git 추적 상태, 대표적인 토큰·개인키 패턴을 확인합니다. 값이 의심되더라도 파일명만 출력합니다.

```bash
chmod +x scripts/sanitize-log.sh scripts/pre-submit-check.sh
./scripts/pre-submit-check.sh --security-only
./scripts/pre-submit-check.sh
```

- `--security-only`: 최초 공개 전에 필수 소스, 독립 Git 루트, `main`, 작업 파일과 stage의 대표 비밀 패턴을 검사합니다.
- 인자 없음: 최종 제출 전에 자리표시자, 체크리스트, 모든 증거, `origin`까지 검사합니다.

실습 전에는 미완료 표시와 이미지 누락이 있으므로 전체 검사 실패가 정상입니다. 제출 직전에는 모든 실패를 해결하고 남은 경고를 직접 검토합니다.

스크립트로 이미지 내부 텍스트는 검사할 수 없습니다. PNG/JPG 파일은 확대해 눈으로 확인하고, 마스킹이 필요하면 흐림 효과보다 내용을 완전히 가리는 불투명 처리를 사용합니다.

커밋 직전에는 다음도 확인합니다.

```bash
git status --short
git diff
git diff --cached
git remote -v
```

비밀정보가 이미 커밋되거나 푸시되었다면 파일에서 지우는 것만으로 해결되지 않습니다. 먼저 노출된 토큰·키를 폐기하고 재발급한 뒤, 필요한 경우 Git 기록에서 제거합니다.

## 20. 선택적 정리

증거를 모두 저장한 뒤 이 미션이 만든 컨테이너만 정리할 수 있습니다.

```bash
docker ps -a --filter 'name=^/devlab-'
docker rm -f \
  devlab-ubuntu devlab-web devlab-bind \
  devlab-port-holder devlab-port-conflict devlab-port-resolved \
  2>/dev/null || true
```

이미지와 볼륨은 재현 검토가 끝날 때까지 유지하는 편이 좋습니다. `docker system prune`, 전체 볼륨 삭제, 이름을 확인하지 않은 강제 삭제는 사용하지 않습니다.

## 21. 최종 제출 체크

최종 상태는 6절의 한 체크리스트에서만 관리합니다. 제출 직전에는 아래 네 가지 게이트를 순서대로 통과합니다.

1. `./scripts/pre-submit-check.sh`에서 실패가 0건인지 확인합니다.
2. `git status --short --branch`에 미커밋 파일이 없고 `main`이 원격을 추적하는지 확인합니다.
3. GitHub에서 README의 모든 증거 링크와 두 PNG가 열리는지 확인합니다.
4. 로그아웃 상태 또는 시크릿 창에서 저장소 URL을 열어 공개 접근 여부를 확인합니다.

## 22. 공식 참고 자료

- [OrbStack Quick start](https://docs.orbstack.dev/quick-start)
- [Docker Engine 설치](https://docs.docker.com/engine/install/)
- [Docker — Dockerfile overview](https://docs.docker.com/build/concepts/dockerfile/)
- [Docker — Port publishing and mapping](https://docs.docker.com/engine/network/port-publishing/)
- [Docker — Bind mounts](https://docs.docker.com/engine/storage/bind-mounts/)
- [Docker — Volumes](https://docs.docker.com/engine/storage/volumes/)
- [Docker — `docker attach`](https://docs.docker.com/reference/cli/docker/container/attach/)
- [Docker — `docker exec`](https://docs.docker.com/reference/cli/docker/container/exec/)
- [Docker — `docker stats`](https://docs.docker.com/reference/cli/docker/container/stats/)
- [Docker — `docker rm`](https://docs.docker.com/reference/cli/docker/container/rm/)
- [Docker Compose file reference](https://docs.docker.com/reference/compose-file/)
- [Docker Official Image — NGINX](https://hub.docker.com/_/nginx)
- [Docker Official Image — Alpine](https://hub.docker.com/_/alpine)
- [Git 설치](https://git-scm.com/downloads)
- [Git — `git config`](https://git-scm.com/docs/git-config)
- [VSCode 다운로드](https://code.visualstudio.com/download)
- [VSCode — Working with GitHub](https://code.visualstudio.com/docs/sourcecontrol/github)
