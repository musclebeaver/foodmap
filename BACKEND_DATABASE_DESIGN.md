# 🛠️ Backend & Database Design for Gourmet Map

## 1. 기술 스택 (Tech Stack)
* **Language:** Java 21 (LTS)
* **Framework:** Spring Boot 4.0.1
* **Build Tool:** Gradle
* **Database:** MySQL 8.0 (Production) / H2 (Test)
* **ORM:** Spring Data JPA
* **Auth:** Spring Security + OAuth2 + JWT

---

## 2. 데이터베이스 설계 (Database Schema)

### 2.1 ERD (Entity Relationship Diagram)


### 2.2 테이블 상세 명세 (Table Details)

#### 1. Users (사용자)
소셜 로그인 정보를 기반으로 관리합니다.
* `user_id` (PK, BigInt): Auto Increment
* `email` (Varchar, Unique): 사용자 이메일
* `nickname` (Varchar): 표시 이름
* `provider` (Enum): `KAKAO`, `NAVER`
* `provider_id` (Varchar): 소셜 서비스에서 주는 고유 ID
* `profile_image` (Varchar): 프로필 사진 URL
* `created_at` (Datetime)

#### 2. Groups (맛집 지도 그룹)
공유 코드를 통해 여러 사용자가 모이는 단위입니다.
* `group_id` (PK, BigInt)
* `name` (Varchar): 그룹 이름 (예: 강남 점심 팟)
* `invite_code` (Varchar, Unique): **공유용 6자리 난수 코드** (Index 설정 필수)
* `owner_id` (BigInt): 그룹장 ID (Users FK)
* `created_at` (Datetime)

#### 3. GroupMembers (그룹 멤버 매핑)
사용자와 그룹의 N:M 관계를 해소합니다.
* `id` (PK, BigInt)
* `group_id` (FK)
* `user_id` (FK)
* `role` (Enum): `OWNER` (강퇴 권한), `MEMBER` (읽기/쓰기), `VIEWER` (읽기 전용 - 옵션)
* `joined_at` (Datetime)

#### 4. Restaurants (맛집 마스터 데이터)
네이버 검색 결과를 저장하는 곳입니다. 중복 저장을 막기 위해 `naver_place_id`로 관리합니다.
* `restaurant_id` (PK, BigInt)
* `naver_place_id` (Varchar, Unique): 네이버 장소 고유 ID
* `name` (Varchar): 가게 이름
* `category` (Varchar): 카테고리 (한식, 중식 등)
* `road_address` (Varchar): 도로명 주소
* `latitude` (Double): 위도 (y)
* `longitude` (Double): 경도 (x)
* `image_url` (Varchar): 썸네일 이미지

#### 5. GroupRestaurants (그룹별 맛집 등록)
어떤 그룹에 어떤 맛집이 등록되었는지 관리합니다. (중요: **같은 맛집이라도 그룹마다 별도 등록**)
* `id` (PK, BigInt)
* `group_id` (FK): 어느 그룹의 지도인가?
* `restaurant_id` (FK): 어떤 가게인가?
* `added_by` (BigInt): 누가 등록했는가? (User ID)
* `created_at` (Datetime)
* *Unique Constraint:* `(group_id, restaurant_id)` - 한 그룹에 같은 가게 중복 등록 방지

#### 6. Reviews (리뷰 및 평점)
그룹 내 맛집에 대한 평가입니다.
* `review_id` (PK, BigInt)
* `group_restaurant_id` (FK): 그룹에 등록된 특정 맛집 참조
* `user_id` (FK): 작성자
* `content` (Text): 리뷰 내용
* `rating` (Integer): 1~5점
* `created_at` (Datetime)

---

## 3. 핵심 비즈니스 로직 (Key Logic)

### 3.1 초대 코드 생성 (Invite Code)
* **목표:** 읽기 쉽고 짧은 6자리 코드 생성 (예: `A3K9L2`)
* **로직:**
    1. 영문 대문자 + 숫자로 구성된 랜덤 문자열 생성.
    2. DB `Groups` 테이블에서 중복 조회.
    3. 중복이면 재생성 (재귀), 아니면 저장.

