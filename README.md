# LOGI-KVM-BOLT

Unifying / Logi Bolt 수신기로 KVM처럼 채널(PC) 전환하는 배치 스크립트입니다.

## 이게 뭘 하는 건가요?

**목표**  
키보드·마우스를 물리적으로 옮기지 않고, **지금 입력이 가는 PC를 바꾸는 것**입니다.  
Easy-Switch 버튼을 손으로 누르는 대신, **배치 파일 한 번 실행**으로 “지금은 PC 1”, “지금은 PC 2”처럼 전환하려는 거예요.

**원리**  
Logi Bolt 수신기(USB에 꽂는 동글)는 **HID 명령**을 받을 수 있습니다.  
“1번 슬롯 기기를 채널 0으로”, “2번 슬롯 기기를 채널 1로” 같은 **7바이트 명령**을 보내면, 수신기가 그 기기를 해당 채널(PC)로 붙여 줍니다.

**그런데 문제**  
로지텍이 이 **명령 형식을 공개하지 않습니다**.  
그래서 “키보드는 몇 번 슬롯에, 어떤 바이트(파라미터)를 보내야 하는지”, “마우스는?”을 **공식 문서로는 알 수 없어요**.

**그래서 하는 일**  
- **찾는 것**: 각 기기(키보드 K950, 마우스 M850)에 대해  
  **“이 7바이트를 보내면 실제로 채널이 전환되는” 조합**  
  = (슬롯 번호 + 파라미터 바이트 2개)
- **방법**:  
  `debug_bolt_rediscover.bat`가 **여러 (슬롯, 파라미터) 조합을 차례로 전송**합니다.  
  그중 **실제로 키보드나 마우스가 다른 PC로 전환된 순간**이 있으면, 그때 쓰인 조합을 메모하고,  
  그걸 `goto_channel0_bolt.bat` / `goto_channel1_bolt.bat` 안에 **고정해서 넣는 것**입니다.
- **결과**:  
  지금은 K950은 **슬롯 2, 파라미터 0x0a/0x1b**, M850은 **슬롯 1, 파라미터 0x0a/0x1b**로 전환이 되도록 찾아 둔 상태입니다.

정리하면, **“로지텍이 안 알려주는 채널 전환 명령을, 시행착오로 찾아서 배치에 넣어 쓰는 프로젝트”**라고 보면 됩니다.

## 수신기별 파일

| 수신기       | VID:PID   | 채널 0              | 채널 1              |
|-------------|-----------|---------------------|---------------------|
| **Unifying** | 046D:C52B | `goto_channel0.bat` | `goto_channel1.bat` |
| **Logi Bolt** | 046D:C548 | `goto_channel0_bolt.bat` | `goto_channel1_bolt.bat` |

- **Unifying** (C52B): 기존 `goto_channel0.bat` / `goto_channel1.bat`
- **Logi Bolt** (C548): `goto_channel0_bolt.bat` / `goto_channel1_bolt.bat`

## 필요 사항

