# NO IDEA! HACKATHON 2027 타임테이블

2027년 1월 14일(목)~15일(금) 행사용 실시간 타임테이블 웹페이지예요.

- 현재 일정, 마감까지 남은 시간, 중간점검·제출 마감을 한국 시간(KST) 기준으로 보여 줘요.
- 일정이나 진행 단계를 누르면 큰 시계 화면이 열려요. 강당 화면에 띄우기 좋아요.
- **모든 기기가 똑같은 시간을 봐요.** 기기 시계가 틀려 있어도 서버 시계에 맞춰 보여 줘요.

## 폴더 구성

```
timetable/
├─ public/index.html    페이지 전체 (HTML·CSS·JS 한 파일)
├─ server.js            정적 파일 + 서버 시각 API(/api/time), 의존성 없음
├─ .env.example         도메인·포트 설정 예시 (.env 로 복사해서 사용)
├─ Dockerfile           앱 컨테이너
├─ docker-compose.yml   앱 + Caddy(자동 HTTPS)
├─ Caddyfile            도메인 → 앱 연결 설정
├─ functions/api/time.js  Cloudflare Pages(무료)용 서버 시각 API
├─ render.yaml          Render 배포 설정
├─ railway.json         Railway 배포 설정
└─ package.json
```

일정을 바꾸려면 `public/index.html`의 `DAYS`(일정)와 `MS`(중간점검·마감) 배열을 고치면 돼요.

## 1. 내 컴퓨터에서 실행하기

