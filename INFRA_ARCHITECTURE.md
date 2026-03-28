# ☁️ AWS Lite Infrastructure for Gourmet Map (Dockerized)

## 1. 인프라 개요 (Overview)
* **목표:** 초기 비용을 최소화(Cost-Effective)하면서, Docker 기반으로 배포 편의성을 확보한 MVP 환경 구축
* **Architecture Pattern:** **Single Public Zone + Docker Compose**
    * 고비용 리소스(NAT Gateway, ALB)를 제거하고 EC2 1대에서 컨테이너로 서비스 운영
* **Region:** Asia Pacific (Seoul) - `ap-northeast-2`

---

## 2. 네트워크 설계 (VPC Network)

### 2.1 VPC 구성
* **VPC CIDR:** `10.0.0.0/16`

### 2.2 Subnet 구성
초기에는 복잡한 3-Tier 대신 **2-Tier (Web/App - DB)** 구조로 단순화합니다.

| Subnet Type | 용도 | 리소스 | 접근 제어 |
| :--- | :--- | :--- | :--- |
| **Public Subnet** | Web/App Server | **EC2 (Docker Host)** | 인터넷 직접 연결 (IGW), Public IP 할당 |
| **Private Subnet** | Database | **RDS (MySQL)** | 외부 접근 차단, EC2에서만 접근 가능 |

> **Note:** EC2가 Public Subnet에 있기 때문에 NAT Gateway 없이도 외부 API(네이버 지도 등) 호출이 가능하여 **월 약 4~5만 원을 절감**할 수 있습니다.

---

## 3. 상세 리소스 설계 (Components)

### 3.1 Compute (Docker Host)
* **Resource:** EC2 (t3.small 권장, 프리티어는 t2.micro)
* **OS:** Amazon Linux 2023 or Ubuntu 22.04 LTS
* **Software Stack:** Docker & Docker Compose
* **Container Architecture (Inside EC2):**
    1.  **Nginx Container (Proxy):** 80(HTTP), 443(HTTPS) 포트 리스닝. SSL 인증서(Let's Encrypt) 처리 후 Spring Container로 토스.
    2.  **Spring Boot Container (App):** 8080 포트 리스닝 (외부 노출 X, 내부 네트워크만 허용).

### 3.2 Database (Managed DB)
* **Resource:** Amazon RDS for MySQL (or MariaDB)
* **Spec:** `db.t3.micro` (프리티어 가능 모델)
* **설정:**
    * **Multi-AZ:** `No` (비용 절감을 위해 단일 AZ 배포, 백업만 활성화).
    * **Public Access:** `No` (보안 필수).
    * **Storage:** 20GB (General Purpose SSD).

### 3.3 Storage
* **Resource:** Amazon S3
* **용도:** 리뷰 사진, 프로필 이미지 등 정적 파일 저장.

---

## 4. 보안 그룹 설계 (Security Groups)

비용을 줄여도 보안 원칙(Chaining)은 지켜야 합니다.

### 4.1 EC2 SG (Web Server)
외부 사용자와 개발자만 접속을 허용합니다.
* **Inbound:**
    * `TCP 80 (HTTP)`: `0.0.0.0/0` (전체 허용)
    * `TCP 443 (HTTPS)`: `0.0.0.0/0` (전체 허용)
    * `TCP 22 (SSH)`: **My IP Only** (개발자 집/회사 IP만 허용)

### 4.2 RDS SG (Database)
절대 외부(0.0.0.0/0)에 열어두지 않습니다.
* **Inbound:**
    * `TCP 3306 (MySQL)`: **Source를 `EC2 SG ID`로 설정** (EC2 내부의 컨테이너만 DB 접속 가능)

---

## 5. 배포 파이프라인 (Docker Workflow)

GitHub Actions를 이용한 자동화 흐름입니다.

1.  **Local Dev:** 코드 작성 및 테스트 (`git push`)
2.  **CI (GitHub Actions):**
    * Gradle Build -> Jar 생성
    * `Dockerfile` 빌드 -> Docker Image 생성
    * Docker Hub (또는 AWS ECR)로 이미지 Push
3.  **CD (Deployment):**
    * GitHub Actions가 EC2에 SSH 접속
    * `docker-compose pull` (새 이미지 다운로드)
    * `docker-compose up -d` (컨테이너 재시작)

---

## 6. 스케일링 로드맵 (Future Plan)

서비스가 성장했을 때(사용자 1,000명 이상) 전환할 계획입니다.

| 단계 | 변경 사항 | 트리거 포인트 |
| :--- | :--- | :--- |
| **Current (Lite)** | Single EC2 + Docker Compose + RDS (Single) | MVP, 사용자 적음 |
| **Step 2 (HA)** | ELB(로드밸런서) 추가, EC2 2대로 확장 (Auto Scaling) | 트래픽 증가로 서버 부하 발생 시 |
| **Step 3 (Standard)** | Private Subnet 도입, NAT Gateway 추가 | 보안 감사 필요 or 기업형 서비스 전환 시 |