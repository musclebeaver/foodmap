# 🛠️ Technical Requirements Document (TRD) - Gourmet Map

## 1. 시스템 아키텍처 개요 (Architecture Overview)
- **Backend:** Spring Boot (Java 21 LTS), RESTful API 서빙
- **Frontend (Mobile App):** Flutter (Dart), 크로스 플랫폼 지원
- **Database:** MySQL 8.0 (운영 환경), H2 (테스트 및 로컬 환경)
- **Infrastructure:** AWS Single EC2 인스턴스 환경에서 Docker Compose를 활용하여 Nginx, Spring Boot 컨테이너 배포.
- **CI/CD:** GitHub Actions ➡️ Docker Hub ➡️ EC2 Auto Pull & Run

## 2. 세부 컴포넌트 명세 (Component Details)

### 2.1 Backend (Spring Boot 4.0.1+)
- **아키텍처:** Controller-Service-Repository의 3계층 Layered Architecture 적용.
- **인증(Auth):** Spring Security 기반 토큰 인증 방식. 외부 OAuth2 Provider(Kakao, Naver)로부터 인증 정보를 받고, 내부적으로 `JJWT`를 통해 독자적인 Access/Refresh Token을 발급. 
- **외부 연동(WebClient):** 외부 검색(네이버 지역 검색) 시 Blocking I/O를 방지하기 위해 `WebClient`를 활용하여 비동기 논블로킹 방식으로 API 프록시 역할 수행. 
  - 검색 결과 전체를 DB에 캐싱하거나 저장하지 않으며 (API 정책 준수), 클라이언트가 별도로 '등록'을 요청한 단건 데이터만 저장.
- **CORS 및 Entity 분리 처리:** 개발 편의성을 위해 명시적인 CORS 설정 처리. API 반환 시 Entity 객체의 직접 노출을 엄격히 금지하고 반드시 Request/Response DTO로 매핑하여 반환.

### 2.2 Frontend (Flutter SDK)
- **상태 관리(State Management):** `Riverpod`를 최우선으로 사용하여 전역(사용자 정보, 토큰) 및 로컬(지도 상태, 검색 목록) 상태 효율적 관리.
- **네트워크 레이어:** `Dio`의 `Interceptor`를 활용해 모든 통신에 JWT(Bearer) 자동 첨부 및 토큰 만료 에러 감지 시 Refresh 로직 통합 처리.
- **네비게이션:** `go_router` 기반 명시적 라우팅 구성.
- **지도 및 좌표 처리:** `flutter_naver_map` 사용. 백엔드에서 내려주는(혹은 네이버 프록시에서 받아온) 위치 정보가 KATECH 등으로 올 경우 WGS84 좌표계로 치환하여 지도에 안정적으로 렌더링하도록 처리. 응답 객체의 Null-safety 보호.

### 2.3 인프라스트럭처 (Infrastructure)
- **AWS 리소스 최적화:** ALB, NAT Gateway 등 고비용 자원 배제. 단일 public EC2에서 80/443 포트를 Nginx가 받아 8080 Spring 컨테이너로 리버시 프록시.
- **DB 보안 격리:** RDS(MySQL) 인스턴스는 Public Access `No`로 설정. EC2의 Spring 컨테이너 네트워크(또는 Security Group 연결)를 통해서만 TCP 3306 포트에 접근 가능하도록 방화벽 구성 강제.

## 3. 핵심 비즈니스 로직 제약 조건 (Key Constraints)
1. **초대 코드 중복 방지:** 그룹 생성 API 호출 시, 영대문자+숫자 조합 6자리 코드 발급 프로세스 구현. 생성된 코드는 반드시 DB의 unique index 등과 대조 로직(while 혹은 distinct 처리)을 거쳐야 함.
2. **단일 테이블 및 다대다 매핑:** `Restaurants` 테이블 내 `naver_place_id`는 고유해야 하며, 여러 그룹에서 동일한 맛집을 추가할 경우 해당 식별자를 조회하여 `GroupRestaurants` 매핑 테이블에 연관 관계만 추가(N:M 논리 해소).
