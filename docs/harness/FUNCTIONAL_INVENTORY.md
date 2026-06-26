# OpenManager 기능 인벤토리

> SigNoz OSS 기반 OpenManager의 전체 기능 목록입니다.
> 최종 갱신: 2026-06-18
> 버전: v0.3

## 목차

1. [기능 도메인 맵](#1-기능-도메인-맵)
2. [페이지별 기능 목록 (81개)](#2-페이지별-기능-목록)
3. [컨테이너별 기능 목록 (106개)](#3-컨테이너별-기능-목록)
4. [API 모듈 목록 (30개)](#4-api-모듈-목록)
5. [Custom Hooks 목록 (42개)](#5-custom-hooks-목록)
6. [Provider 목록](#6-provider-목록)
7. [Redux Store 구조](#7-redux-store-구조)
8. [Lib 모듈 목록](#8-lib-모듈-목록)
9. [Constants 목록](#9-constants-목록)
10. [Utils 목록](#10-utils-목록)
11. [Parser 목록](#11-parser-목록)
12. [Periscope UI 컴포넌트 목록](#12-periscope-ui-컴포넌트-목록)
13. [Reusable Components 목록](#13-reusable-components-목록)
14. [Assets & Modules 목록](#14-assets--modules-목록)
15. [Backend 패키지 상세](#15-backend-패키지-상세)
16. [Enterprise (ee/) 기능](#16-enterprise-ee-기능)
17. [Deploy 설정 목록](#17-deploy-설정-목록)
18. [Configuration 및 Template 목록](#18-configuration-및-template-목록)
19. [Tests 구조](#19-tests-구조)
20. [Grammar & Parser (Backend)](#20-grammar--parser-backend)
21. [Scripts 목록](#21-scripts-목록)
22. [API 버전 현황](#22-api-버전-현황)
23. [변경 이력](#23-변경-이력)

---

## 1. 기능 도메인 맵

| 도메인 | 설명 | 주요 페이지 | 주요 컨테이너 | 주요 백엔드 패키지 |
|---|---|---|---|---|
| **Services** | 서비스 목록 및 개별 서비스 성능 조회 | /services, /services/:servicename | ServiceApplication, ServiceTable | pkg/querier, pkg/modules/services |
| **Service Map** | 서비스 간 의존성 시각화 | /service-map | - | pkg/querier |
| **Traces** | 트레이스 검색, 상세 조회, Flamegraph | /trace, /trace/:id, /traces-explorer | Trace, TraceDetail, TraceFlameGraph, GantChart, SpanDetailsDrawer 등 8개 | pkg/querier, pkg/modules/tracedetail |
| **Traces Funnels** | 트레이스 퍼널 분석 | /traces/funnels | - | pkg/modules/tracefunnel |
| **Logs** | 로그 탐색, 실시간 로그, 로그 파이프라인 | /logs/logs-explorer, /logs/pipelines | LogsExplorer*, LogDetailedView, LogsFilters, LogsPanelTable 등 21개 | pkg/query-service |
| **Metrics** | 메트릭 탐색 및 분석 | /metrics-explorer/* | MetricsApplication, MetricsExplorer, TimeSeriesView | pkg/querier, pkg/modules/metricsexplorer |
| **Dashboards** | 대시보드 CRUD 및 위젯 관리 | /dashboard, /dashboard/:id | DashboardContainer, GridCardLayout, GridPanelSwitch, NewWidget 등 8개 | pkg/query-service, pkg/modules/dashboard |
| **Alerts** | 알림 규칙, 알림 채널, 알림 히스토리 | /alerts/*, /settings/channels | CreateAlertRule, ListAlertRules, AlertHistory, TriggeredAlerts 등 17개 | pkg/ruler, pkg/alertmanager |
| **Errors/Exceptions** | 예외/에러 수집 및 분석 | /exceptions, /error-detail | AllError, ErrorDetails | pkg/query-service |
| **Infrastructure** | 호스트 및 Kubernetes 모니터링 | /infrastructure-monitoring/* | InfraMonitoringHosts, InfraMonitoringK8s | pkg/modules/inframonitoring |
| **Messaging Queues** | Kafka, Celery 메시징 모니터링 | /messaging-queues/* | MessagingQueues, MessagingQueueHealthCheck | pkg/query-service |
| **Integrations** | 외부 서비스 연동 관리 | /integrations | CloudIntegrations, Integrations | pkg/query-service |
| **Settings** | 조직 설정, 멤버, 역할, 청구 등 | /settings/* | GeneralSettings, OrganizationSettings, MembersSettings, RolesSettings 등 12개 | pkg/authn, pkg/authz, pkg/modules/user |
| **Onboarding** | 초기 설정 및 가이드 | /get-started, /onboarding | OnboardingContainer, OnboardingQuestionaire | - |
| **Auth** | 로그인, 회원가입, 비밀번호 관리 | /login, /signup, /forgot-password | Login, ForgotPassword, ResetPassword | pkg/authn, pkg/authz |
| **API Monitoring** | API 모니터링 | /api-monitoring/explorer | ApiMonitoring | pkg/querier |
| **AI Assistant** | AI 기반 분석 도우미 | /ai-assistant | AIAssistant | - |
| **Usage/Meter** | 사용량 및 요금 정보 | /usage-explorer, /meter/* | MeterExplorer | pkg/modules/organization |
| **Licenses** | 라이선스 관리 | /licenses | Licenses | pkg/licensing |
| **Pipeline** | 로그 파이프라인 관리 | /logs/pipelines | PipelinePage | pkg/query-service |
| **Celery** | Celery 작업 모니터링 | /messaging-queues/celery-task | CeleryOverview, CeleryTask | pkg/query-service |
| **MCP Server** | MCP 서버 설정 | /settings/mcp-server | MCPServerSettings | - |
| **Export** | 데이터 내보내기 | - | ExportPanel | - |
| **Chat Support** | 채팅 지원 | - | ChatSupportGateway, LaunchChatSupport | - |

---

## 2. 페이지별 기능 목록

### 2.1 Services 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-001 | 서비스 목록 조회 | 전체 서비스 목록 및 성능 개요 | /services | pages/Services | pkg/querier, pkg/modules/services | v3 | OSS |
| F-002 | 서비스 메트릭 상세 | 지연시간, 에러율, 처리량 등 | /services/:servicename | pages/MetricsApplication | pkg/querier | v3 | OSS |
| F-003 | Top Level Operations | 서비스 최상위 오퍼레이션 목록 | /services/:servicename/top-level-operations | pages/ServiceTopLevelOperations | pkg/querier | v3 | OSS |
| F-004 | Service Map | 서비스 간 의존성 그래프 | /service-map | modules/Servicemap | pkg/querier | v3 | OSS |

### 2.2 Traces 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-005 | Trace 검색 (필터) | 전통적 Trace 필터/검색 | /trace | pages/Trace | pkg/querier | v3 | OSS |
| F-006 | Trace 상세 (V2) | 개별 Trace 상세 조회 (레거시) | /trace-old/:id | pages/TraceDetailV2 | pkg/query-service | v3 | OSS |
| F-007 | Trace 상세 (V3) | 개별 Trace 상세 조회 (Flamegraph 포함) | /trace/:id | pages/TraceDetailV3Page | pkg/modules/tracedetail, pkg/querier | v3 | OSS |
| F-008 | Traces Explorer | 새로운 Trace 탐색기 | /traces-explorer | pages/TracesExplorer | pkg/querier | v3 | OSS |
| F-009 | Traces Saved Views | Trace 조회 조건 저장 | /traces/saved-views | pages/TracesSaveViews | pkg/modules/savedview | v3 | OSS |
| F-010 | Trace Funnels | Trace 퍼널 분석 | /traces/funnels | pages/TracesFunnels | pkg/modules/tracefunnel | v3 | OSS |
| F-011 | Trace Funnel 상세 | 개별 퍼널 상세 | /traces/funnels/:funnelId | pages/TracesFunnelDetails | pkg/modules/tracefunnel | v3 | OSS |

### 2.3 Logs 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-012 | Logs Explorer | 로그 탐색 및 검색 | /logs/logs-explorer | pages/LogsExplorer | pkg/query-service | v3 | OSS |
| F-013 | Old Logs Explorer | 레거시 로그 탐색기 | /logs/old-logs-explorer | pages/OldLogsExplorer | pkg/query-service | v3 | OSS |
| F-014 | Live Logs | 실시간 로그 스트리밍 | /logs/logs-explorer/live | pages/LiveLogs | pkg/query-service | v3 | OSS |
| F-015 | Logs Pipelines | 로그 파이프라인 설정 | /logs/pipelines | pages/Pipelines | pkg/query-service | v3 | OSS |
| F-016 | Logs Saved Views | 로그 조회 조건 저장 | /logs/saved-views | pages/LogsSaveViews | pkg/modules/savedview | v3 | OSS |
| F-017 | Logs Index Fields | 로그 인덱스 필드 관리 | /logs-explorer/index-fields | pages/LogsIndexToFields | pkg/query-service | v3 | OSS |

### 2.4 Metrics 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-018 | Metrics Explorer | 메트릭 탐색 summary | /metrics-explorer/summary | pages/MetricsExplorer | pkg/modules/metricsexplorer | v3 | OSS |
| F-019 | Metrics Explorer 상세 | 메트릭 상세 탐색 | /metrics-explorer/explorer | pages/MetricsExplorer | pkg/querier | v3 | OSS |
| F-020 | Metrics Explorer Views | 메트릭 저장된 뷰 | /metrics-explorer/views | pages/MetricsExplorer | pkg/modules/savedview | v3 | OSS |

### 2.5 Dashboards 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-021 | Dashboard 목록 | 대시보드 목록 조회 | /dashboard | pages/DashboardsListPage | pkg/modules/dashboard | v1, v3 | OSS |
| F-022 | Dashboard 상세 | 대시보드 위젯 및 패널 | /dashboard/:dashboardId | pages/DashboardPage | pkg/modules/dashboard | v1, v3 | OSS |
| F-023 | Dashboard Widget | 개별 위젯 상세 | /dashboard/:dashboardId/:widgetId | pages/DashboardWidget | pkg/query-service | v1, v3 | OSS |
| F-024 | Public Dashboard | 공개 대시보드 공유 | /public/dashboard/:dashboardId | pages/PublicDashboard | - | - | OSS |

### 2.6 Alerts 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-025 | Alert 목록 | 전체 알림 규칙 목록 | /alerts | pages/AlertList | pkg/ruler | v1 | OSS |
| F-026 | Alert 생성 | 새 알림 규칙 생성 | /alerts/new | pages/CreateAlert | pkg/ruler | v1 | OSS |
| F-027 | Alert 수정 | 알림 규칙 수정 | /alerts/edit | pages/EditRules | pkg/ruler | v1 | OSS |
| F-028 | Alert History | 알림 발생 히스토리 | /alerts/history | pages/AlertHistory | pkg/ruler, pkg/modules/rulestatehistory | v1 | OSS |
| F-029 | Alert Overview | 알림 상세 개요 | /alerts/overview | pages/AlertDetails | pkg/ruler | v1 | OSS |
| F-030 | Alert Channel 목록 | 알림 채널 설정 | /settings/channels | pages/ChannelsEdit | pkg/alertmanager | v1 | OSS |
| F-031 | Alert Channel 생성 | 새 알림 채널 생성 | /settings/channels/new | pages/CreateAlert | pkg/alertmanager | v1 | OSS |
| F-032 | Alert Channel 수정 | 알림 채널 수정 | /settings/channels/edit/:channelId | - | pkg/alertmanager | v1 | OSS |
| F-033 | Planned Downtime | 알림 예약 다운타임 | - | container/PlannedDowntime | - | - | OSS |
| F-034 | Routing Policies | 알림 라우팅 정책 | - | container/RoutingPolicies | - | - | OSS |
| F-035 | Triggered Alerts | 트리거된 알림 목록 | - | container/TriggeredAlerts | pkg/ruler | v1 | OSS |
| F-036 | Anomaly Alert Evaluation | 이상 감지 알림 평가 | - | container/AnomalyAlertEvaluationView | ee/anomaly | - | OM |

### 2.7 Errors/Exceptions 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-037 | Exception 목록 | 예외/에러 목록 | /exceptions | pages/AllErrors | pkg/query-service | v3 | OSS |
| F-038 | Error 상세 | 개별 에러 상세 | /error-detail | pages/ErrorDetails | pkg/query-service | v3 | OSS |

### 2.8 Infrastructure 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-039 | Hosts 모니터링 | 호스트 메트릭 모니터링 | /infrastructure-monitoring/hosts | pages/InfrastructureMonitoring | pkg/modules/inframonitoring | v3 | OSS |
| F-040 | Kubernetes 모니터링 | K8s 클러스터 모니터링 | /infrastructure-monitoring/kubernetes | pages/InfrastructureMonitoring | pkg/modules/inframonitoring | v3 | OSS |

### 2.9 Messaging Queues 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-041 | Kafka 모니터링 | Kafka 메시지 큐 모니터링 | /messaging-queues/kafka | pages/MessagingQueues | pkg/query-service | v3 | OSS |
| F-042 | Kafka 상세 | Kafka 상세 정보 | /messaging-queues/kafka/detail | pages/MessagingQueues | pkg/query-service | v3 | OSS |
| F-043 | Celery Task | Celery 작업 모니터링 | /messaging-queues/celery-task | pages/Celery | pkg/query-service | v3 | OSS |
| F-044 | Messaging 개요 | 메시징 큐 개요 | /messaging-queues/overview | pages/MessagingQueues | pkg/query-service | v3 | OSS |

### 2.10 Integrations 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-045 | Integrations 목록 | 외부 서비스 연동 목록 | /integrations | pages/IntegrationsModulePage | pkg/query-service | v1 | OSS |
| F-046 | Integration 상세 | 개별 연동 상세 설정 | /integrations/:integrationId | pages/IntegrationsDetailsPage | pkg/query-service | v1 | OSS |

### 2.11 Settings 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-047 | 설정 메인 | 전체 설정 페이지 | /settings | pages/Settings | - | - | OSS |
| F-048 | 내 설정 | 사용자 개인 설정 | /settings/my-settings | container/MySettings | pkg/modules/user | v1 | OSS |
| F-049 | 조직 설정 | 조직 정보 관리 | /settings/org-settings | container/OrganizationSettings | pkg/modules/organization | v1 | OSS |
| F-050 | 멤버 관리 | 팀 멤버 관리 | /settings/members | container/MembersSettings | pkg/authn | v1 | OSS |
| F-051 | 역할 관리 | RBAC 역할 관리 | /settings/roles | container/RolesSettings | pkg/authz | v1 | OSS |
| F-052 | Ingestion 설정 | 데이터 수집 설정 | /settings/ingestion-settings | container/IngestionSettings | - | - | OSS |
| F-053 | Service Accounts | 서비스 계정 관리 | /settings/service-accounts | container/ServiceAccountsSettings | pkg/modules/serviceaccount | v1 | OSS |
| F-054 | Shortcuts | 키보드 단축키 | /settings/shortcuts | pages/Shortcuts | - | - | OSS |
| F-055 | MCP Server | MCP 서버 설정 | /settings/mcp-server | container/MCPServerSettings | - | - | OM |
| F-056 | Billing | 청구 및 요금 (Cloud 전용) | /settings/billing | container/BillingContainer | - | - | OSS |
| F-057 | General Settings | 일반 설정 (Cloud) | /settings/general | container/GeneralSettingsCloud | - | - | OSS |
| F-058 | Custom Domain | 커스텀 도메인 설정 | /settings/custom-domain | container/CustomDomainSettings | - | - | OSS |
| F-059 | License 설정 | 라이선스 설정 페이지 | - | container/Licenses | pkg/licensing | v1 | OSS |

### 2.12 Auth 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-060 | 로그인 | 사용자 로그인 | /login | pages/Login | pkg/authn | v1 | OSS |
| F-061 | 회원가입 | 사용자 회원가입 | /signup | pages/SignUp | pkg/authn | v1 | OSS |
| F-062 | 비밀번호 찾기 | 비밀번호 재설정 요청 | /forgot-password | pages/ForgotPassword | pkg/authn | v1 | OSS |
| F-063 | 비밀번호 재설정 | 비밀번호 재설정 | /password-reset | pages/ResetPassword | pkg/authn | v1 | OSS |

### 2.13 Onboarding 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-064 | 온보딩 가이드 | 초기 설정 가이드 | /onboarding | pages/OrgOnboarding | - | - | OSS |
| F-065 | Get Started (기본) | 시작하기 (기본) | /get-started | pages/GettingStarted | - | - | OSS |
| F-066 | Get Started (Cloud) | 시작하기 (Cloud) | /get-started-with-signoz-cloud | pages/OnboardingPageV2 | - | - | OSS |

### 2.14 Usage/Meter 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-067 | Usage Explorer | 사용량 대시보드 | /usage-explorer | pages/UsageExplorerPage | pkg/modules/organization | v1 | OSS |
| F-068 | Meter | 미터링 정보 | /meter | pages/MeterExplorer | pkg/meterreporter | v1 | OSS |
| F-069 | Meter Explorer | 미터링 상세 탐색 | /meter/explorer | pages/MeterExplorer | pkg/meterreporter | v1 | OSS |
| F-070 | Meter Views | 미터링 저장 뷰 | /meter/explorer/views | pages/MeterExplorer | pkg/meterreporter | v1 | OSS |

### 2.15 API Monitoring 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-071 | API Monitoring | API 호출 모니터링 | /api-monitoring/explorer | pages/ApiMonitoring | pkg/querier | v3 | OSS |

### 2.16 AI Assistant 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-072 | AI Assistant | AI 기반 분석 도우미 | /ai-assistant | pages/AIAssistantPage | - | - | OSS |

### 2.17 Licenses 도메인

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-073 | License 관리 | 라이선스 정보 및 관리 | /licenses | pages/License | pkg/licensing | v1 | OSS |

### 2.18 기타/시스템 페이지

| ID | 기능명 | 설명 | 라우트 | Frontend Page | Backend 패키지 | API 버전 | Upstream |
|---|---|---|---|---|---|---|---|
| F-074 | Home | 홈 대시보드 | /home, / | pages/HomePage | - | - | OSS |
| F-075 | Status | 시스템 상태 정보 | /status | pages/Status | pkg/version | - | OSS |
| F-076 | Support | 고객 지원 페이지 | /support | pages/Support | - | - | OSS |
| F-077 | Workspace Locked | 워크스페이스 잠김 | /workspace-locked | pages/WorkspaceLocked | - | - | OSS |
| F-078 | Workspace Suspended | 워크스페이스 정지 | /workspace-suspended | pages/WorkspaceSuspended | - | - | OSS |
| F-079 | Workspace Access Restricted | 워크스페이스 접근 제한 | /workspace-access-restricted | pages/WorkspaceAccessRestricted | - | - | OSS |
| F-080 | Unauthorized | 권한 없음 페이지 | /un-authorized | pages/UnAuthorized | - | - | OSS |
| F-081 | Something Went Wrong | 오류 페이지 | /something-went-wrong | pages/ErrorBoundaryFallback | - | - | OSS |

---

## 3. 컨테이너별 기능 목록

### 3.1 Alerts 도메인 (17개)

| 컨테이너 | 기능 설명 |
|---|---|
| container/CreateAlertRule | 알림 규칙 생성 폼 (Step-by-step) |
| container/CreateAlertV2 | 알림 규칙 생성 V2 |
| container/EditAlertV2 | 알림 규칙 수정 V2 |
| container/EditRules | 알림 규칙 수정 (Form) |
| container/FormAlertRules | 알림 규칙 폼 (공통) |
| container/ListAlertRules | 알림 규칙 목록 (테이블) |
| container/AlertHistory | 알림 발생 히스토리 (차트/타임라인) |
| container/AlertDetailsFilters | 알림 상세 필터 |
| container/TriggeredAlerts | 트리거된 알림 목록 |
| container/AllAlertChannels | 모든 알림 채널 목록 |
| container/CreateAlertChannels | 알림 채널 생성 |
| container/EditAlertChannels | 알림 채널 수정 |
| container/FormAlertChannels | 알림 채널 폼 (공통) |
| container/PlannedDowntime | 알림 예약 다운타임 설정 |
| container/RoutingPolicies | 알림 라우팅 정책 관리 |
| container/AnomalyAlertEvaluationView | 이상 감지 알림 평가 결과 뷰 |

### 3.2 App Shell 도메인 (6개)

| 컨테이너 | 기능 설명 |
|---|---|
| container/AppLayout | 메인 앱 레이아웃 (Header + SideNav + Content) |
| container/SideNav | 좌측 사이드 네비게이션 |
| container/TopNav | 상단 네비게이션 바 |
| container/FullScreenHeader | 전체화면 모드 헤더 |
| container/GoToTop | 스크롤 탑 버튼 |
| container/Home | 홈 페이지 컨텐츠 |

### 3.3 Traces 도메인 (8개)

| 컨테이너 | 기능 설명 |
|---|---|
| container/Trace | 트레이스 검색/필터 메인 |
| container/TraceDetail | 트레이스 상세 정보 |
| container/TraceFlameGraph | 트레이스 Flamegraph 시각화 |
| container/TraceWaterfall | 트레이스 Waterfall 차트 |
| container/TraceMetadata | 트레이스 메타데이터 표시 |
| container/SpanDetailsDrawer | Span 상세 Drawer |
| container/GantChart | Gantt 차트 뷰 |
| container/PaginatedTraceFlamegraph | 페이지네이션된 Flamegraph |

### 3.4 Logs 도메인 (21개)

| 컨테이너 | 기능 설명 |
|---|---|
| container/LogsExplorerChart | 로그 탐색 차트 |
| container/LogsExplorerList | 로그 탐색 리스트 |
| container/LogsExplorerTable | 로그 탐색 테이블 |
| container/LogsExplorerContext | 로그 탐색 컨텍스트 |
| container/LogsExplorerViews | 로그 저장된 뷰 |
| container/LogsAggregate | 로그 집계 뷰 |
| container/LogsSearchFilter | 로그 검색 필터 |
| container/LogsFilters | 로그 필터 패널 |
| container/LogsTable | 로그 테이블 |
| container/LogsPanelTable | 로그 패널 테이블 |
| container/LogDetailedView | 로그 상세 뷰 |
| container/LogsContextList | 로그 컨텍스트 리스트 |
| container/LogsIndexToFields | 로그 인덱스 → 필드 매핑 |
| container/LiveLogs | 실시간 로그 뷰 |
| container/LogLiveTail | 실시간 로그 Tail |
| container/LogControls | 로그 컨트롤 (일시정지/재개 등) |
| container/LogsLoading | 로그 로딩 상태 |
| container/LogsError | 로그 에러 상태 |
| container/NoLogs | 로그 없음 상태 |
| container/EmptyLogsSearch | 빈 로그 검색 상태 |
| container/LogExplorerQuerySection | 로그 탐색 쿼리 섹션 |

### 3.5 Dashboard 도메인 (8개)

| 컨테이너 | 기능 설명 |
|---|---|
| container/DashboardContainer | 대시보드 메인 컨테이너 |
| container/ListOfDashboard | 대시보드 목록 |
| container/GridCardLayout | 대시보드 그리드 카드 레이아웃 |
| container/GridPanelSwitch | 그리드 패널 전환 |
| container/GridTableComponent | 그리드 테이블 컴포넌트 |
| container/GridValueComponent | 그리드 값 컴포넌트 |
| container/NewWidget | 새 위젯 생성/편집 |
| container/PanelWrapper | 패널 래퍼 |

### 3.6 Infrastructure 도메인 (2개)

| 컨테이너 | 기능 설명 |
|---|---|
| container/InfraMonitoringHosts | 호스트 인프라 모니터링 |
| container/InfraMonitoringK8s | Kubernetes 인프라 모니터링 |

### 3.7 Settings 도메인 (12개)

| 컨테이너 | 기능 설명 |
|---|---|
| container/GeneralSettings | 일반 설정 |
| container/GeneralSettingsCloud | Cloud 일반 설정 |
| container/OrganizationSettings | 조직 설정 |
| container/MembersSettings | 멤버 설정 |
| container/RolesSettings | 역할 설정 |
| container/IngestionSettings | 데이터 수집 설정 |
| container/MySettings | 내 설정 |
| container/ServiceAccountsSettings | 서비스 계정 설정 |
| container/BillingContainer | 청구/결제 설정 |
| container/CustomDomainSettings | 커스텀 도메인 설정 |
| container/MCPServerSettings | MCP 서버 설정 |
| container/Licenses | 라이선스 설정 |

### 3.8 기타 도메인 (26개)

| 컨테이너 | 도메인 | 기능 설명 |
|---|---|---|
| container/Login | Auth | 로그인 폼 |
| container/ForgotPassword | Auth | 비밀번호 찾기 폼 |
| container/ResetPassword | Auth | 비밀번호 재설정 폼 |
| container/ServiceApplication | Services | 서비스 애플리케이션 메트릭 |
| container/ServiceTable | Services | 서비스 테이블 |
| container/MetricsApplication | Metrics | 메트릭 애플리케이션 상세 |
| container/MetricsExplorer | Metrics | 메트릭 탐색기 |
| container/TimeSeriesView | Metrics | 시계열 차트 뷰 |
| container/QueryBuilder | Query | 쿼리 빌더 UI |
| container/QueryTable | Query | 쿼리 결과 테이블 |
| container/MessagingQueues | Messaging | 메시징 큐 대시보드 |
| container/MessagingQueueHealthCheck | Messaging | 메시징 큐 상태 체크 |
| container/CeleryOverview | Messaging | Celery 개요 |
| container/CeleryTask | Messaging | Celery 작업 상세 |
| container/CloudIntegrations | Integrations | 클라우드 통합 설정 |
| container/Integrations | Integrations | 통합 목록/상세 |
| container/ChatSupportGateway | Support | 채팅 지원 게이트웨이 |
| container/LaunchChatSupport | Support | 채팅 지원 실행 |
| container/ExportPanel | Export | 데이터 내보내기 패널 |
| container/AIAssistant | AI | AI 어시스턴트 채팅 |
| container/ApiMonitoring | API | API 모니터링 |
| container/MeterExplorer | Usage | 사용량 미터링 탐색기 |
| container/OnboardingContainer | Onboarding | 온보딩 컨테이너 |
| container/OnboardingQuestionaire | Onboarding | 온보딩 설문 |
| container/OnboardingV2Container | Onboarding | 온보딩 V2 컨테이너 |
| container/PipelinePage | Pipeline | 로그 파이프라인 페이지 |

---

## 4. API 모듈 목록

| API 모듈 | 엔드포인트 패턴 | 기능 도메인 | 생성/수동 |
|---|---|---|---|
| api/ (index.ts) | Axios instance, interceptor, `/sessions/rotate` | Core HTTP client | 수동 |
| api/apiV1.ts | Base URL constants (`/api/v1/` ~ `/api/v5/`) | Base URL | 수동 |
| api/alerts/ | `GET /alerts`, `POST /rules/{id}/history/stats` | Alert History | 수동 |
| api/billing/ | `POST /usage` | Billing | 수동 |
| api/browser/ | localStorage / sessionStorage helpers | Browser Storage | 수동 |
| api/changelog/ | `GET https://api.github.com/.../releases/latest` | Release Notes | 수동 |
| api/channels/ | `GET/POST/DELETE/PUT /channels/{id}`, `POST /testChannel` | Alert Channels | 수동 |
| api/common/ | `POST /event` | Event Logging | 수동 |
| api/dashboard/ | `GET /dashboards`, `POST /dashboards`, `GET/PUT/DELETE /dashboards/{id}`, `POST /dashboards/{id}/import` | Dashboard CRUD | 수동 |
| api/disks/ | `GET /disks/{uuid}` | Disk Info | 수동 |
| api/dynamicVariables/ | `POST /dynamicVariables/preview` | Dynamic Variables | 수동 |
| api/errors/ | `GET /errors`, `GET /errors/{groupId}/...` | Error Tracking | 수동 |
| api/infraMonitoring/ | `GET /infra/{metricType}/hosts`, `GET /infra/{metricType}/kubernetes` | Infrastructure Monitoring | 수동 |
| api/logs/ | `GET /logs/...`, `POST /logs/...` (aggregates, live, pipes, tails 등) | Logs | 수동 |
| api/metrics/ | `GET /metrics/new`, `GET /metrics/{metricType}/...` | Metrics | 수동 |
| api/messagingQueues/ | `GET /messaging-queues/...` | Messaging Queues | 수동 |
| api/pipeline/ | `GET/POST/PUT/DELETE /pipelines`, `/preview`, `/postable` | Logs Pipelines | 수동 |
| api/queryBuilder/ | `GET /query_range`, `POST /query_range`, `POST /autocomplete/...` | Query Builder | 수동 |
| api/querySuggestions/ | `GET /query/suggestions` | Query Suggestions | 수동 |
| api/quickFilters/ | Various quick filter endpoints | Quick Filters | 수동 |
| api/routingPolicies/ | Routing policy endpoints | Routing Policies | 수동 |
| api/saveView/ | Save view CRUD | Saved Views | 수동 |
| api/settings/ | `GET /settings`, Org settings, Retention | Settings | 수동 |
| api/thirdPartyApis/ | Third-party API integration endpoints | Third Party APIs | 수동 |
| api/trace/ | `GET /traces`, `POST /traces`, `GET /services/list`, span detail endpoints | Traces | 수동 |
| api/traceFunnels/ | `GET /tracefunnels`, `POST /tracefunnels` | Trace Funnels | 수동 |
| api/v1/ | v1 legacy endpoints (auth, org, licenses, rules, channels) | Legacy API v1 | 수동 |
| api/v2/ | v2 endpoints | API v2 | 수동 |
| api/v3/ | v3 endpoints | API v3 | 수동 |
| api/v5/ | v5 endpoints | API v5 | 수동 |
| api/generated/ | **react-query generated hooks** (orval): `GET/POST/PUT/DELETE` for Alerts, Channels, Dashboards, Integrations, Rules, Settings, Traces, etc. | Generated API | 생성 |

---

## 5. Custom Hooks 목록

### 5.1 Core/Infrastructure Hooks

| Hook | 기능 설명 |
|---|---|
| hooks/useDarkMode | 테마 (light/dark/system) 토글, localStorage 저장 |
| hooks/useTimezoneFormatter | 시간대별 타임스탬프 포맷 변환 (LRU 캐시) |
| hooks/useScrollToTop | 스크롤 탑 버튼 표시/숨김 |
| hooks/useActiveLicenseV3 | 활성 라이선스 조회 (EE 기능 게이팅) |
| hooks/useAuthZ | 권한 체크 (IsAdminPermission, IsEditorPermission, IsViewerPermission) |
| hooks/useComponentPermission | 컴포넌트별 허용 역할 매핑 |
| hooks/useGetFeatureFlag | 기능 플래그 목록 조회 |
| hooks/useInitializeOverlayScrollbar | Overlay Scrollbar 초기화 |
| hooks/useEventSourceEvent | Server-Sent Events (SSE) 수신 |
| hooks/useDownloadOptionsMenu | 다운로드 옵션 메뉴 |
| hooks/useDragColumns | 테이블 컬럼 드래그 재정렬 |
| hooks/hotkeys/useKeyboardHotkeys | 키보드 단축키 시스템 |

### 5.2 Feature-specific Hooks

| Hook | 기능 설명 |
|---|---|
| hooks/dashboard/* | 대시보드 CRUD, 위젯 관리 |
| hooks/logs/* | 로그 검색, 필터, 실시간 로그, 집계 |
| hooks/trace/* | 트레이스 검색, 상세, 속성 |
| hooks/queryBuilder/* | 쿼리 빌더 상태 관리 |
| hooks/querySuggestions/* | 쿼리 자동완성 제안 |
| hooks/queryPagination/* | 쿼리 페이지네이션 |
| hooks/dynamicVariables/* | 동적 변수 관리 |
| hooks/saveViews/* | 저장된 뷰 관리 |
| hooks/infraMonitoring/* | 인프라 모니터링 상태 |
| hooks/messagingQueue/* | 메시징 큐 상태 |
| hooks/integration/* | 통합 관리 |
| hooks/member/* | 멤버 관리 |
| hooks/serviceAccount/* | 서비스 계정 관리 |
| hooks/routingPolicies/* | 라우팅 정책 |
| hooks/thirdPartyApis/* | 서드파티 API 관리 |
| hooks/spanDetails/* | Span 상세 정보 |
| hooks/apDex/* | Apdex 점수 계산 |
| hooks/metricsExplorer/* | 메트릭 탐색기 |
| hooks/TracesFunnels/* | 트레이스 퍼널 분석 |
| hooks/Integrations/* | 통합 설정 |
| hooks/ResizeTable/* | 테이블 리사이즈 |
| hooks/useResourceAttribute | 리소스 속성 관리 |

---

## 6. Provider 목록

| Provider | 기능 설명 |
|---|---|
| providers/App/App | 앱 상태 (user, org, featureFlags, license, isLoggedIn 등) |
| providers/Dashboard/* | 대시보드 컨텍스트 |
| providers/preferences/* | 사용자 환경설정 컨텍스트 |
| providers/QueryBuilder | 쿼리 빌더 컨텍스트 |
| providers/cmdKProvider | Cmd+K 명령 팔레트 컨텍스트 |
| providers/ErrorModalProvider | 에러 모달 전역 컨텍스트 |

---

## 7. Redux Store 구조

| Store Slice | 설명 |
|---|---|
| store/reducers/metrics | 메트릭 데이터 리듀서 |
| store/globalTime | 글로벌 시간 범위 상태 |
| store/actions/metrics | 메트릭 액션 |
| store/reducers/ | 기타 리듀서 |

---

## 8. Lib 모듈 목록

| Lib | 설명 |
|---|---|
| lib/dashboard/* | 대시보드 유틸리티 |
| lib/dashboardVariables | 대시보드 변수 관리 |
| lib/newQueryBuilder | 새 쿼리 빌더 로직 |
| lib/query/* | 쿼리 관련 유틸리티 |
| lib/logql/* | LogQL 파싱/변환 |
| lib/logs/* | 로그 관련 유틸리티 |
| lib/uPlotLib/* | uPlot 차트 라이브러리 래퍼 |
| lib/uPlotV2/* | uPlot V2 차트 라이브러리 래퍼 |
| lib/getStartAndEndTime | 시간 범위 계산 |

---

## 9. Constants 목록

| 파일 | 설명 |
|---|---|
| constants/routes.ts | 모든 라우트 경로 정의 (94개) |
| constants/api.ts | API 관련 상수 |
| constants/features.ts | 기능 플래그 키 정의 |
| constants/panelTypes.ts | 대시보드 패널 타입 |
| constants/query.ts | 쿼리 관련 상수 |
| constants/queryBuilder.ts | 쿼리 빌더 설정 |
| constants/queryBuilderOperators.ts | 쿼리 빌더 연산자 |
| constants/queryBuilderFilterConfig.ts | 쿼리 빌더 필터 설정 |
| constants/queryFunctionOptions.ts | 쿼리 함수 옵션 |
| constants/queryCacheTime.ts | 쿼리 캐시 시간 |
| constants/reactQuery.ts | React Query 설정 |
| constants/reactQueryKeys.ts | React Query 키 |
| constants/alerts.ts | 알림 관련 상수 |
| constants/apDex.ts | Apdex 관련 상수 |
| constants/app.ts | 앱 설정 상수 |
| constants/card.ts | 카드 컴포넌트 상수 |
| constants/changelog.ts | 체인지로그 상수 |
| constants/dateTimeFormats.ts | 날짜/시간 포맷 |
| constants/env.ts | 환경변수 상수 |
| constants/events.ts | 이벤트 상수 |
| constants/global.ts | 글로벌 상수 |
| constants/liveTail.ts | 실시간 로그 Tail 상수 |
| constants/localStorage.ts | localStorage 키 |
| constants/sessionStorage.ts | sessionStorage 키 |
| constants/onboarding.ts | 온보딩 상수 |
| constants/optionsFormatTypes.ts | 옵션 포맷 타입 |
| constants/orgPreferences.ts | 조직 환경설정 |
| constants/regExp.ts | 정규표현식 상수 |
| constants/resourceAttributes.ts | 리소스 속성 |
| constants/shortcutActions.tsx | 단축키 액션 |
| constants/shortcuts/globalShortcuts.ts | 글로벌 단축키 |
| constants/shortcuts/DashboardShortcuts.ts | 대시보드 단축키 |
| constants/shortcuts/QBShortcuts.ts | 쿼리 빌더 단축키 |
| constants/shortcuts/LogsExplorerShortcuts.ts | 로그 탐색기 단축키 |
| constants/shortcuts/TimezonePickerShortcuts.ts | 시간대 선택기 단축키 |
| constants/theme.ts | 테마 상수 |
| constants/userPreferences.ts | 사용자 환경설정 |
| constants/antlrQueryConstants.ts | ANTLR 쿼리 상수 |

---

## 10. Utils 목록

| Utils 디렉토리 | 설명 |
|---|---|
| utils/dashboard/* | 대시보드 유틸리티 함수 |
| utils/form/* | 폼 유틸리티 함수 |
| utils/permission/* | 권한 유틸리티 함수 |
| utils/fixtures/* | 테스트 Fixture 데이터 |
| utils/__tests__/* | 유틸리티 테스트 |

---

## 11. Parser 목록

| Parser 파일 | 설명 |
|---|---|
| parser/FilterQueryLexer.ts | FilterQuery ANTLR Lexer (TS) |
| parser/FilterQueryParser.ts | FilterQuery ANTLR Parser (TS) |
| parser/FilterQueryVisitor.ts | FilterQuery ANTLR Visitor (TS) |
| parser/FilterQueryListener.ts | FilterQuery ANTLR Listener (TS) |
| parser/FilterQuery.tokens | FilterQuery 토큰 정의 |
| parser/TraceOperatorParser/TraceOperatorGrammarLexer.ts | TraceOperator ANTLR Lexer (TS) |
| parser/TraceOperatorParser/TraceOperatorGrammarParser.ts | TraceOperator ANTLR Parser (TS) |
| parser/TraceOperatorParser/TraceOperatorGrammarVisitor.ts | TraceOperator ANTLR Visitor (TS) |
| parser/TraceOperatorParser/TraceOperatorGrammarListener.ts | TraceOperator ANTLR Listener (TS) |
| parser/analyzeQuery.ts | 쿼리 분석 유틸리티 |

---

## 12. Periscope UI 컴포넌트 목록

> periscope/는 재사용 가능한 UI 컴포넌트 라이브러리입니다.

| 컴포넌트 | 설명 |
|---|---|
| periscope/components/BetaTag | 베타 태그 배지 |
| periscope/components/Card | 카드 UI 컴포넌트 |
| periscope/components/ContextMenu | 컨텍스트 메뉴 |
| periscope/components/CopyToClipboard | 클립보드 복사 |
| periscope/components/DataStateRenderer | 데이터 상태 (로딩/에러/빈 상태) 렌더러 |
| periscope/components/DataViewer | 데이터 뷰어 |
| periscope/components/ExpandableValue | 확장 가능한 값 표시 |
| periscope/components/FloatingPanel | 플로팅 패널 |
| periscope/components/JsonView | JSON 뷰어 |
| periscope/components/KeyValueLabel | 키-값 라벨 |
| periscope/components/LineClampedText | 라인 제한 텍스트 |
| periscope/components/PaginationInfoText | 페이지네이션 정보 텍스트 |
| periscope/components/PrettyView | 예쁜 뷰 (검색/필터 + 고정 필드) |
| periscope/components/ResizableBox | 리사이즈 가능한 박스 |
| periscope/components/SeeMore | "더보기" 컴포넌트 |
| periscope/components/SortableList | 정렬 가능한 리스트 |

---

## 13. Reusable Components 목록

| 컴포넌트 | 도메인 | 기능 설명 |
|---|---|---|
| components/AlertBreadcrumb | Alerts | 알림 브레드크럼 |
| components/AlertDetailsFilters | Alerts | 알림 상세 필터 |
| components/Alerts | Alerts | 알림 관련 공통 컴포넌트 |
| components/AppLoading | Shell | 앱 로딩 화면 |
| components/AuthError | Auth | 인증 에러 표시 |
| components/AuthPageContainer | Auth | 인증 페이지 컨테이너 |
| components/AuthZTooltip | Auth | 권한 툴팁 |
| components/Badges | Common | 배지 컴포넌트 |
| components/CeleryOverview | Messaging | Celery 개요 |
| components/CeleryTask | Messaging | Celery 작업 |
| components/ChangePercentagePill | Common | 변경율 표시 필 |
| components/ChangelogModal | Common | 체인지로그 모달 |
| components/ChatSupportGateway | Support | 채팅 지원 게이트웨이 |
| components/ClientSideQBSearch | Query | 클라이언트측 QB 검색 |
| components/CloudIntegrations | Integrations | 클라우드 통합 |
| components/CodeBlock | Common | 코드 블록 |
| components/CreateServiceAccountModal | Settings | 서비스 계정 생성 모달 |
| components/CustomTimePicker | Common | 커스텀 시간 선택기 |
| components/DetailsPanel | Common | 상세 패널 |
| components/DownloadOptionsMenu | Common | 다운로드 옵션 메뉴 |
| components/DraggableTableRow | Common | 드래그 가능 테이블 행 |
| components/EditMemberDrawer | Settings | 멤버 수정 Drawer |
| components/Editor | Common | 코드 에디터 |
| components/ErrorBoundaryHOC | Common | 에러 바운더리 HOC |
| components/ErrorInPlace | Common | 인플레이스 에러 |
| components/ErrorModal | Common | 에러 모달 |
| components/ErrorPopover | Common | 에러 팝오버 |
| components/ExplorerCard | Common | 탐색기 카드 |
| components/FieldsSelector | Common | 필드 선택기 |
| components/GlobalTimeStoreAdapter | Common | 글로벌 시간 스토어 어댑터 |
| components/Graph | Dashboard | 그래프 차트 |
| components/GuardAuthZ | Auth | 권한 가드 |
| components/Header | Shell | 헤더 |
| components/HeaderRightSection | Shell | 헤더 우측 영역 |
| components/HostMetricsDetail | Infrastructure | 호스트 메트릭 상세 |
| components/HttpStatusBadge | Common | HTTP 상태 배지 |
| components/Input | Common | 입력 컴포넌트 |
| components/InputWithLabel | Common | 라벨 있는 입력 |
| components/InviteMembersModal | Settings | 멤버 초대 모달 |
| components/LaunchChatSupport | Support | 채팅 지원 실행 |
| components/LearnMore | Common | 더 알아보기 링크 |
| components/Loadable | Common | 로더블 (Lazy Loading) |
| components/LogDetail | Logs | 로그 상세 |
| components/Logs | Logs | 로그 컴포넌트 |
| components/LogsFormatOptionsMenu | Logs | 로그 포맷 옵션 메뉴 |
| components/MarkdownRenderer | Common | 마크다운 렌더러 |
| components/MembersTable | Settings | 멤버 테이블 |
| components/MessageTip | Common | 메시지 팁 |
| components/MessagingQueueHealthCheck | Messaging | 메시징 큐 상태 체크 |
| components/MessagingQueues | Messaging | 메시징 큐 |
| components/NewSelect | Common | 새 Select |
| components/NoAuthBanner | Auth | 인증 없음 배너 |
| components/NotFound | Common | 404 페이지 |
| components/Noz | Common | 내부 Noz 유틸리티 |
| components/OrderBy | Query | 정렬 기준 선택 |
| components/OverflowInputToolTip | Common | 오버플로우 입력 툴팁 |
| components/OverlayScrollbar | Common | 오버레이 스크롤바 |
| components/PermissionDeniedCallout | Auth | 권한 거부 콜아웃 |
| components/PermissionDeniedFullPage | Auth | 권한 거부 전체 페이지 |
| components/QueryBuilderV2 | Query | 쿼리 빌더 V2 |
| components/QueryCancelledPlaceholder | Query | 쿼리 취소 플레이스홀더 |
| components/QuickFilters | Query | 빠른 필터 |
| components/RefreshPaymentStatus | Billing | 결제 상태 새로고침 |
| components/ResizeTable | Common | 테이블 리사이즈 |
| components/RolesSelect | Settings | 역할 선택 |
| components/RouteTab | Shell | 라우트 탭 |
| components/ServiceAccountDrawer | Settings | 서비스 계정 Drawer |
| components/ServiceAccountsTable | Settings | 서비스 계정 테이블 |
| components/ShiftOverlay | Shell | Shift 오버레이 |
| components/SignozModal | Common | SigNoz 모달 |
| components/SignozRadioGroup | Common | SigNoz 라디오 그룹 |
| components/SpanHoverCard | Traces | Span 호버 카드 |
| components/Spinner | Common | 스피너/로딩 |
| components/Styled | Common | 스타일드 컴포넌트 |
| components/TableRenderer | Common | 테이블 렌더러 |
| components/TableV3 | Common | 테이블 V3 |
| components/TanStackTableView | Common | TanStack 테이블 뷰 |
| components/TextToolTip | Common | 텍스트 툴팁 |
| components/TimePreferenceDropDown | Common | 시간 설정 드롭다운 |
| components/TimelineV2 | Common | 타임라인 V2 |
| components/TimelineV3 | Common | 타임라인 V3 |
| components/TypicalOverlayScrollbar | Common | 일반 오버레이 스크롤바 |
| components/Uplot | Charts | uPlot 차트 |
| components/ValueGraph | Charts | 값 그래프 |
| components/VirtuosoOverlayScrollbar | Common | Virtuoso 오버레이 스크롤바 |
| components/WarningPopover | Common | 경고 팝오버 |
| components/YAxisUnitSelector | Charts | Y축 단위 선택기 |
| components/cmdKPalette | Shell | Cmd+K 명령 팔레트 |
| components/createGuardedRoute | Auth | 권한 가드 라우트 생성 |

---

## 14. Assets & Modules 목록

### 14.1 Assets

| 디렉토리 | 설명 |
|---|---|
| assets/AlertHistory | 알림 히스토리 관련 에셋 |
| assets/CustomIcons | 커스텀 아이콘 |
| assets/Dashboard | 대시보드 관련 에셋 |
| assets/Icons | 아이콘 세트 |
| assets/Images | 이미지 파일 |
| assets/Integrations | 통합 관련 에셋 |
| assets/Logos | 로고 이미지 |
| assets/Lotties | Lottie 애니메이션 |
| assets/TraceDetail | 트레이스 상세 관련 에셋 |
| assets/svgs | SVG 아이콘 |

### 14.2 Modules (Frontend)

| 모듈 | 설명 |
|---|---|
| modules/Servicemap | Service Map 페이지 |
| modules/Usage | 사용량 페이지 |

### 14.3 Typings / i18n / Tests

| 디렉토리 | 설명 |
|---|---|
| typings/ | TypeScript 타입 선언 |
| ReactI18/ | React i18n 국제화 |
| __tests__/ | 통합 테스트 |
| tests/ | 추가 테스트 |
| mocks-server/ | Mock 서버 설정 및 Mock 데이터 |
| mocks-server/__mockdata__ | Mock 서버용 Fixture 데이터 |

---

## 15. Backend 패키지 상세

### 15.1 Core 패키지

| 패키지 | 기능 설명 | API 제공 | 주요 의존 |
|---|---|---|---|
| pkg/querier/ | 쿼리 실행 엔진 (PromQL, ClickHouseSQL, TraceOperator, Builder Query) | Yes | querybuilder, telemetrystore, prometheus, flagger |
| pkg/query-service/ | REST API 계층 (HTTP 핸들러, ClickHouse 리더, 규칙 엔진, 통합 관리) | Yes | querybuilder, types, valuer |
| pkg/querybuilder/ | ClickHouse SQL AST 재작성 (집계, HAVING, WHERE, CTE) | No | types/querybuildertypes, flagger |
| pkg/ruler/ | 알림 규칙 CRUD + 평가 상태 + 테스트 알림 | Yes | types/ruletypes, alertmanager |
| pkg/alertmanager/ | 알림 배치, 전송, 템플릿, 스토어 | Yes | alertmanagerstore, nfmanager |
| pkg/authn/ | 사용자 인증 (비밀번호, 콜백, JWT) | Yes | authnstore, callbackauthn |
| pkg/authz/ | OpenFGA 기반 RBAC 인가 | Yes | authzstore, openfgaauthz |
| pkg/sqlstore/ | SQLite 저장소 (메타데이터, 사용자, 설정) | Yes | sqlschema |
| pkg/sqlschema/ | SQLite 스키마 관리 + 마이그레이션 | No | - |

### 15.2 Infra 패키지

| 패키지 | 기능 설명 |
|---|---|
| pkg/telemetrystore/ | ClickHouse 텔레메트리 저장소 |
| pkg/cache/ | 메모리/Redis 캐시 |
| pkg/config/ | 파일/환경변수 설정 |
| pkg/flagger/ | 기능 플래그 |
| pkg/http/ | HTTP 서버, 미들웨어, 렌더링 |
| pkg/prometheus/ | ClickHouse 기반 PromQL 실행 |
| pkg/tokenizer/ | JWT/Opaque 토큰 생성/검증 |
| pkg/sharder/ | 샤딩 (Noop/Single) |
| pkg/pprof/ | 프로파일링 |

### 15.3 기능 모듈 (pkg/modules/)

| 모듈 | 기능 설명 |
|---|---|
| modules/services | 서비스 조회 |
| modules/tracedetail | 트레이스 상세 |
| modules/tracefunnel | 트레이스 퍼널 |
| modules/metricsexplorer | 메트릭 탐색 |
| modules/dashboard | 대시보드 |
| modules/inframonitoring | 인프라 모니터링 |
| modules/logspipeline | 로그 파이프라인 |
| modules/savedview | 저장된 뷰 |
| modules/rulestatehistory | 규칙 상태 히스토리 |
| modules/user | 사용자 관리 |
| modules/organization | 조직 관리 |
| modules/serviceaccount | 서비스 계정 |
| modules/cloudintegration | 클라우드 통합 |
| modules/authdomain | 인증 도메인 |
| modules/apdex | Apdex 점수 |
| modules/fields | 필드 관리 |
| modules/quickfilter | 빠른 필터 |
| modules/retention | 데이터 보존 정책 |
| modules/spanpercentile | Span 백분위수 |
| modules/spanmapper | Span 매핑 |
| modules/tag | 태그 관리 |
| modules/thirdpartyapi | 서드파티 API |
| modules/promote | 프로모션/업그레이드 |
| modules/preference | 사용자 환경설정 |
| modules/llmpricingrule | LLM 가격 규칙 |
| modules/session | 세션 관리 |
| modules/rawdataexport | 원시 데이터 내보내기 |
| modules/semiotic | 시미오틱 분석 |
| modules/analytics | 분석/통계 |

### 15.4 유틸리티 패키지

| 패키지 | 기능 설명 |
|---|---|
| pkg/types/ | 50+ 타입 패키지 (alertmanagertypes, ruletypes, servicetypes 등) |
| pkg/valuer/ | 값 평가/변환 |
| pkg/variables/ | ClickHouse 변수 |
| pkg/version/ | 버전 정보 |
| pkg/units/ | 단위 변환 |
| pkg/parser/ | ANTLR 기반 필터 쿼리 파서 |
| pkg/auditor/ | 감사 로그 |
| pkg/analytics/ | Segment/PostHog 분석 |
| pkg/emailing/ | SMTP 이메일 발송 |
| pkg/instrumentation/ | OpenTelemetry 계측 |
| pkg/smtp/ | SMTP 클라이언트 |
| pkg/templating/ | Markdown 템플릿 렌더링 |
| pkg/web/ | 웹 서버 (Router) |
| pkg/zeus/ | Zeus 통합 (Noop) |
| pkg/gateway/ | 게이트웨이 (Noop) |
| pkg/licensing/ | 라이선스 (Noop) |
| pkg/metercollector/ | 메트릭 수집 |
| pkg/meterreporter/ | 메트릭 리포트 |
| pkg/statsreporter/ | 통계 리포트 |
| pkg/identn/ | API Key / Impersonation 식별 |
| pkg/transition/ | 상태 전이 |
| pkg/factory/ | 팩토리 패턴 |
| pkg/errors/ | 에러 처리 |
| pkg/contextlinks/ | 컨텍스트 링크 |
| pkg/global/ | 글로벌 설정 |
| pkg/sqlmigration/ | SQL 마이그레이션 (086_migrate_ci_dashboards, 088_migrate_ii_dashboards) |
| pkg/sqlmigrator/ | SQL 마이그레이션 관리자 |

---

## 16. Enterprise (ee/) 기능

| 패키지 | 설명 |
|---|---|
| ee/anomaly/ | 이상 감지 (Anomaly Detection) |
| ee/auditor/ | 엔터프라이즈 감사 로그 |
| ee/authn/ | 엔터프라이즈 인증 (SSO, SAML 등) |
| ee/authz/ | 엔터프라이즈 권한 인가 |
| ee/gateway/ | 엔터프라이즈 게이트웨이 |
| ee/licensing/ | 엔터프라이즈 라이선스 관리 |
| ee/metercollector/ | 엔터프라이즈 메트릭 수집 |
| ee/meterreporter/ | 엔터프라이즈 메트릭 리포트 |
| ee/modules/cloudintegration | 엔터프라이즈 클라우드 통합 모듈 |
| ee/modules/dashboard | 엔터프라이즈 대시보드 모듈 |
| ee/querier/ | 엔터프라이즈 쿼리 엔진 |
| ee/query-service/ | 엔터프라이즈 쿼리 서비스 |
| ee/sqlschema/ | 엔터프라이즈 SQL 스키마 |
| ee/sqlstore/ | 엔터프라이즈 SQL 스토어 |
| ee/zeus/ | 엔터프라이즈 Zeus 통합 |

**참고**: ee/ 디렉토리는 보호 영역(Protected Area)으로, 명시적 승인 없이 수정하지 않습니다.

---

## 17. Deploy 설정 목록

| 경로 | 설명 |
|---|---|
| deploy/install.sh | 설치 스크립트 |
| deploy/common/clickhouse/ | ClickHouse 공통 설정 |
| deploy/common/dashboards/ | 공통 대시보드 설정 |
| deploy/common/locust-scripts/ | Locust 부하 테스트 스크립트 |
| deploy/common/signoz/ | SigNoz 공통 설정 |
| deploy/docker/clickhouse-setup/ | Docker Compose ClickHouse 기반 배포 |
| deploy/docker-swarm/clickhouse-setup/ | Docker Swarm ClickHouse 기반 배포 |
| deploy/README.md | 배포 관련 문서 |

---

## 18. Configuration 및 Template 목록

| 경로 | 설명 |
|---|---|
| conf/example.yaml | SigNoz 애플리케이션 설정 예제 |
| templates/alertmanager/ | Alertmanager 알림 템플릿 |
| templates/email/ | 이메일 알림 템플릿 |

---

## 19. Tests 구조

| 경로 | 설명 |
|---|---|
| tests/e2e/ | Playwright E2E 테스트 |
| tests/integration/ | 통합 테스트 |
| tests/fixtures/ | 테스트 Fixture 데이터 |
| tests/seeder/ | 테스트 데이터 시더 |
| tests/conftest.py | Pytest 설정 |
| tests/Dockerfile.seeder | 시더 Docker 이미지 |
| tests/pyproject.toml | Python 프로젝트 설정 |
| tests/uv.lock | Python 의존성 잠금 파일 |
| frontend/src/__tests__/ | Frontend 통합 테스트 |
| frontend/src/tests/ | Frontend 추가 테스트 |
| frontend/src/mocks-server/ | MSW (Mock Service Worker) 서버 |

---

## 20. Grammar & Parser (Backend)

| Grammar 파일 | 설명 |
|---|---|
| grammar/FilterQuery.g4 | FilterQuery ANTLR Grammar |
| grammar/HavingExpression.g4 | HavingExpression ANTLR Grammar |
| grammar/TraceOperatorGrammar.g4 | TraceOperator ANTLR Grammar |

---

## 21. Scripts 목록

| 경로 | 설명 |
|---|---|
| scripts/clickhouse/ | ClickHouse 관련 스크립트 |
| scripts/grammar/ | Grammar 관련 스크립트 |
| scripts/volume-migration/ | 볼륨 마이그레이션 스크립트 |

---

## 22. API 버전 현황

| 버전 | 주요 Endpoint | 사용처 |
|---|---|---|
| v1 | `/api/v1/rule`, `/api/v1/channels`, `/api/v1/licenses`, `/api/v1/settings`, `/api/v1/login`, `/api/v1/signup` | Legacy Alerts, Channels, Settings, Auth |
| v2 | `/api/v2/...` | 확인 필요 |
| v3 | `/api/v3/metrics`, `/api/v3/services`, `/api/v3/traces`, `/api/v3/logs` | Services, Traces, Logs, Metrics (주력) |
| v5 | `/api/v5/...` | 확인 필요 |

---

## 23. 변경 이력

| 일자 | 버전 | 변경 내용 | 작성자 |
|---|---|---|---|
| 2026-06-18 | v0.3 | Constants (38개), Utils, Parser, Periscope (16개), Reusable Components (92개), Assets, Deploy, Config/Template, Tests, Grammar, Scripts 추가 | AI Agent |
| 2026-06-18 | v0.2 | 컨테이너 106개, API 30개, Hooks 42개, EE 기능 추가 | AI Agent |
| 2026-06-18 | v0.1 | 초기 기능 인벤토리 작성 (74개 페이지 기능) | AI Agent |