# Agent Has Mobile

클라우드 에이전트에게 안드로이드 폰을 하나 만들어 주세요. [English](README.md)

## 에이전트에게 한 줄만 보내세요

> https://github.com/mojomoth/agent-has-mobile 설치해줘

에이전트가 필요한 프로그램과 안드로이드를 설치하고, 가상 기기를 켜고, 화면 캡처까지 확인합니다. 별도 API 키는 필요 없습니다.

## 설치 후 이렇게 말해 보세요

- “모바일에서 설정을 열고 네트워크 및 인터넷 화면을 캡처해서 보여줘. 스위치는 바꾸지 마.”
- “첨부한 APK를 휴대폰에 설치하고 앱을 실행해서 첫 화면을 보여줘.”
- “안드로이드 설정에서 배터리를 검색하고 현재 충전량을 알려줘.”
- “방금 열었던 모바일 앱으로 돌아가서 아래로 스크롤한 화면을 보여줘.”

<p>
  <img src="docs/settings.png" width="230" alt="안드로이드 설정 화면">
  <img src="docs/network.png" width="230" alt="네트워크 및 인터넷을 누른 뒤의 화면">
</p>

## 실행 환경

에이전트가 x86_64 Linux에서 셸을 계속 실행하고 프로그램을 설치할 수 있어야 합니다. 설치 과정에서 필요한 [Android SDK 약관](https://developer.android.com/studio/terms)에 자동으로 동의하므로 해당 권한이 있는 환경에서 사용하세요. KVM이 없으면 부팅에 10~20분이 걸릴 수 있습니다. 이미지를 채팅으로 받으려면 에이전트 서비스에서 파일 첨부를 지원해야 합니다.

[명령어와 환경 설정](docs/usage.md) · [실행 테스트](https://github.com/mojomoth/agent-has-mobile/actions/workflows/android.yml) · [MIT](LICENSE)