[Node.js](https://nodejs.org) 18 이상이 필요해요. 설치할 패키지는 없어요.

```powershell
cd C:\NOID\timetable
npm start
```

```
타임테이블 서버가 켜졌어요.
  이 컴퓨터:   http://localhost:3000
  같은 와이파이: http://192.168.0.12:3000
```

- 같은 와이파이의 휴대폰·노트북은 `같은 와이파이` 주소로 들어와요.
- 처음 실행할 때 Windows 방화벽 창이 뜨면 **허용**을 눌러 주세요.

## 2. 내 도메인으로 열기

도메인(예: `timetable.noid.kr`)은 `.env` 파일 한 곳에서 정해요.

```powershell
Copy-Item .env.example .env
# .env 를 열어 DOMAIN=timetable.noid.kr 처럼 바꿔요
```

### 무료로 쓰려면: Cloudflare Pages (추천)

요금이 전혀 나오지 않고, 서버가 잠들지 않으며, 한국에서도 빨라요. 내 도메인 연결과 HTTPS도 무료예요.
`functions/api/time.js`가 `/api/time`을 대신 제공해서 시간 맞춤 정확도도 Node 서버와 같아요.

1. 아래 **0) GitHub에 올리기**대로 저장소를 만들어요. (`functions` 폴더도 꼭 올려요)
2. [dash.cloudflare.com](https://dash.cloudflare.com)에 가입·로그인 → **Workers & Pages → Create → Pages → Connect to Git**에서 저장소를 골라요.
3. 빌드 설정:
   - Framework preset: **None**
   - Build command: 비워 둬요
   - Build output directory: **`public`**
4. **Save and Deploy**를 누르면 `https://noid-timetable.pages.dev` 같은 주소가 생겨요.
5. **내 도메인:** 프로젝트 → **Custom domains → Set up a custom domain**에 `timetable.noid.kr`을 넣고, 안내되는 **CNAME** 레코드를 도메인 관리 화면에 추가해요. HTTPS는 자동이에요.

무료 한도는 `/api/time` 호출이 하루 10만 번이에요. 페이지는 5분마다 3번씩만 시간을 맞춰서, 기기 100대를 하루 종일 켜 둬도 4만 번 정도라 넉넉해요.

### A. 서버 한 대(VPS·클라우드 VM)에 Docker로 올리기

1. 도메인 관리 화면(가비아, Cloudflare 등)에서 **A 레코드**를 만들어 서버 공인 IP를 가리키게 해요.
   - 이름: `timetable` (서브도메인) / 값: 서버 IP
2. 서버의 80, 443 포트를 열어요.
3. 이 폴더를 서버에 올리고 `.env`에 `DOMAIN`을 적은 뒤 실행해요.

   ```bash
   docker compose up -d
   ```

Caddy가 HTTPS 인증서를 자동으로 받아서 `https://<DOMAIN>`으로 바로 열려요. 도메인을 바꾸려면 `.env`의 `DOMAIN`만 고치고 `docker compose up -d`를 다시 실행하면 돼요.

### B. Render 또는 Railway (서버 관리 없이 배포)

설정 파일이 이미 들어 있어요: Render는 [render.yaml](render.yaml), Railway는 [railway.json](railway.json) + [Dockerfile](Dockerfile).
`.env`는 쓰지 않아요. 도메인은 각 서비스 화면에서 연결해요.

#### 0) GitHub에 올리기 (Cloudflare·Render·Railway 공통)

1. [github.com/new](https://github.com/new)에서 새 저장소를 만들어요. (예: `noid-timetable`, Private 가능)
2. 저장소 화면의 **uploading an existing file**을 눌러 `timetable` 폴더 **안의** 파일과 `public`, `functions` 폴더를 끌어다 놓고 **Commit changes**를 눌러요.
   - `.env`는 올리지 않아요. (`.env.example`은 올려도 돼요)
   - 숨김 파일(`.gitignore`, `.dockerignore`)이 안 보이면 빼도 배포에는 문제없어요.

#### Render

1. [dashboard.render.com](https://dashboard.render.com)에 GitHub 계정으로 로그인해요.
2. **New → Blueprint**를 누르고 방금 만든 저장소를 골라요. `render.yaml`대로 서비스가 만들어져요.
   - 지역: Singapore(한국에서 가장 가까움), 요금제: **Free**(무료). 카드 등록 없이 쓸 수 있어요.
   - 무료는 15분 동안 아무도 안 들어오면 잠들고, 다음 첫 접속이 30~60초 느려요. 페이지를 켜 둔 기기가 5분마다 시간을 맞추느라 서버를 깨워 두니, 행사 시작 전에 한 번 열어 두면 돼요.
3. 배포가 끝나면 `https://noid-timetable.onrender.com` 같은 주소가 생겨요.
4. **내 도메인:** 서비스 → **Settings → Custom Domains → Add**에 `timetable.noid.kr`을 넣어요. 안내대로 도메인 관리 화면에 **CNAME** (`timetable` → `noid-timetable.onrender.com`)을 추가하면, 인증서(HTTPS)는 Render가 자동으로 붙여 줘요.

#### Railway

1. [railway.com](https://railway.com)에 GitHub 계정으로 로그인해요.
2. **New Project → Deploy from GitHub repo**로 저장소를 골라요. `railway.json`과 `Dockerfile`로 자동 배포돼요.
3. 서비스 → **Settings → Networking → Generate Domain**을 누르면 `https://….up.railway.app` 주소가 생겨요.
4. **내 도메인:** 같은 화면의 **Custom Domain**에 도메인을 넣고, 안내되는 **CNAME** 레코드를 도메인 관리 화면에 추가해요. HTTPS는 자동이에요.
5. Railway는 무료 체험 크레딧이 끝나면 유료(Hobby, 월 5달러부터)로 바꿔야 해요.

#### 배포 후 확인

- `https://<주소>/healthz`가 `ok`를 보여 주면 서버가 켜진 거예요.
- 메인 화면 날짜 아래에 `서버 시간 기준 · 오차 ±0.1초`가 보이면 시간 맞춤도 정상이에요.
- 일정을 고치려면 GitHub에서 `public/index.html`을 수정해 커밋하면 자동으로 다시 배포돼요.

### C. 다른 정적 호스팅(GitHub Pages·Netlify)에 `public/`만 올리기

이것도 무료지만 `/api/time`이 없어서 페이지 응답의 `Date` 헤더(1초 단위)로 시간을 맞춰요. 기기끼리 오차가 최대 0.5초 안팎으로 생길 수 있어요. 정확도가 중요하면 Cloudflare Pages를 쓰세요.

## 모든 기기가 같은 시간을 보는 방법

- **서버 시계가 기준이에요.** 페이지가 `/api/time`을 여러 번 불러 왕복 시간이 가장 짧은 응답으로 서버와의 차이를 계산해요. 보통 오차는 0.1초 안쪽이에요.
- **기기 시계를 쓰지 않아요.** 계산 후에는 브라우저의 단조 시계(`performance.now`)로만 시간을 재요. 그래서 기기 시계가 몇 분 틀려 있거나 보는 도중에 바뀌어도 화면 시간은 그대로예요.
- **5분마다 다시 맞춰요.** 다른 탭에 갔다 돌아오거나 인터넷이 다시 연결될 때도 바로 다시 맞춰요.
- **초가 넘어가는 순간까지 맞춰요.** 여러 기기를 나란히 둬도 숫자가 동시에 바뀌어요.
- **표시되는 시간은 항상 한국 시간이에요.** 기기의 시간대 설정과 상관없어요.

메인 화면 날짜 아래에서 상태를 볼 수 있어요.

- `서버 시간 기준 · 오차 ±0.1초`: 맞춤 완료
- `서버에 연결하는 중이에요 · 기기 시간 기준`: 아직 서버에 닿지 못해 잠시 기기 시계를 쓰는 중

서버 자체의 시계는 호스팅 서비스나 운영체제가 인터넷 표준 시간(NTP)에 맞춰 둬요. 행사장 PC로 서버를 띄운다면 Windows 설정 → 시간 및 언어 → **지금 동기화**를 한 번 눌러 두세요.

## 참고

- 서체(Orbitron, Pretendard)는 인터넷에서 불러와요. 인터넷이 안 되면 기본 서체로 보여요.
- 시간을 바꿔서 화면을 미리 보려면 브라우저 콘솔에서 `__tt.at('2027-01-14T14:47:00+09:00')`을 실행해요. `__tt.live()`로 실제 시간으로 돌아와요.
