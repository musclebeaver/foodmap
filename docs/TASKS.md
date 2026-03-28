# 🎯 Gourmet Map 개발 태스크 보드 및 분할 (Difficulty Tasks)

프로젝트 요구사항에 따른 개발 태스크를 구현 난이도별로 분할하였습니다.

## 🟢 난이도: 하 (Low) - 기초 인프라 및 환경 설정 구성
- [x] **백엔드/프론트엔드 환경 기본 세팅**
  - Spring Boot 프로젝트 생성 (Java 21, Gradle, JPA, Security, WebClient 추가)
  - Flutter 앱 스캐폴딩 생성 및 폴더 권장 구조(`features/`) 분리 적용
- [x] **데이터베이스 및 로컬 환경 동기화**
  - 개발망 H2 데이터베이스 스키마 테스트 및 운영망 MySQL Entity 클래스 매핑
- [x] **Cloud 인프라 프로비저닝**
  - AWS EC2(t3.small/t2.micro) 인스턴스 프로비저닝 및 기본 보안그룹 구성
  - 서비서블 Docker Compose(Nginx + Spring) 파일 스캐폴딩

## 🟡 난이도: 중 (Medium) - 핵심 도메인 API 연동 및 기본 뷰 개발
- [ ] **소셜 로그인 및 보안 구성 연동**
  - 카카오/네이버 OAuth2 인증 서버 호출 (Frontend Request -> Backend Token Provider)
  - 로컬 JWT 검증 필터 구현 (Backend)
  - 앱 `Dio Interceptor` 구현을 통해 매 API Header에 토큰 주입, 예외 발생 시 Refresh 요청 자동화
- [ ] **그룹(Map) 도메인 생성 및 초대 코드 로직 구현**
  - 그룹 생성 시 6자리 랜덤 텍스트 발급 알고리즘 적용 및 동시성·중복 체크 로직 적용
  - 앱 내의 6자리 코드 기반 그룹 참석 Join API 및 뷰어 화면 개발
- [ ] **지도 렌더링 기본 작업**
  - `flutter_naver_map` 패키지 세팅을 통해 그룹 목록 진입 시 메인 지도화면 출력
- [ ] **리뷰 및 모임내 음식점 조회 기본 기능 개발**
  - 음식점 등록 완료 시, 평가(Star) 및 코멘트(Text) 리뷰를 작성하는 API
  - 참여한 그룹의 전체 음식점 마커 및 리뷰 Fetch Logic 구현 (Null-safety 방어)

## 🔴 난이도: 상 (High) - 복잡한 서드파티 프록시 구성 및 배포 파이프라인
*(어려운 난이도의 경우 세부 컴포넌트별로 서브 태스크를 나누어 작업합니다.)*

### 1) 맛집 검색 및 실시간 동기화 (네이버 API 프록시 처리)
- [ ] **Task 1.1:** 네이버 로컬 API 서버사이드 프록시 구현
  - 앱에서 Naver API를 바로 찌르지 않고 Spring Boot의 Controller ➡️ `WebClient`를 통해 통신
  - 응답되는 데이터를 Entity화하지 않고 곧장 응답 DTO로 파싱하여 프론트에 Bypass (CRAWLING 제한 위배 사항 예방)
- [ ] **Task 1.2:** 좌표계 변환 파이프라인 정립
  - 네이버 검색 응답에서 떨어지는 위치값(KATECH 좌표)을 백엔드 또는 앱에서 `WGS84`(위경도)로 변환해 프론트 뷰에 마킹
- [ ] **Task 1.3:** 단건 맛집 등록(Mapped) 로직 적용 
  - 검색 결과 중 사용자가 단건 '등록'을 요청했을 때, 처음 등록된 곳이라면 `Restaurants`에 INSERT 후 Unique `naver_place_id` 유지
  - 이미 기존에 존재하는 음식점이라면 `GROUP_ID`와 해당 `REST_ID` 데이터만 `GroupRestaurants` DB에 매핑 조인

### 2) CI/CD 액션 파이프라인을 통한 Docker 무중단 배포
- [ ] **Task 2.1:** Backend Dockerfile 및 Nginx Conf 구성
  - Spring Boot를 위한 가벼운 OpenJDK Dockerfile 구축 및 리버스 프록시 Nginx 도커 환경 융합 설정
- [ ] **Task 2.2:** 빌드 자동화 및 이미지 저장
  - Github Actions 파일(`.yml`)을 활용하여 Gradle 빌드 및 생성된 Jar를 기반으로 환경 주입, Docker Hub로 형상 이미지 Push 
- [ ] **Task 2.3:** EC2 Auto Pull & CD 
  - Github CD Step에서 EC2 SSH 통신 후, 최신 컴포즈 이미지를 다운받아 중단 없는 App Container 교체 (Zero Downtime 혹은 Standby 교체 전제)
