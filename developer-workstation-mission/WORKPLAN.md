# 실행 계획서 — 이 PC에서 미션을 끝내는 순서

이 문서는 **작업자 본인을 위한 실행 안내서**입니다. 제출 산출물은 [README.md](README.md) 하나이며, 이 문서는 "무엇이 남았고 어떤 순서로 하면 되는지"만 정리합니다.

- 작성일: 2026-07-29 (2026-07-29 저장소 연동 반영)
- 대상 폴더: `/home/jmlee/ia-codyssey/developer-workstation-mission`
- 제출 저장소: <https://github.com/JmLeeRoom/ia-codyssey> (서브폴더 구조)
- 실행 환경: **VSCode Remote-SSH** — VSCode는 로컬 PC, 코드·Docker·Git은 원격 서버
- 제출물과의 관계: 이 파일은 [README.md](README.md) §14.3의 `git add` 목록에 없으므로 **명시적으로 추가하지 않는 한 저장소에 올라가지 않습니다.** 제출 전에 지워도 되고 그냥 둬도 됩니다.

---

## 1. 지금 상태

뼈대는 이미 완성돼 있습니다. 남은 일은 **코드 작성이 아니라 "직접 실행 → 로그 캡처 → README의 `[PENDING]` 채우기 → GitHub 푸시"** 입니다.

| 구분 | 상태 | 비고 |
|---|---|---|
| [Dockerfile](Dockerfile) | ✅ 완성 | `nginx:1.30-alpine` + LABEL/HEALTHCHECK/EXPOSE |
| [nginx/default.conf](nginx/default.conf), [site/](site/) | ✅ 완성 | `/health` 엔드포인트 포함 |
| [compose.yaml](compose.yaml) | ✅ 완성 | 보너스(멀티 컨테이너)용 |
| [README.md](README.md) (1137줄) | ✅ 틀 작성됨 | 개념·명령·트러블슈팅 골격 |
| [scripts/](scripts/) 2개 | ✅ 실행 권한 부여됨 | 서브폴더 구조 대응 수정 완료 |
| Git 저장소 · `origin` 연결 | ✅ 완료 | `ia-codyssey` clone, `main` 추적, 로컬 커밋 1개 |
| GitHub push | ❌ 미완료 | VSCode 로그인 후 Sync (Phase 7) |
| `logs/*.txt` 7개 | ❌ 없음 | Phase 0~7에서 생성 |
| `evidence/*.png` 2개 | ❌ 없음 | **직접 캡처해야 함** |
| README `[PENDING]` | ❌ 48곳 미기입 | 실제 출력으로 교체 |
| README 체크리스트 | ❌ 17개 미체크 | 증거 붙인 뒤 `[x]` |

---

## 2. 환경 확인 결과 (검증 완료)

미션 원문은 서울캠퍼스 macOS + OrbStack 기준이지만, **이 PC는 Ubuntu + Docker Engine 네이티브**라 OrbStack이 필요 없습니다. README §8.1의 "일반 Linux" 경로를 따르면 됩니다.

아래 값은 실제로 확인한 것이므로 **README §8.3 표에 그대로 옮겨 적으면 됩니다.**

| 항목 | 실제 값 |
|---|---|
| OS / 버전 | Ubuntu 24.04.3 LTS (커널 `Linux 6.17.0-14-generic`) |
| CPU 아키텍처 | `x86_64` |
| Shell / 버전 | `/bin/bash`, GNU bash 5.2.21(1)-release |
| 터미널 | VSCode 통합 터미널 (실제 사용 환경에 맞게 기록) |
| Docker 실행 환경 | Docker Engine (Ubuntu 네이티브, `sudo` 불필요) |
| Docker 버전 | Docker version 29.3.0, build 5927d80 / Server 29.3.0 |
| Git 버전 | git version 2.43.0 |

사전 점검 결과:

```text
docker context   default → unix:///var/run/docker.sock   (로컬 소켓 ✅)
호스트 포트      8080, 8081 모두 비어 있음               ✅
필수 도구        script(util-linux 2.39.3), curl 설치됨   ✅
베이스 이미지    nginx:1.30-alpine, ubuntu:24.04, alpine:3.23 모두 pull 가능 ✅
gh CLI           미설치 → GitHub 연동은 VSCode 경로 사용 (미션 요구사항과 일치)
```

