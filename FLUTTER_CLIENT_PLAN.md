# 📱 Flutter Client Development Plan for Gourmet Map

## 1. 프로젝트 개요 (Overview)
* **Goal:** iOS/Android 하이브리드 앱 개발 (Single Codebase)
* **Framework:** Flutter (Latest Stable Version)
* **Language:** Dart
* **State Management:** Riverpod (추천) 또는 Provider
* **Map Engine:** Naver Map Mobile SDK (`flutter_naver_map`)

---

## 2. 필수 라이브러리 (Dependencies)

`pubspec.yaml` 파일에 추가해야 할 핵심 패키지들입니다.

### 2.1 UI & Routing
* **`go_router`**: 화면 이동(네비게이션) 관리. URL 방식으로 페이지 관리가 가능해 편리함.
* **`flutter_native_splash`**: 앱 시작 시 스플래시 화면(로딩 화면) 자동 생성.

### 2.2 API & Data
* **`dio`**: HTTP 통신 라이브러리. (Spring 백엔드와 통신). `http` 패키지보다 기능이 강력함(Interceptor 등).
* **`flutter_secure_storage`**: 보안 저장소. JWT(Access/Refresh Token)를 안전하게 저장.
* **`json_annotation` / `json_serializable`**: JSON 데이터를 Dart 객체로 편하게 변환.

### 2.3 Map & Location
* **`flutter_naver_map`**: 네이버 지도 공식 SDK 래퍼(Wrapper). 지도 표시, 마커, 오버레이 기능.
* **`geolocator`**: 사용자의 현재 GPS 위치 가져오기.

### 2.4 State Management (상태 관리)
* **`flutter_riverpod`**: 전역 상태 관리 (로그인 정보, 현재 선택된 그룹, 지도 데이터 등 공유).
    * *초보자라면 `Provider`가 조금 더 쉬울 수 있으나, 장기적으로 `Riverpod` 추천.*

---

## 3. 폴더 구조 설계 (Project Structure)

플러터는 폴더 구조가 자유롭지만, 기능(Feature)별로 나누는 것이 유지보수에 좋습니다.

```text
lib/
├── main.dart                  # 앱 진입점 (App Entry Point)
├── app_router.dart            # 라우팅 설정 (GoRouter)
├── common/                    # 공통 위젯 및 상수
│   ├── constants/             # API URL, 색상 코드 등 상수
│   ├── utils/                 # 데이터 포맷팅 등 유틸 함수
│   └── widgets/               # 버튼, 입력창 등 재사용 UI 컴포넌트
├── data/                      # 데이터 레이어 (API 통신)
│   ├── models/                # JSON 데이터 모델 (User, Group, Restaurant)
│   ├── providers/             # Riverpod 상태 공급자
│   └── services/              # API 호출 로직 (Dio Client)
└── features/                  # 핵심 기능별 화면
    ├── auth/                  # 로그인, 회원가입 화면
    ├── map/                   # 지도 메인 화면
    ├── group/                 # 그룹 생성, 초대, 목록 화면
    └── review/                # 리뷰 작성 및 조회 화면

---

## 4. 상세 기능 명세 (Feature Specifications)

백엔드 API(`BACKEND_DATABASE_DESIGN.md`)를 기반으로 구현해야 할 상세 기능입니다.

### 4.1 인증 & 유저 (Auth & User)
* **카카오/네이버 소셜 로그인:**
    * OAuth2 flow를 통한 인증 처리.
    * 백엔드(`/api/v1/auth/login/{provider}`)로 소셜 토큰 전달 및 서비스 JWT(Access/Refresh) 수신.
* **토큰 관리:**
    * `Dio Interceptor`를 사용하여 모든 API 요청 Header에 `Authorization: Bearer <JWT>` 자동 첨부.
    * 401 에러 발생 시 `/api/v1/auth/refresh`를 통한 토큰 갱신 로직 구현.
* **프로필 정보:** 내 닉네임, 프로필 이미지 표시.

### 4.2 그룹 관리 (Group Management)
* **그룹 생성:** 이름 입력 -> 백엔드(`/api/v1/groups`) 호출 -> 6자리 초대 코드 수신 및 표시.
* **코드로 참여:** 6자리 코드 입력 -> 백엔드(`/api/v1/groups/join`) 호출 -> 그룹 입장.
* **내 그룹 목록:** 내가 속한 그룹 리스트 조회(`/api/v1/groups/my`) 및 메인 지도 전환.

### 4.3 지도 & 맛집 (Map & Search)
* **지도 표시:** `flutter_naver_map`을 이용한 그룹별 맛집 마커 표시.
* **맛집 검색 (Proxy):**
    * 앱 내 검색창에서 키워드 입력 -> 백엔드(`/api/v1/search/naver`) 호출.
    * 검색 결과 리스트 표시 (상호명, 주소, 거리 등).
* **맛집 등록:**
    * 검색 결과 중 하나를 선택하여 "내 지도에 추가" 클릭.
    * 백엔드(`/api/v1/maps/{groupId}`) POST 요청으로 장소 정보 저장.
* **좌표계 변환:** 네이버 API 결과를 `WGS84` 위경도로 변환하여 지도 마커 생성 (백엔드에서 처리 권장, 앱에서도 검증).

### 4.4 리뷰 & 커뮤니티 (Review)
* **리뷰 작성:** 특정 맛집 선택 후 별점(1-5)과 텍스트 리뷰 등록(`/api/v1/reviews`).
* **리뷰 조회:** 마커/상세 정보 클릭 시 해당 장소의 그룹 내 리뷰 목록 표시.

---

## 5. 데이터 모델 설계 (Data Models)

`json_serializable`을 사용하여 백엔드 DTO와 매칭되는 Dart 모델을 생성합니다.

### 5.1 User Model
```dart
class User {
  final int userId;
  final String email;
  final String nickname;
  final String profileImage;
}
```

### 5.2 Group Model
```dart
class Group {
  final int groupId;
  final String name;
  final String inviteCode;
  final int memberCount;
}
```

### 5.3 Restaurant Model
```dart
class Restaurant {
  final int restaurantId;
  final String name;
  final double latitude;
  final double longitude;
  final String roadAddress;
}
```

---

## 6. 개발 단계별 체크리스트 (Roadmap)

1. [ ] **Step 1: 환경 설정** (Naver Map Client ID 설정, Dio 세팅)
2. [ ] **Step 2: 인증 구현** (소셜 로그인 연동, JWT Secure Storage 저장)
3. [ ] **Step 3: 그룹 기능** (그룹 생성, 초대 코드 입력, 그룹 목록 전환)
4. [ ] **Step 4: 지도 & 검색** (검색 프록시 연동, 지도 마커 렌더링)
5. [ ] **Step 5: 등록 & 리뷰** (맛집 추가 로직, 리뷰 작성 UI)
6. [ ] **Step 6: 고도화** (Pull to Refresh, 무한 스크롤, 에러 핸들링 UI)
