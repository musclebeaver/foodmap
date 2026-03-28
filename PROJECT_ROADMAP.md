# 🗺️ 맛집 공유 지도 앱 (Gourmet Map) 개발 로드맵

## 1. 프로젝트 개요
* **목표:** 지인들과 그룹을 맺고, 서로의 맛집을 지도 위에 마커로 공유하며 리뷰를 남기는 모바일 앱 개발
* **Tech Stack:**
    * **Frontend:** Flutter (Mobile App)
    * **Backend:** Spring Boot (REST API)
    * **Database:** MySQL or MariaDB
    * **Infra/API:** AWS (Optional), Naver Maps Mobile SDK, Naver Search API

---

## 2. 상세 개발 타스크 (Task List)

### Phase 1: 환경 설정 및 기본 설계 (Environment Setup)
| Task | 목표 (Goal) | 난이도 | 예상 기간 |
| :--- | :--- | :--- | :--- |
| **개발 환경 세팅** | Spring Boot & Flutter 프로젝트 생성 및 Git 레포지토리 연동 | ⭐️ Low | 1일 |
| **DB 스키마 설계** | User, Group, Restaurant, Review 등 핵심 엔티티 ERD 작성 | ⭐️⭐️ Medium | 2일 |
| **API 명세서 작성** | 프론트-백엔드 간 통신할 REST API URL 및 데이터 포맷 정의 | ⭐️⭐️ Medium | 2일 |
| **Naver API 설정** | 네이버 클라우드 플랫폼 Console 프로젝트 생성 및 Key 발급 (Map, Search) | ⭐️ Low | 0.5일 |

### Phase 2: 회원가입 및 인증 (Authentication)
* **핵심:** 소셜 로그인 흐름과 JWT 발급 처리가 복잡하므로 Sub Task로 분리하여 진행 필요.

| Task | 목표 (Goal) | 난이도 | 예상 기간 |
| :--- | :--- | :--- | :--- |
| **로그인/인증 구현** | OAuth 2.0 (Kakao/Naver) 및 JWT 기반 자체 인증 시스템 구축 | 🔥 **High** | 4~5일 |

#### 📂 [Sub Task] 로그인/인증 구현 세부 작업
1.  **[Server] OAuth Client 설정:** Spring Security + OAuth2 Client 의존성 추가 및 카카오/네이버 Provider 설정.
2.  **[Server] JWT Provider 구현:** Access Token, Refresh Token 생성 및 검증 로직(`JwtTokenProvider`) 작성.
3.  **[Server] User DB 연동:** 소셜 로그인 성공 시 DB에 없으면 자동 회원가입, 있으면 로그인 처리 로직 구현.
4.  **[App] Flutter 소셜 SDK 연동:** `kakao_flutter_sdk` 등을 이용해 앱 내 로그인 버튼 및 토큰 수신 구현.
5.  **[App] Secure Storage:** 발급받은 JWT를 앱 내부 보안 저장소(`flutter_secure_storage`)에 저장 및 API 호출 시 헤더 자동 첨부 로직(Interceptor) 구현.

### Phase 3: 지도 및 맛집 검색 (Map & Search Core)
* **핵심:** 외부 API(네이버 검색) 결과를 우리 DB 포맷으로 변환하여 저장하는 과정이 중요.

| Task | 목표 (Goal) | 난이도 | 예상 기간 |
| :--- | :--- | :--- | :--- |
| **지도 표시 (App)** | 앱 화면에 네이버 지도를 띄우고 현재 위치 표시하기 | ⭐️ Low | 1일 |
| **맛집 검색 및 저장** | 키워드로 장소를 검색하고, 선택한 장소를 DB에 저장하기 | ⭐️⭐️⭐️ **High** | 3~4일 |

#### 📂 [Sub Task] 맛집 검색 및 저장 세부 작업
1.  **[Server] Naver Search API 연동:** `RestTemplate` 혹은 `WebClient`를 사용해 네이버 지역 검색 API 호출 서비스 구현.
2.  **[Server] 맛집 중복 체크 로직:** 동일한 가게(`naver_place_id` 기준)가 DB에 존재하면 새로 생성하지 않고 기존 ID를 반환하도록 처리.
3.  **[App] 검색 UI 구현:** 검색창 입력 -> 리스트 뷰 표시 -> 아이템 클릭 시 상세 정보 바텀시트 표시.
4.  **[Integrate] 데이터 흐름 연결:** App 검색 -> Server Proxy -> Naver API -> App 결과 표시 -> App 선택 -> Server DB 저장.

### Phase 4: 공유 그룹 기능 (Group Sharing Logic)
* **핵심:** 이 앱의 차별점. N:M 관계(유저-그룹)와 공유 코드 생성 로직이 복잡함.

| Task | 목표 (Goal) | 난이도 | 예상 기간 |
| :--- | :--- | :--- | :--- |
| **그룹 생성 및 초대** | 랜덤 초대 코드를 생성하고, 코드로 그룹에 가입시키는 로직 | ⭐️⭐️⭐️ **High** | 4일 |
| **그룹별 맛집 조회** | 내가 속한 그룹을 선택하면, 해당 그룹의 맛집 마커만 지도에 표시 | ⭐️⭐️ Medium | 2일 |

#### 📂 [Sub Task] 그룹 생성 및 초대 세부 작업
1.  **[Server] 공유 코드 생성기:** 중복되지 않는 랜덤 문자열(예: 6자리 영문+숫자) 생성 유틸리티 구현.
2.  **[Server] 그룹 가입 API:** 입력된 코드로 그룹을 찾고, `MapMember` 테이블에 유저-그룹 관계 데이터 INSERT (이미 가입된 유저 예외 처리).
3.  **[Server] 권한 체크:** 그룹원이 아닌 사용자가 해당 그룹의 데이터를 조회하려 할 때 차단하는 AOP 또는 Interceptor 구현.
4.  **[App] 그룹 전환 UI:** 드로어(Drawer) 또는 상단 바에서 현재 보고 있는 '공유 지도'를 변경하는 UI 구현.

### Phase 5: 리뷰 및 평점 (Interaction)
| Task | 목표 (Goal) | 난이도 | 예상 기간 |
| :--- | :--- | :--- | :--- |
| **리뷰 CRUD** | 특정 그룹 내의 맛집에 대해 별점과 한줄평 남기기 | ⭐️ Low | 2일 |
| **마커 커스텀** | 평점에 따라 마커 색상을 다르게 표시하거나, 내가 가본 곳 표시 | ⭐️⭐️ Medium | 2일 |

---

## 3. 개발 기간 산정 요약
* **총 예상 기간:** 약 3주 ~ 4주 (1인 개발 기준, 개인차 있음)
* **MVP(최소 기능 제품) 범위:**
    1. 소셜 로그인
    2. 맛집 검색해서 내 지도에 저장
    3. 초대 코드로 친구 1명과 지도 공유
    4. 공유된 지도에서 마커 확인

## 4. 기술적 고려사항 (Technical Notes)
* **좌표계:** 네이버 지역 검색 API는 `KATECH` 좌표계를 줄 수도 있으므로, 지도 표시를 위해 `WGS84`(위경도)로 변환하거나 설정을 확인해야 함.
* **상태 관리:** Flutter 앱 내에서 로그인 상태, 현재 선택된 그룹 정보를 관리하기 위해 `Provider` 또는 `Riverpod`, `GetX` 중 하나를 선정하여 적용 필요.
* **보안:** 공유 코드가 유출되면 아무나 들어올 수 있으므로, 그룹장이 '강제 퇴장' 시키는 기능은 추후 고려.