---

## 3. 시작 전 준비 (1회)

```bash
cd /home/jmlee/ia-codyssey/developer-workstation-mission
pwd
ls -la
mkdir -p logs/raw practice
```

`chmod +x scripts/*.sh`는 이미 적용돼 있습니다.

각 Phase의 공통 패턴은 다음과 같습니다.

```text
script logs/raw/NN-이름.txt   →  (명령 실행)  →  exit  →  ./scripts/sanitize-log.sh 원본 제출본
                                                              ↓
                                            제출 로그를 눈으로 재검토 후 README에 붙여넣기
```

`sanitize-log.sh`는 홈 경로와 `user@host` 프롬프트만 치환합니다. **만능이 아니므로** 마스킹 후 로그를 직접 열어 이메일·절대경로·토큰·ANSI 제어문자를 확인하세요. 로그인이나 토큰 발급은 반드시 `script` 세션 **밖에서** 합니다.

---

## 4. Phase별 실행 순서

### Phase 0 — 실행 환경 기록 → `logs/01-environment.txt`

README **§8.2**의 명령 블록을 그대로 실행합니다. `case "$(uname -s)"`가 Linux로 분기하므로 `/etc/os-release`가 출력됩니다.

- 채울 곳: §8.3 표(위 2번 값 사용), §8.4 실제 출력
- 성공 기준: OS·아키텍처·셸·터미널·Git 버전이 식별되고, 공개 로그에 사용자명/호스트명이 없음

### Phase 1 — CLI 조작과 권한 → `logs/02-cli-permissions.txt`

README **§9.1 → §9.2**를 한 `script` 세션 안에서 연속 실행합니다(`$DEVLAB_CLI_DIR` 변수가 유지돼야 함).

- 다루는 것: `pwd` `ls -la` `mkdir` `cd` `touch` `cat` `cp` `mv` `rm` `rmdir` → 요구 작업 7종을 한 번씩
- 권한: 파일 `600 → 644`, 디렉터리 `700 → 755`의 BEFORE/AFTER
- 성공 기준: `-rw-------` → `-rw-r--r--`, `drwx------` → `drwxr-xr-x`
- 채울 곳: §9.3 (출력 + 절대경로/상대경로 예시 + 권한 해석 2~3문장 **본인 말로**)

### Phase 2 — Docker 점검과 기본 운영 → `logs/03-docker-basic.txt`

README **§10.1 ~ §10.5**. 이 PC는 context가 `default`(로컬 유닉스 소켓)이므로 §10.1의 안전 가드에서 정상 통과합니다.

- `hello-world` → `docker pull ubuntu:24.04` → `docker image ls`
- **`attach` 관찰**: 컨테이너 셸에서 `exit` 대신 **Ctrl-X**로 분리 → 컨테이너 유지 확인
- **`exec` 관찰**: 새 셸에서 `exit` → PID 1이 살아 있어 컨테이너 유지
- **PID 1 종료 관찰**: `attach` 후 셸에서 `exit` → 컨테이너 `Exited`
- 운영: `docker logs` / `docker stats --no-stream` / `docker ps -a` / `stop`·`start`
- 채울 곳: §10.6 (세 상태 + attach와 exec 차이 3~5문장 **본인 말로**)

### Phase 3 — 커스텀 이미지와 포트 매핑 → `logs/04-web-server.txt` + 스크린샷

README **§11.2 ~ §11.4**.

```bash
docker build -t workstation-web:1.0 .
docker run -d --name devlab-web -p 127.0.0.1:8080:80 workstation-web:1.0
docker port devlab-web
curl -i http://localhost:8080/        # HTTP 200 + 커스텀 페이지
curl -i http://localhost:8080/health  # 본문 ok
```

- 성공 기준: `/`가 200, `/health`가 `ok`, `docker inspect`에서 `Status=running Health=healthy`
- 채울 곳: §11.6 실제 출력, §11.5 스크린샷 링크
- ⚠️ **브라우저 캡처 필수**: `http://localhost:8080` 접속 후 **주소창의 `localhost:8080`과 페이지 내용이 한 장에** 보이게 → `evidence/port-mapping-browser.png`