### 3.2 맛집 검색 및 저장 흐름 (Sync Logic)
* **API Flow:**
    1. **Client:** 검색어("강남역 파스타") 전송.
    2. **Server:** Naver Local Search API 호출 (JSON 수신).
    3. **Server:** 결과를 DTO로 변환하여 Client에게 반환 (DB 저장 안 함).
    4. **Client:** 사용자가 특정 가게 "선택(등록)" 버튼 클릭.
    5. **Server:**
        * `Restaurants` 테이블에 `naver_place_id`가 있는지 확인.
        * 없으면 `INSERT`, 있으면 기존 ID 조회.
        * `GroupRestaurants` 테이블에 연결 정보 `INSERT`.

---

## 4. `build.gradle` 필수 라이브러리

Spring Boot 3.x (Gradle Groovy DSL) 기준입니다.

```groovy
dependencies {
    // 1. Web Framework
    implementation 'org.springframework.boot:spring-boot-starter-web'
    implementation 'org.springframework.boot:spring-boot-starter-validation' // 입력값 검증

    // 2. Database & ORM
    implementation 'org.springframework.boot:spring-boot-starter-data-jpa'
    runtimeOnly 'com.mysql:mysql-connector-j' // MySQL Driver

    // 3. Security & Auth (JWT)
    implementation 'org.springframework.boot:spring-boot-starter-security'
    implementation 'org.springframework.boot:spring-boot-starter-oauth2-client'
    
    // JWT 라이브러리 (jjwt 많이 사용)
    implementation 'io.jsonwebtoken:jjwt-api:0.11.5'
    runtimeOnly 'io.jsonwebtoken:jjwt-impl:0.11.5'
    runtimeOnly 'io.jsonwebtoken:jjwt-jackson:0.11.5'

    // 4. Utilities
    compileOnly 'org.projectlombok:lombok' // 필수
    annotationProcessor 'org.projectlombok:lombok'
    
    // 5. API Client (네이버 API 호출용)
    implementation 'org.springframework.boot:spring-boot-starter-webflux' // WebClient 사용 권장

    // 6. Test
    testImplementation 'org.springframework.boot:spring-boot-starter-test'
    testImplementation 'org.springframework.security:spring-security-test'
    runtimeOnly 'com.h2database:h2' // 로컬 테스트용 DB
}

## 5. API 상세 설계 (API Specification)

**Base URL:** `/api/v1`

### 5.1 인증 (Authentication)
| Method | URI | 설명 | Request Body | Response |
| :--- | :--- | :--- | :--- | :--- |
| **POST** | `/auth/login/{provider}` | 소셜 로그인 및 JWT 발급 | `{ "accessToken": "..." }` | `{ "grantType": "Bearer", "accessToken": "...", "refreshToken": "..." }` |
| **POST** | `/auth/refresh` | 토큰 재발급 | (Header: RefreshToken) | `{ "accessToken": "..." }` |

### 5.2 그룹 (Group)
| Method | URI | 설명 | Request Body | Response |
| :--- | :--- | :--- | :--- | :--- |
| **POST** | `/groups` | 새 그룹 생성 | `{ "name": "강남점심팟" }` | `{ "groupId": 1, "inviteCode": "AB12XY" }` |
| **POST** | `/groups/join` | 코드로 그룹 입장 | `{ "inviteCode": "AB12XY" }` | `{ "groupId": 1, "name": "강남점심팟" }` |
| **GET** | `/groups/my` | 내 그룹 목록 조회 | - | `[{ "groupId": 1, "name": "...", "memberCount": 3 }, ...]` |

### 5.3 지도 및 맛집 (Map & Restaurant)
| Method | URI | 설명 | Request Body | Response |
| :--- | :--- | :--- | :--- | :--- |
| **GET** | `/maps/{groupId}` | 그룹의 맛집 리스트(마커용) | - | `[{ "restaurantId": 10, "lat": 37.5, "lng": 127.0, "name": "..." }, ...]` |
| **POST** | `/maps/{groupId}` | 그룹에 맛집 추가 | `{ "naverPlaceId": "1234", "name": "...", "lat": 37.5, "lng": 127.0, ... }` | `{ "groupRestaurantId": 50, "status": "ADDED" }` |
| **DELETE** | `/maps/{groupId}/{restId}` | 그룹에서 맛집 삭제 | - | `{ "status": "DELETED" }` |

### 5.4 리뷰 (Review)
| Method | URI | 설명 | Request Body | Response |
| :--- | :--- | :--- | :--- | :--- |
| **POST** | `/reviews` | 리뷰 작성 | `{ "groupRestaurantId": 50, "rating": 5, "content": "JMT" }` | `{ "reviewId": 100 }` |
| **GET** | `/reviews/{groupRestId}` | 특정 맛집 리뷰 조회 | - | `[{ "nickname": "beaver", "rating": 5, "content": "..." }, ...]` |

### 5.5 외부 검색 프록시 (Search)
| Method | URI | 설명 | Request Body | Response |
| :--- | :--- | :--- | :--- | :--- |
| **GET** | `/search/naver` | 네이버 지역 검색 (App -> Server -> Naver) | `?query=강남역맛집` | `[{ "title": "<b>스타벅스</b>", "address": "...", "mapx": "...", "mapy": "..." }]` |

---

## 6. 개발 시 핵심 고려사항 (Development Checklist)

### 6.1 ⚠️ 네이버 API & 좌표계 이슈
* **좌표계 변환:** 네이버 검색 API(XML/JSON)는 기본적으로 `KATECH` 좌표나 `EPSG:4326`이 아닌 값을 줄 수 있습니다. 반드시 지도에 찍을 때 **위도(Latitude), 경도(Longitude)** 표준 좌표계(`WGS84`)인지 확인하고 변환해야 합니다.
    * *Tip:* 네이버 검색 API 요청 시 파라미터가 있다면 `WGS84`로 요청하고, 안 되면 변환 로직(Proj4j 라이브러리 등)이 필요할 수 있습니다.
* **데이터 저장 정책:** 네이버 API 약관상 **검색 결과 전체를 DB에 긁어오는 행위(Crawling)**는 금지됩니다. 사용자가 **"이 가게를 등록하겠다"라고 액션을 취한 데이터(1건)**만 DB에 저장해야 합니다.

### 6.2 🔒 보안 및 인증 (Security)
* **CORS 설정:** Flutter 앱(모바일)은 괜찮지만, 개발 중 웹 브라우저 테스트나 하이브리드 웹뷰 통신 시 `CORS` 에러가 날 수 있습니다.
    * `WebMvcConfigurer`에서 `addCorsMappings`를 통해 프론트엔드 도메인(또는 로컬호스트)을 허용해 주세요.
* **Entity 노출 금지:** API 응답으로 JPA Entity(`User`, `Group`)를 그대로 리턴하면 안 됩니다.
    * **순환 참조 문제**가 발생하거나, 비밀번호 등 민감 정보가 나갑니다.
    * 반드시 `UserResponseDto`, `GroupListDto` 등을 만들어 필요한 데이터만 담아 보내세요.

### 6.3 🚀 성능 및 최적화
* **N+1 문제:** `Group`을 조회할 때 `GroupMembers`나 `GroupRestaurants`를 가져오면서 쿼리가 수십 번 나가는지 확인하세요.
    * JPA의 `Fetch Join`이나 `EntityGraph`를 사용하여 최적화해야 합니다.
* **검색 프록시 캐싱:** 네이버 검색 API 호출은 비용/횟수 제한이 있습니다.
    * 동일한 키워드("강남역") 검색이 짧은 시간 내에 반복되면, 서버 메모리(Cache)에 잠시 저장했다가 네이버를 거치지 않고 바로 반환하는 전략을 고려하세요.

### 6.4 📱 모바일 앱 연동 팁
* **Null Safety:** Flutter는 Null 처리에 엄격합니다. 백엔드 API 응답 값이 `null`일 수 있는 필드(예: 리뷰가 없을 때 평균 평점)는 명확히 문서화하거나 기본값(`0` 등)을 내려주는 것이 좋습니다.
* **이미지 처리:** 사용자가 올린 이미지는 S3에 저장하고, DB에는 `URL`만 저장합니다. 앱에서는 URL을 받아 `CachedNetworkImage` 위젯으로 보여주는 것이 성능에 좋습니다.