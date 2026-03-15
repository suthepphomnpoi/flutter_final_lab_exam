# 🔍 Logical Fallacy Detector

**แอปพลิเคชันตรวจจับตรรกะวิบัติด้วย AI — พัฒนาด้วย Flutter**

> สแกนข้อความจากกล้อง/รูปภาพ หรือพิมพ์เอง → AI วิเคราะห์ตรรกะวิบัติ + อารมณ์ข้อความ → เก็บประวัติแบบ Offline-First

---

## 📌 สารบัญ

- [คุณสมบัติหลัก](#-คุณสมบัติหลัก)
- [สถาปัตยกรรม (Architecture)](#-สถาปัตยกรรม-architecture)
- [เทคโนโลยีที่ใช้ (Tech Stack)](#-เทคโนโลยีที่ใช้-tech-stack)
- [วิธีการรันโปรเจกต์](#-วิธีการรันโปรเจกต์)
- [การจัดการ API Key อย่างปลอดภัย](#-การจัดการ-api-key-อย่างปลอดภัย)
- [การทดสอบ (Testing)](#-การทดสอบ-testing)
- [ตรรกะวิบัติที่รองรับ](#-ตรรกะวิบัติที่รองรับ)

---

## ✨ คุณสมบัติหลัก

| ฟีเจอร์ | รายละเอียด |
|---------|-----------|
| 📷 สแกนข้อความจากรูปภาพ | ถ่ายรูปจากกล้อง หรือเลือกจากแกลเลอรี่ → OCR ด้วย **Google ML Kit** (On-device ML) |
| 🤖 วิเคราะห์ตรรกะวิบัติ | ส่งข้อความไปวิเคราะห์ด้วย **Gemini API** (Cloud LLM) พร้อมระบุประเภท ระดับความรุนแรง และคำอธิบาย |
| 💬 วิเคราะห์อารมณ์ข้อความ | Sentiment Analysis ด้วย Gemini API |
| 💾 Offline-First | ผลวิเคราะห์เก็บใน **Drift (SQLite)** + แคชด้วย **Hive** + ตั้งค่าด้วย **SharedPreferences** |
| 📜 ประวัติการวิเคราะห์ | ดู/ลบ ประวัติได้ + Hero Animation ข้ามหน้าจอ |
| 🌙 ธีมมืด/สว่าง | สลับ Dark/Light Mode ด้วย Material 3 |
| 🇹🇭 รองรับภาษาไทย | UI ทั้งหมดเป็นภาษาไทย + ฟอนต์ Sarabun |

---

## 🏗 สถาปัตยกรรม (Architecture)

### Clean Architecture — 3 Layer

```
┌─────────────────────────────────────────────────────────┐
│                   Presentation Layer                     │
│  BLoC (flutter_bloc)  ·  Pages  ·  Widgets  ·  Router   │
├─────────────────────────────────────────────────────────┤
│                     Domain Layer                         │
│  Entities  ·  Use Cases  ·  Repository Interfaces        │
│  Error Handling: dartz Either<Failure, Success>          │
├─────────────────────────────────────────────────────────┤
│                      Data Layer                          │
│  Repository Impl  ·  Remote Data Source (Dio/Gemini)     │
│  Local Data Source (Drift + Hive)  ·  Models (freezed)   │
└─────────────────────────────────────────────────────────┘
```

### โครงสร้างโฟลเดอร์

```
lib/
├── core/                              # Shared utilities
│   ├── constants/                     # ค่าคงที่
│   ├── errors/                        # Failure + Exception classes
│   │   ├── failures.dart              #   → ใช้กับ dartz Either
│   │   └── exceptions.dart            #   → throw ใน Data Layer
│   ├── network/                       # Dio HTTP Client
│   │   └── dio_client.dart            #   → AuthInterceptor + LoggingInterceptor
│   ├── router/                        # auto_route Navigation
│   │   ├── app_router.dart
│   │   └── app_router.gr.dart         #   → [Generated]
│   └── usecases/
│       └── usecase.dart               # Base UseCase<Type, Params>
│
├── domain/                            # Business Logic (ไม่พึ่ง framework)
│   ├── entities/
│   │   ├── fallacy_entity.dart        # FallacyEntity + Enums
│   │   └── sentiment_entity.dart      # SentimentEntity
│   ├── repositories/                  # Abstract interfaces
│   │   ├── fallacy_repository.dart
│   │   └── sentiment_repository.dart
│   └── usecases/
│       ├── analyze_fallacy_usecase.dart   # Analyze, GetHistory, Delete, ClearCache
│       └── analyze_sentiment_usecase.dart
│
├── data/                              # Data Access
│   ├── database/                      # Drift (SQLite)
│   │   ├── app_database.dart          #   → Schema Version + Migration
│   │   ├── app_database.g.dart        #   → [Generated]
│   │   └── tables/
│   │       └── fallacy_records_table.dart
│   ├── datasources/
│   │   ├── local/
│   │   │   └── fallacy_local_data_source.dart   # Drift (History) + Hive (Cache)
│   │   └── remote/
│   │       ├── fallacy_remote_data_source.dart   # Gemini API
│   │       └── sentiment_remote_data_source.dart
│   ├── models/
│   │   ├── fallacy_model.dart         # freezed + json_serializable
│   │   └── fallacy_model.g.dart       #   → [Generated]
│   └── repositories/
│       ├── fallacy_repository_impl.dart
│       └── sentiment_repository_impl.dart
│
├── presentation/                      # UI Layer
│   ├── bloc/
│   │   ├── analyzer/                  # AnalyzerBloc (วิเคราะห์ตรรกะวิบัติ)
│   │   ├── scanner/                   # ScannerBloc (สแกน ML Kit)
│   │   ├── sentiment/                 # SentimentBloc (วิเคราะห์อารมณ์)
│   │   └── theme/                     # ThemeCubit (Dark/Light Mode)
│   └── pages/
│       ├── home_page.dart             # หน้าหลัก
│       ├── scanner_page.dart          # สแกนข้อความ (กล้อง/แกลเลอรี่)
│       ├── analysis_form_page.dart    # ฟอร์มกรอกข้อความ + Validation
│       ├── result_page.dart           # ผลการวิเคราะห์ + AnimatedContainer
│       ├── history_page.dart          # ประวัติ + Hero Animation
│       ├── detail_page.dart           # รายละเอียด + Hero Animation
│       └── settings_page.dart         # ตั้งค่า (ธีม, ล้างแคช)
│
├── di/
│   └── injection.dart                 # get_it DI Container
│
└── main.dart                          # Entry Point
```

### Design Patterns ที่ใช้

| Pattern | การนำไปใช้ |
|---------|-----------|
| **Clean Architecture** | แบ่ง Domain / Data / Presentation Layer แยกอิสระ |
| **Repository Pattern** | Abstract interface ใน Domain → Implementation ใน Data |
| **BLoC Pattern** | `flutter_bloc` จัดการ State ทุกหน้า |
| **Dependency Injection** | `get_it` Service Locator — register ทุก class ใน `injection.dart` |
| **Functional Error Handling** | `dartz` Either<Failure, Success> ไม่ใช้ try/catch ใน Domain |
| **Offline-First** | เช็คแคชก่อน → ถ้าไม่มีเรียก API → บันทึกลง DB + แคช |

---

## 🛠 เทคโนโลยีที่ใช้ (Tech Stack)

### Architecture & State Management
| Package | หน้าที่ |
|---------|--------|
| `flutter_bloc` | State Management (BLoC/Cubit) |
| `get_it` | Dependency Injection |
| `dartz` | Functional Programming — `Either<Failure, Success>` |

### Routing & Navigation
| Package | หน้าที่ |
|---------|--------|
| `auto_route` | Declarative Routing + Code Generation |

### Data & Serialization
| Package | หน้าที่ |
|---------|--------|
| `freezed` | Immutable Data Classes |
| `json_serializable` | JSON ↔ Object Mapping |

### Networking
| Package | หน้าที่ |
|---------|--------|
| `dio` | HTTP Client + Interceptors (Auth, Logging) |
| `flutter_dotenv` | โหลด API Key จากไฟล์ `.env` |

### Local Storage (Offline-First)
| Package | หน้าที่ |
|---------|--------|
| `drift` (SQLite) | **ฐานข้อมูลหลัก** — เก็บประวัติการวิเคราะห์ |
| `hive` | **NoSQL Cache** — แคชผลลัพธ์ AI (หมดอายุ 7 วัน) |
| `shared_preferences` | **Key-Value** — เก็บค่าธีม Dark/Light |

### AI & Machine Learning
| Package | หน้าที่ |
|---------|--------|
| `google_mlkit_text_recognition` | **On-device ML** — OCR สแกนข้อความจากรูป |
| `image_picker` | เลือก/ถ่ายรูปจากกล้องหรือแกลเลอรี่ |
| Gemini API | **Cloud LLM** — วิเคราะห์ตรรกะวิบัติ + อารมณ์ข้อความ |

### UI
| Package | หน้าที่ |
|---------|--------|
| Material 3 | Design System (Light/Dark Theme) |
| `google_fonts` | ฟอนต์ Sarabun |

### Testing
| Package | หน้าที่ |
|---------|--------|
| `flutter_test` | Widget Testing |
| `mocktail` | Mock/Stub สำหรับ Unit Test |
| `integration_test` | End-to-End Testing |

---

## 🚀 วิธีการรันโปรเจกต์

### ข้อกำหนดเบื้องต้น

- Flutter SDK ≥ 3.10
- Dart SDK ≥ 3.10
- Android Studio หรือ VS Code
- Android Emulator หรืออุปกรณ์จริง
- Gemini API Key ([รับได้ที่ Google AI Studio](https://aistudio.google.com/))

### ขั้นตอนการติดตั้ง

```bash
# 1. Clone โปรเจกต์
git clone <repository-url>
cd logical_fallacy_detector

# 2. ติดตั้ง Dependencies
flutter pub get

# 3. สร้างไฟล์ .env (ตั้งค่า API Key)
#    สร้างไฟล์ .env ที่ root ของโปรเจกต์ แล้วใส่:
#    GEMINI_API_KEY=your_api_key_here

# 4. Generate Code (Drift, freezed, auto_route)
dart run build_runner build --delete-conflicting-outputs

# 5. รันแอปพลิเคชัน
flutter run
```

### ตรวจสอบความพร้อม

```bash
flutter doctor     # เช็ค SDK, Android toolchain, Devices
flutter devices    # ดูอุปกรณ์ที่เชื่อมต่อ
```

---

## 🔐 การจัดการ API Key อย่างปลอดภัย

> ⚠️ **ไม่มี API Key ฝังในโค้ดเด็ดขาด** — จัดการผ่านไฟล์ `.env` เท่านั้น

```bash
# ไฟล์ .env (อยู่ที่ root ของโปรเจกต์ — ไม่ push ขึ้น Git)
GEMINI_API_KEY=your_api_key_here
```

- ไฟล์ `.env` ถูกเพิ่มใน `.gitignore` แล้ว → **ไม่ถูก commit ขึ้น GitHub**
- โค้ดอ่าน API Key ผ่าน `flutter_dotenv` → `dotenv.env['GEMINI_API_KEY']`
- `AuthInterceptor` ใน `dio_client.dart` แนบ API Key ไปกับทุก HTTP request

---

## 🧪 การทดสอบ (Testing)

### รัน Test ทั้งหมด

```bash
flutter test
```

### รันแยกประเภท

```bash
# Unit Test — ทดสอบ BLoC Logic + Mocking
flutter test test/unit/

# Widget Test — ทดสอบ UI Components + Form Validation
flutter test test/widget/

# Integration Test — ทดสอบ End-to-End Flow (ต้องมี Emulator/อุปกรณ์)
flutter test integration_test/
```

### โครงสร้าง Test

```
test/
├── unit/
│   └── analyzer_bloc_test.dart      # Unit Test: AnalyzerBloc + MockUseCase
│
├── widget/
│   └── analysis_form_test.dart      # Widget Test: Form, Validation, Submit
│
integration_test/
└── app_test.dart                    # Integration Test: Navigation + E2E Flow
```

### ผลการทดสอบ

```
✅ Unit Tests     — 6/6 passed
✅ Widget Tests   — 6/6 passed
✅ Total          — 12/12 All tests passed!
```

---

## 📋 ตรรกะวิบัติที่รองรับ

| ประเภท | ชื่อไทย | ตัวอย่าง |
|--------|---------|---------|
| Ad Hominem | โจมตีบุคคล | "คุณไม่ได้เรียนสูง จะรู้อะไร" |
| Straw Man | บิดเบือนคำพูด | "เขาบอกให้ลดน้ำตาล แปลว่าเขาไม่อยากให้เรากินของอร่อยเลย" |
| False Dilemma | สร้างทางเลือกจำกัด | "ถ้าไม่เห็นด้วยกับผม ก็แปลว่าคุณเป็นศัตรู" |
| Slippery Slope | ทำนายผลเลื่อนลื่น | "ถ้าอนุญาตให้ทำ A จะนำไปสู่ B, C, D ที่แย่ลงเรื่อยๆ" |
| Circular Reasoning | ให้เหตุผลวนซ้ำ | "หนังสือเล่มนี้ดี เพราะเป็น Best Seller เพราะมันดี" |
| Hasty Generalization | สรุปเร็วเกินไป | "เจอคนกรุงเทพฯ 2 คนไม่ดี สรุปว่าคนกรุงเทพฯ ไม่ดีทุกคน" |
| Red Herring | เบี่ยงเบนประเด็น | "ถามเรื่องงบประมาณ แต่ตอบเรื่องความรักชาติ" |
| Appeal to Authority | อ้างผู้มีอำนาจ | "ดาราคนนี้ใช้ ก็ต้องดี" |
| Appeal to Emotion | อุทธรณ์ต่ออารมณ์ | "ถ้าไม่ซื้อให้ลูก ลูกจะเสียใจมาก" |
| Post Hoc | สาเหตุผิดๆ | "ฝนตกหลังแมวร้อง ดังนั้นแมวร้องทำให้ฝนตก" |
| Bandwagon | กระแสนิยม | "ทุกคนทำกัน เพราะฉะนั้นมันต้องถูก" |

---

## 🎨 Animation ที่ใช้

| ประเภท | ที่ใช้ | Widget |
|--------|------|--------|
| **Implicit Animation** | หน้าผลวิเคราะห์ | `AnimatedContainer` เปลี่ยนสีตามความรุนแรง |
| **Hero Animation** (Explicit) | ประวัติ → รายละเอียด | `Hero` tag ไอคอนข้ามหน้าจอ |

---

## 👨‍💻 ผู้พัฒนา

Logical Fallacy Detector Team

---

*พัฒนาด้วย Flutter + Gemini AI + Google ML Kit*