### Phase 4 — 바인드 마운트 → `logs/05-bind-mount.txt`

README **§12.1 → §12.2**. `practice/bind-site/`를 `8081` 포트 컨테이너에 `readonly`로 연결하고, **재빌드·재시작 없이** 호스트 파일만 바꿔 `BEFORE` → `AFTER` 응답 변화를 확인합니다.

- 성공 기준: 두 `curl` 응답이 다름, `docker inspect`가 `Type=bind RW=false`
- 채울 곳: §12.3 (출력 + 바인드 마운트가 개발에 적합한 이유 **본인 말로**)

### Phase 5 — 볼륨 영속성 → `logs/06-volume.txt`

README **§13.1 → §13.2 → §13.3**을 같은 터미널 세션에서 연속 실행합니다(`$DEVLAB_VOLUME` 유지 필요).

- 흐름: 타임스탬프 볼륨 생성 → 첫 컨테이너에서 `proof.txt` + `sha256sum` → **컨테이너 삭제** → 새 컨테이너에서 같은 파일·같은 체크섬 확인
- 성공 기준: 삭제 전후 `sha256sum` 동일, `Type=volume`
- 채울 곳: §13.4 (실제 볼륨 이름 + 출력 + 생명 주기 분리의 의미 **본인 말로**)

### Phase 6 — Git 설정과 최초 커밋 → `logs/07-git.txt` ✅ 구조 부분 완료

`git init`은 필요 없습니다. `ia-codyssey`를 clone한 뒤 이 미션 폴더를 그 안으로 옮긴 구조이며, 아래는 이미 적용돼 있습니다.

```text
origin      https://github.com/JmLeeRoom/ia-codyssey.git
branch      main (origin/main 추적)
user.name   JmLeeRoom                                    ← 이 저장소에만 설정
user.email  101026074+JmLeeRoom@users.noreply.github.com ← 개인 메일 노출 방지
커밋         48c6c24 chore: add developer workstation lab (로컬, 아직 push 안 함)
```

남은 것은 `logs/07-git.txt` **기록**입니다. Phase 0~5 증거를 README에 반영한 뒤, `script` 세션 안에서 README §14.1~14.2의 확인 명령을 실행해 로그로 남깁니다.

- ⚠️ `script` 세션을 **완전히 닫은 뒤에** `git add`를 합니다(열린 로그를 먼저 stage하면 작업 트리가 다시 더러워짐)
- Git 명령은 저장소 안이면 어디서든 동작하므로 계속 이 미션 폴더에서 실행하면 됩니다

### Phase 7 — GitHub / VSCode 연동 → `logs/07-git.txt`(append) + 스크린샷

`origin`이 이미 연결돼 있으므로 **Publish to GitHub은 실행하지 않습니다**(저장소를 새로 만드는 기능이라 중복됨). 남은 것은 push 인증용 로그인입니다.

1. VSCode에서 **저장소 루트** 폴더를 엽니다 — `File → Open Folder` → `/home/jmlee/ia-codyssey`
2. 좌하단 **계정 아이콘 → Sign in with GitHub** → 로컬 PC 브라우저에서 **Authorize Visual Studio Code**
3. **Source Control**(`Ctrl+Shift+G`) → **Sync / Push**
4. 검증: `git status --short --branch`가 `## main...origin/main` (ahead 표시 없음)

- ⚠️ **VSCode 연동 캡처 필수** → `evidence/vscode-github-link.png` (토큰·인증코드·이메일 제외)
- 채울 곳: §15.3 출력, 문서 상단 2줄(최종 수행일 / 학습자명) — 저장소 URL은 기입 완료

### 마무리 — 트러블슈팅 2건 + 최종 검사

README **§17**의 TS-01(존재하지 않는 바인드 마운트 소스), TS-02(호스트 포트 중복)에 **실제로 실행한 오류 메시지와 재검증 출력**을 채웁니다. 실제로 겪은 문제가 있으면 그걸 우선 쓰고, 재현한 것이라면 "학습 목적 재현"이라고 사실대로 표시합니다.