- [hidapitester](https://github.com/todbot/hidapitester)가 `hidapitester-windows-x86_64` 폴더에 있어야 합니다.
- 키보드(K950)와 마우스(M850) 등 Bolt 페어링된 기기가 해당 수신기에 연결되어 있어야 합니다.

## 디버깅 - 전환이 안 될 때

1. **장치 목록 확인**  
   `debug_bolt_list.bat` 실행 → Bolt 수신기(046D:C548)가 보이는지 확인.

2. **채널 명령 조합 찾기**  
   `debug_bolt_rediscover.bat` 실행 → 슬롯 1·2·3 × 여러 파라미터를 차례로 시도. 키보드/마우스가 전환되는 순간의 슬롯·파라미터를 메모해 배치에 반영하면 됩니다.

3. **참고**  
   기기마다 슬롯(페어링 순서)과 파라미터 바이트(0x08,0x11 / 0x09,0x1e 등)가 다를 수 있습니다. Bolt 펌웨어(REV)에 따라 동작하지 않을 수도 있습니다.

**키보드/마우스 재페어링·세팅 변경 후 인식 안 될 때**

- 재페어링이나 기기 변경 후에는 **슬롯 번호**가 바뀌었을 수 있습니다.
- **`debug_bolt_rediscover.bat`** 실행 → 슬롯 1·2·3 × 파라미터 여러 조합을 `--length 7`로 차례로 시도합니다.
- **키보드가 전환된 순간**의 `[Slot ?] 0x??,0x??` 와 **마우스가 전환된 순간**의 것을 각각 메모합니다.
- 그 조합으로 `goto_channel0_bolt.bat` / `goto_channel1_bolt.bat` 안의 두 줄을 수정하면 됩니다.  
  예: 키보드가 `[Slot 1] 0x0a,0x1b`에서 됐다면  
  `0x10,0x01,0x0a,0x1b,0x00,0x00,0x00` (채널0), `0x10,0x01,0x0a,0x1b,0x01,0x00,0x00` (채널1)  
  마우스가 `[Slot 2] 0x09,0x11`에서 됐다면  
  `0x10,0x02,0x09,0x11,0x00,0x00,0x00` / `0x10,0x02,0x09,0x11,0x01,0x00,0x00`

## 사용법

- PC 1로 전환: `goto_channel0_bolt.bat` 또는 `goto_channel0.bat` 실행
- PC 2로 전환: `goto_channel1_bolt.bat` 또는 `goto_channel1.bat` 실행

### 화면 맨 위 버튼 + 백그라운드 + 단축키

- **실행** → 처음에는 창 없이 **시스템 트레이**에만 아이콘이 뜹니다. (백그라운드 실행)
- **전역 단축키**: **Ctrl+Shift+1** → PC1(채널 0), **Ctrl+Shift+2** → PC2(채널 1) 전환. 다른 창이 활성일 때도 동작합니다.
- **트레이 아이콘** 우클릭 → "Show window"로 PC1/PC2 버튼 창 표시, "Exit"로 종료.
- 창을 닫으면 다시 트레이로만 남고, 단축키는 계속 동작합니다.
- `keyboard`, `pystray`, `Pillow` 패키지 필요 → `pip install -r requirements.txt` 후 실행. (exe 빌드 시 함께 포함됨)

**exe로 쓰고 싶을 때**

1. **`build_exe.bat`** 실행 → 프로젝트 폴더에서 PyInstaller로 exe 빌드 (처음 한 번만 `pip install pyinstaller` 됨).
2. 생성된 **`dist\ChannelSwitcher.exe`** 를 **`goto_channel0_bolt.bat`, `goto_channel1_bolt.bat`, `hidapitester-windows-x86_64` 폴더**가 있는 **같은 폴더**에 복사한 뒤, 그 폴더에서 exe를 실행하세요. (exe를 `dist` 안 그대로 두고 실행해도, 상위 폴더에서 배치를 찾아 시도함)
3. 클릭해도 반응이 없으면 → exe와 배치·hidapitester가 **같은 폴더**에 있는지 확인. 배치를 못 찾으면 에러 메시지가 뜹니다.

## 배포 방식 (내부망 / 외부망 PC에 넣을 때)

**한 번만 할 일 (개발 PC에서)**

1. **배포용 압축 만들기**  
   `pack_for_release.bat` 실행 →  
   - 폴더: `LOGI-KVM-BOLT-release`  
   - 압축: `LOGI-KVM-BOLT-release.zip`  
   (릴리스에는 **goto_channel0_bolt.bat**, **goto_channel1_bolt.bat**, **hidapitester-windows-x86_64** 만 포함.)

**각 PC(내부망 A, 외부망 B)에서 할 일**

2. **zip 복사**  
   `LOGI-KVM-BOLT-release.zip`을 USB/공유폴더 등으로 해당 PC에 복사.

3. **압축 풀기**  
   원하는 위치에 압축 해제 (예: `C:\LOGI-KVM-BOLT-release\`).

4. **실행**  
   풀린 폴더에서 **`goto_channel0_bolt.bat`** (1번 페어링) 또는 **`goto_channel1_bolt.bat`** (2번 페어링) 더블클릭.  
   (PC1/PC2 UI exe가 필요하면 프로젝트에서 `build_exe.bat` 후 exe만 이 폴더에 복사해 쓰면 됨.)

**zip 안에 들어 있는 것**

| 포함 | 설명 |
|------|------|
| `goto_channel0_bolt.bat` | 2번→1번 페어링 전환 |
| `goto_channel1_bolt.bat` | 1번→2번 페어링 전환 |
| `hidapitester-windows-x86_64/` | hidapitester 실행 파일 등 |

## 앱 아이콘

- **기본 아이콘**: 프로젝트 루트에서 `python create_icon.py` 실행 → `icon.ico` 생성 (exe·트레이·창에 사용).
- **커스텀 아이콘**: `icon.ico`를 **직접 준비**해 프로젝트 루트에 넣으면, 빌드 시 exe 아이콘과 트레이/창 아이콘에 적용됩니다.
- **준비 방법**:  
  - **.ico 파일**: Windows용 아이콘. 권장 크기 **256×256** 또는 16/32/48/256 멀티사이즈.  
  - PNG/JPG가 있으면 [convertico](https://converticon.com/) 등에서 .ico로 변환 후 `icon.ico`로 저장해 두면 됩니다.  
- `build_exe.bat` 실행 시 `icon.ico`가 없으면 자동으로 `create_icon.py`로 기본 아이콘을 만듭니다.

## Git 버전 관리 + GitHub Release 배포

1. **저장소 초기화** (아직 안 했다면)
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   ```

2. **GitHub에 새 저장소 생성**  
   GitHub → New repository → 이름 예: `LOGI-KVM-BOLT` → Create. (README 추가 안 해도 됨.)

3. **원격 연결 후 푸시**
   ```bash
   git remote add origin https://github.com/내아이디/LOGI-KVM-BOLT.git
   git branch -M main
   git push -u origin main
   ```

4. **릴리스용 zip 만들기**  
   `pack_for_release.bat` 실행 → `LOGI-KVM-BOLT-release.zip` 생성 (0번·1번 배치 + hidapitester만 포함).

5. **GitHub에서 Release 만들기**  
   저장소 페이지 → **Releases** → **Create a new release**  
   - **Tag**: 예 `v1.0.0` (Create new tag)  
   - **Title**: 예 `v1.0.0`  
   - **Describe**: 변경 내용 적기  
   - **Attach**: `LOGI-KVM-BOLT-release.zip` 드래그 앤 드롭  
   - **Publish release** 클릭  

이후 버전 올릴 때: 코드 수정 → `git add` / `commit` / `push` → 다시 zip 만들고 새 Release에 같은 이름의 zip 업로드하면 됩니다.

## 참고

- Bolt 수신기 펌웨어(REV_0501 / REV_0503 등)에 따라 채널 전환이 동작하지 않을 수 있습니다.
- **K950/M850 + Bolt**: 키보드 슬롯 2, 마우스 슬롯 1, 둘 다 파라미터 `0x0a,0x1b`로 전환. `--length 7` 사용.
