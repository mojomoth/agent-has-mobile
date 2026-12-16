# Agent Has Mobile

[English](README.md) · [에이전트 사용 지침](SKILL.md) · [실행 테스트](https://github.com/mojomoth/agent-has-mobile/actions/workflows/android.yml)

<img src="docs/settings.png" width="210" align="right" alt="Linux에서 실행한 Android 설정 화면">

클라우드 에이전트의 Linux 컴퓨터에 Android 가상 기기를 만듭니다. 에이전트가 한국어 요청을 해석해 화면을 읽고, 앱을 설치하거나 버튼을 누르고, 결과를 PNG 파일로 채팅에 첨부할 수 있습니다. 기본 사용에는 별도 모델 API 키가 필요 없습니다.

**닷츠·뮤즈에서 보낼 첫 요청**

> https://github.com/mojomoth/agent-has-mobile 을 복제하고 SKILL.md를 읽어 줘. 이 Linux 컴퓨터에 Android를 설치하고 설정에서 ‘네트워크 및 인터넷’을 열어 줘. 스위치는 건드리지 말고 최종 화면을 확인해서 PNG로 첨부해 줘. 다음 요청을 위해 기기는 켜 둬.

지속적으로 실행되는 셸과 설치 권한이 필요합니다. 브라우저만 조작할 수 있는 환경에서는 설치할 수 없습니다. 화면 전달에는 각 서비스의 파일 첨부 기능을 사용합니다.

<br clear="right">

## 설치와 첫 실행

Ubuntu 24.04 x86_64, 인터넷 연결, 읽고 쓸 수 있는 `/dev/kvm`을 권장합니다. 초기 자원은 2 vCPU, RAM 6GB, 남은 디스크 15GB 이상을 권장합니다. 동일한 Linux 계정과 셸 환경을 유지하세요.

```bash
git clone https://github.com/mojomoth/agent-has-mobile
cd agent-has-mobile
./setup.sh --deps
./phone start
./phone settings
./phone ui
./phone tap 'Network & internet'
./phone shot network.png
```

Linux 실행 예시에서 [설정 화면](docs/settings.png)과 [탭한 뒤의 네트워크 화면](docs/network.png)을 확인할 수 있습니다.

- `--deps`는 apt로 시스템 패키지를 설치하며 root 또는 sudo 권한이 필요합니다. 의존성이 갖춰졌다면 생략하세요. SDK와 가상 기기는 기본적으로 `~/.local/share/agent-has-mobile`에 설치합니다.
- [Android SDK 약관](https://developer.android.com/studio/terms)을 검토하세요. 모든 SDK 라이선스에 동의할 권한이 있을 때만 `./setup.sh --deps --accept-licenses`로 무인 설치할 수 있습니다.
- Android 14 Google APIs x86_64 이미지와 720×1280 화면을 사용합니다. X 디스플레이가 있으면 창이 열리고 없으면 Xvfb에서 실행합니다. 창이 필요 없으면 `./phone start --headless`를 사용하세요.
- `./phone doctor`로 환경과 기기를 확인합니다. `./phone stop`은 앱과 데이터를 유지하고 에뮬레이터를 종료합니다. 한 기기에서 여러 작업을 동시에 실행하지 마세요.

## 에이전트가 쓰는 명령

| 명령 | 동작 |
| --- | --- |
| `./phone install /path/to/app.apk` | 신뢰할 수 있는 로컬 APK 설치 또는 업데이트 |
| `./phone open com.example.app` | 패키지 이름으로 앱 실행 |
| `./phone ui` | 화면 문구와 좌표 확인 |
| `./phone tap 'Apps'` | 현재 화면에서 정확히 한 번 보이는 문구 선택 |
| `./phone tap 360 640` | 원본 PNG 기준 픽셀 좌표 탭 |
| `./phone swipe 360 950 360 350` | 위로 밀어 아래 내용 보기 |
| `./phone type 'hello world'` | 포커스된 입력란에 출력 가능한 ASCII 입력. 문자 그대로의 `%s`는 제외 |
| `./phone type --helper '안녕하세요'` | Artemis 접근성 도우미로 한글 등 유니코드 입력 |
| `./phone enter`, `./phone back`, `./phone home` | 엔터, 뒤로, 홈 |
| `./phone shot result.png` | PNG 저장 후 절대 경로 출력. 기본 파일은 `phone.png` |

기본 이미지에는 Play 스토어가 없습니다. 단일 universal 또는 x86_64 호환 APK로 시작하세요. ARM 전용 앱, 분할 APK, 기기 무결성 검사를 요구하는 앱은 다른 환경이 필요할 수 있습니다. 앱에서 캡처를 차단하거나 화면 요소를 제공하지 않을 수도 있습니다.

## 선택 사항인 Google Artemis

[Artemis](https://github.com/google/artemis/tree/351ca8422f7b5b54e80a9c1ce03a222e02415b6b)에 자연어 지시 전체를 위임할 수 있습니다. 호스트의 비밀 관리 기능으로 `GEMINI_API_KEY`를 설정하세요. 키를 채팅이나 저장소에 남기지 마세요.

```bash
./setup.sh --deps --artemis
./phone start
./phone run '안드로이드 설정에서 배터리 화면을 열어 줘'
```

한글을 직접 입력할 때는 `--artemis` 설치 후 입력란을 탭하고 `./phone type --helper '안녕하세요'`를 실행하세요. 이 명령은 기기에 접근성 도우미를 설치하고 활성화하며 별도 API 키는 필요 없습니다.

자연어 작업을 위임하면 선택한 기기에서 Artemis Flash를 실행한 뒤 `phone.png`를 저장합니다. 기본 제한 시간은 300초입니다. `./phone run --timeout 600 '설정 열어 줘'`처럼 조절할 수 있습니다. 실행 결과는 실제 화면으로 확인하세요.

Artemis는 접근성 도우미를 설치하고 실행 기록을 보관할 수 있습니다. 모델 제공자에게 화면과 지시가 전송되고 비용이 발생할 수 있으므로 테스트 계정을 권장합니다. 민감한 화면이나 로그를 공유하지 마세요.

## 클라우드에서 문제가 생기면

- **KVM 없음** — 실험적인 CPU 에뮬레이션을 시도하며 기본 대기 시간은 20분입니다. 느리거나 실패할 수 있습니다. 가능하면 KVM을 지원하는 VM을 사용하세요.
- **기존 기기 사용** — Python 3.9 이상과 adb가 있다면 `adb devices`에서 확인한 기기를 `export MOBILE_SERIAL=emulator-5554`처럼 지정하고 설치를 건너뛰세요. 이 모드에서는 기기를 종료하지 않습니다. ADB와 에뮬레이터 포트를 인터넷에 공개하지 마세요.
- **부팅 실패** — `./phone doctor`와 `~/.local/share/agent-has-mobile/emulator.log`를 확인하세요. 기존 디스플레이가 유효하지 않으면 기기를 종료하고 `env -u DISPLAY ./phone start`로 다시 시작합니다. 셸 호출 종료 시 프로세스가 정리되는 환경은 지속 실행 터미널이 필요합니다.
- **설정 변경** — 데이터 경로 `MOBILE_HOME`, SDK 경로 `MOBILE_SDK`, API 수준 `MOBILE_API`(기본 34), 짝수 콘솔 포트 `MOBILE_PORT`(기본 5580)를 설치와 실행에 동일하게 적용하세요. 경로는 절대 경로를 씁니다. API 수준이 바뀌면 별도 기기가 만들어집니다.

## 검증과 라이선스

`python3 -m unittest discover -s tests -v`로 기기 없이 테스트할 수 있습니다. [GitHub Actions](.github/workflows/android.yml)는 실제 에뮬레이터에서 테스트 APK 설치, 실행 중인 앱 확인, 설정 화면 이동, PNG 저장을 검사합니다. Artemis 테스트는 모델 응답만 로컬 서버에서 정해진 값으로 대체합니다. 실제 모델의 판단이나 닷츠·뮤즈의 첨부 기능은 별도 확인이 필요합니다.

저장소 코드는 [MIT](LICENSE)입니다. Android SDK, 시스템 이미지, 개별 앱 및 Artemis에는 각자의 라이선스가 적용됩니다.