```bash
./scripts/pre-submit-check.sh
```

이 스크립트가 `[PENDING]` 잔존, 미체크 필수 항목, 로그·스크린샷 9개 파일 존재까지 검사합니다. **전 항목 PASS = 제출 가능 상태**입니다.

---

## 5. 이 PC에서 특히 주의할 것

1. **커밋 이메일 노출** — ✅ 조치 완료
   전역 설정은 여전히 `togoda1945@gmail.com`이지만, **이 저장소에만** noreply 주소를 적용해 두었습니다. 다른 프로젝트의 커밋에는 영향이 없습니다.

   ```bash
   git config --local --get user.email    # 101026074+JmLeeRoom@users.noreply.github.com
   git log -1 --format='%an <%ae>'        # 커밋에 실제 반영됐는지 확인
   ```

2. **다른 프로젝트 컨테이너가 15개 이상 실행 중**
   `stock-backend`, `k8s-platform-*`, `local-registry` 등이 돌고 있습니다.
   - 제출 로그에는 `docker ps --filter 'name=^/devlab-'`처럼 좁혀서 남기거나 발췌하세요. 전체 목록은 다른 프로젝트 이름이 그대로 노출됩니다.
   - 🚫 **`docker system prune`, `docker volume prune`, 이름 없는 `docker rm -f`는 절대 실행 금지.** README의 정리 명령은 모두 `devlab-`로 시작하는 이름만 지정하고 있으니 그 형태를 유지하세요.

3. **포트**
   지금은 8080/8081이 비어 있지만, 나중에 점유되면 **호스트 쪽 숫자만** 바꾸고(`8082:80`) README와 캡처에도 실제 포트를 반영합니다.

4. **`sudo` 불필요**
   이 PC는 docker 그룹이 이미 설정돼 있습니다. `/var/run/docker.sock`에 `chmod 666`을 적용하는 식의 해결은 하지 마세요.

---

## 6. 자동화할 수 없는 3가지

나머지는 명령 실행이라 대신 돌릴 수 있지만, 아래는 **반드시 직접** 해야 합니다.

| 항목 | 이유 |
|---|---|
| `attach` / `exec` 관찰 (Phase 2) | 대화형 TTY. Ctrl-X 분리와 `exit` 종료의 차이를 직접 봐야 채점 포인트를 설명할 수 있음 |
| 스크린샷 2장 | 브라우저 주소창·VSCode 화면은 GUI 캡처만 가능 |
| GitHub 로그인 및 저장소 게시 | 계정 인증 필요 |

그리고 **"본인 말로" 쓰라고 된 서술형 답(권한 해석, attach/exec 차이, 바인드 마운트의 이점, 볼륨 생명 주기)** 은 학습 목표 그 자체이므로 직접 작성하는 것이 좋습니다.

---

## 7. 진행 체크

```text
[x] 0. 준비      chmod +x, 저장소 clone·origin 연결·로컬 Git 설정·최초 커밋
[ ] 1. VSCode    GitHub 로그인 → 첫 push (+ vscode-github-link.png 캡처)
[ ] 2. Phase 0   환경 기록          → logs/01-environment.txt
[ ] 3. Phase 1   CLI·권한           → logs/02-cli-permissions.txt
[ ] 4. Phase 2   Docker 점검·운영    → logs/03-docker-basic.txt   (attach/exec 직접)
[ ] 5. Phase 3   빌드·포트 매핑      → logs/04-web-server.txt + port-mapping-browser.png
[ ] 6. Phase 4   바인드 마운트       → logs/05-bind-mount.txt
[ ] 7. Phase 5   볼륨 영속성         → logs/06-volume.txt
[ ] 8. README    PENDING 48곳 교체 + 체크리스트 17개 [x]
[ ] 9. Phase 6   Git 상태 기록      → logs/07-git.txt
[ ] 10. 트러블슈팅 2건 실제 출력 기입
[ ] 11. ./scripts/pre-submit-check.sh 전 항목 PASS
[ ] 12. 최종 push 후 GitHub 웹에서 README·로그·스크린샷 2장 확인
```
