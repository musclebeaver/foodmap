# 📝 개발 작업 히스토리 (History)

## [2026-03-28] 리포지토리 및 기초 기술 기획
- **내용**: Gourmet Map 프로젝트의 `.clinerules` 및 구조 문서를 파악하고 핵심 기술 문서 초안 작성 작업을 완료하였습니다.
- **산출물**:
  1. `docs/PRD.md`: 제품의 기획 의도 및 핵심 유저 플로우, 성공 지표 등 (Product Requirements Document)
  2. `docs/TRD.md`: 시스템 아키텍처, Frontend/Backend 컴포넌트 조건, 보안 데이터베이스 격리 등 제약조건 설정 (Technical Requirements Document)
  3. `docs/TASKS.md`: 프론트, 백엔드, 인프라스트럭처 전반의 개발 필요 항목을 난이도 하/중/상(서브 태스크 포함)으로 나누어 로드맵 정리
- **특이사항**: 네이버 REST API 정책(크롤링 금지) 및 KATECH 좌표계 대응, AWS Lite 아키텍처 기반의 비용 절감안 모두 TRD/TASKS 목표에 반영 완료.

## [2026-03-28] 프론트/백엔드 기초 셋업 검증 및 Git 구동 가이드
- **내용**: 기존 작성되어 있던 환경 세팅(Spring Boot 3.4.1, Flutter, H2/MySQL, EC2/Docker 설정 등)이 정상적으로 구현되어 있음을 순회 확인하였으며, 이에 따라 `TASKS.md`의 (Low) 단계 완료 상태를 갱신하였습니다. 아울러 안전한 Git 업로드를 위해 공용 `.gitignore` 파일을 작성했습니다.
- **산출물**: 
  - `docs/TASKS.md` (완료 내역 체크 갱신)
  - `/.gitignore` (에디터, 로그, DB 폴더 제외 설정)
