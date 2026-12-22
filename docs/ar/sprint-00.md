---
title: Sprint 0 — التهيئة
description: >-
  الإعداد لدورة PLC-FastTrack: انسخ المستودع، تعرّف على الأدوات الخمس التي تعمل في
  المتصفح، وخض التقييم القبلي من 20 سؤالاً لتعرف أين تركّز جهدك.
---

<div dir="rtl" lang="ar" markdown="1">

# Sprint 0 — التهيئة

> **تنبيه المسارين:** هذه الصفحة تخص مسار المراحل الست (Sprints)، وهو رفيق دراسة لكتاب Bolton ويحتاج نسخة منه وحساب GitHub لخطوات التتبّع. إن كنت تدرس **الدروس العربية التسعة المكتملة بذاتها** من [الصفحة العربية](index.md)، فلا تحتاج كتاباً ولا GitHub ولا هذه الصفحة أصلاً — ابدأ مباشرة بدرس أساسيات PLC، وعد إلى هنا فقط إن أردت المسار الموازي.

> **فصول Bolton (لمسار المراحل فقط):** المقدمة + بداية الفصل 1
> **الميزانية الزمنية:** ساعة تقريباً
> **المفهوم الأساسي:** قبل أن يبدأ العدّ — جهّز أدواتك، خض التقييم القبلي، وتعرّف على موقعك.

---

## 🎯 أهداف Sprint 0

بنهاية Sprint 0 في مسار المراحل ينبغي أن تكون قد:

1. نسخت (Fork) هذا المستودع وفتحت قضايا تتبّع المراحل الست (sprint-progress Issues) — خطوة خاصة بمسار المراحل، لا تلزم دارسي الدروس التسعة
2. عرفت موقعك تقريباً — التقييم القبلي يخبرك أين تركز
3. حصلت على نسخة من كتاب Bolton — *Programmable Logic Controllers, 5th Edition* — على مكتبك، إن كنت ستتابع مسار المراحل؛ الدروس العربية التسعة لا تحتاج الكتاب
4. (اختياري) جهّزت بيئة Python تعمل، إن أردت تشغيل دفاتر العمل أو النسخ القديمة من الأدوات التفاعلية (Streamlit/Gradio) محلياً

---

## 🛠️ الإعداد

### 1. انسخ المستودع (Fork)

اضغط **Fork** في أعلى يمين صفحة GitHub، ثم استنسخ نسختك:

```bash
git clone https://github.com/<your-username>/PLC-Course.git
cd PLC-Course
```

### 2. الأدوات التفاعلية — بلا تثبيت

كل أداة تفاعلية صفحة HTML واحدة تعمل في أي متصفح. يمكنك استعمالها مباشرة من موقع الدورة الحي (الصفحات بالإنجليزية):

- [Number Base Converter](../../interactive-tools/number-converter/index.html) — محوّل أنظمة الأعداد، Sprint 2
- [Scan Cycle Visualizer](../../interactive-tools/scan-cycle-visualizer/index.html) — مرئي دورة المسح (Scan Cycle)، Sprint 1
- [Timer / Counter Playground](../../interactive-tools/timer-counter-playground/index.html) — ساحة المؤقّتات والعدّادات، Sprint 5
- [Ladder Playground](../../interactive-tools/ladder-simulator/index.html) — ساحة تجارب Ladder، المراحل 3–6
- [Car Factory Simulator](../../interactive-tools/car-factory-simulator/index.html) — محاكي مصنع السيارات، بمستوى المشروع الختامي

وإن أردت التعديل على الأدوات أو تشغيلها دون اتصال، فكل مجلد يحتوي أيضاً النسخة الأصلية Streamlit / Gradio (`app.py`) مع ملف `requirements.txt` الخاص بها. أما دفاتر العمل في `workbooks/` فهي دفاتر Jupyter تحتاج بيئة Python.

```bash
# Optional — only if you want the Python versions locally
python3 -m venv .venv
source .venv/bin/activate          # on Windows: .venv\Scripts\activate
pip install jupyter
```

### 3. افتح قضايا تتبّع المراحل الست

استعمل قالب `🏃 Sprint Progress Tracker` — قضية واحدة لكل مرحلة. هذه لوحة متابعتك.

### 4. ثبّت Anki (اختياري لكن موصى به)

ثبّت [Anki](https://apps.ankiweb.net/) ثم استورد الحزمة الجاهزة:
[`flashcards/anki/plc-fasttrack.apkg`](../../flashcards/anki/plc-fasttrack.apkg)
— 56 بطاقة عبر المراحل الست، موسومة بحيث تتدرب على مرحلة واحدة في كل مرة عبر `tag:sprint-5`.

تفضّل Obsidian؟ افتح
[`flashcards/obsidian/all-sprints.md`](../../flashcards/obsidian/all-sprints.md)
مع إضافة Spaced Repetition بدلاً من ذلك — البطاقات نفسها بلا تحويل.

انظر [`flashcards/anki/README.md`](../../flashcards/anki/README.md) لطريقة إعادة بناء الحزمة بعد تعديل البطاقات.

---

## 📝 التقييم القبلي

خض [التقييم القبلي](sprint-00-pre-assessment.md): 20 سؤالاً في 15 دقيقة تقريباً. لا تبحث عن أي إجابة، وقيّم نفسك بصدق.

نتيجتك تخبرك أين تعمّق جهدك:

| النتيجة | معناها |
|---------|--------|
| 0–6 | ابدأ بالدروس العربية التسعة من الدرس الأول؛ وإن اخترت مسار المراحل، فـ Bolton من الصفحة الأولى بلا تخطٍّ. |
| 7–12 | تصفّح المرحلتين 1–2 سريعاً، وركّز على 3–6. |
| 13–17 | عندك الأساسيات. استعمل الدورة لتثبيت طلاقتك في IEC 61131-3 والسلامة. |
| 18–20 | غالباً تعرف أكثر مما تعلّمه هذه الدورة. جرّب المشروع الختامي أولاً، وعد لما يعترضك. |

---

## 📚 ما تقرأه هذا الأسبوع في مسار المراحل (في Bolton)

- المقدمة (الصفحات ix–xii) — خارطة الكتاب نفسه
- مقدمة الفصل 1 (الصفحات 1–6) — تمهيد للمرحلة الأولى

---

## ✅ تعريف الإنجاز (Definition of Done)

- [ ] (مسار المراحل فقط) المستودع منسوخ ومستنسخ
- [ ] (مسار المراحل فقط) كتاب Bolton — *Programmable Logic Controllers, 5th ed.* — في متناول اليد؛ دارسو الدروس التسعة لا يحتاجونه
- [ ] التقييم القبلي منجز ومقيّم
- [ ] حزمة Anki مستوردة (أو Obsidian مجهّز)
- [ ] وسيلة تتبّع التقدم مختارة — [لوحة التقدم](../progress.md) أو قضايا المراحل أو كلتاهما

---

## ➡️ التالي

إن كنت في مسار المراحل: بعد إتمام الإعداد وتقييم التقييم القبلي، تابع إلى **[Sprint 1: البنية والمداخل والمخارج (Architecture & I/O)](../../sprints/01-architecture-and-io/README.md)** — الصفحة بالإنجليزية حالياً. وإن كنت في مسار الدروس العربية، فالتالي هو [أساسيات PLC ودورة المسح](plc-basics-scan-cycle.md) ثم بقية الدروس التسعة من [الصفحة العربية](index.md).

</div>
