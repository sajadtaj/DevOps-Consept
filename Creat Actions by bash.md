  <div dir='rtl'>

  **اکشن سفارشی خودت با Bash** 

1. **Composite Action** (ساده‌ترین و پیشنهاد‌شده برای Bash)
2. **Docker Container Action** (برای پین‌کردن محیط اجرا)

پایین، هر دو را از صفر تا صد، با ورودی/خروجی، نکات امنیتی و تست توضیح می‌دهم؛ آخرش هم یک نمودار و یک Gantt کوچک می‌گذارم تا تصویر کامل شود. به مستندات رسمی هم ارجاع داده‌ام.

---

# مسیر ۱) Composite Action با Bash (پیشنهادی)

## ساختار فایل‌ها (داخل همین ریپو یا ریپوی جدا برای اکشن)

</div>

```
.github/
└─ actions/
   └─ my-bash-action/
      ├─ action.yml
      └─ entry.sh
```

### `entry.sh` — منطق اکشن

```bash
#!/usr/bin/env bash
set -euo pipefail

# ورودی‌ها از action.yml تزریق می‌شوند
NAME="${1:-world}"
FAIL_ON_TODO="${2:-false}"

echo "Hello, $NAME!"

# نمونه منطق: اگر TODO در repo بود و FAIL_ON_TODO=true، فیل کن
if [[ "${FAIL_ON_TODO}" == "true" ]]; then
  if grep -Riq "TODO" . ; then
    echo "found_todo=true" >> "$GITHUB_OUTPUT"   # خروجی برای steps بعدی
    echo "❌ TODOs found!"
    exit 1
  else
    echo "found_todo=false" >> "$GITHUB_OUTPUT"
    echo "✅ No TODOs."
  fi
else
  echo "found_todo=skipped" >> "$GITHUB_OUTPUT"
  echo "ℹ️ Skipped TODO check."
fi
```

> خروجی‌ها باید در فایل مسیر محیطی `GITHUB_OUTPUT` نوشته شوند؛ `set-output` قدیمی است. ([GitHub Docs][1], [GitHub][2], [notestoself.dev][3])

### `action.yml` — متادیتا اکشن

```yaml
name: "My Bash Action"
description: "اکشن سفارشی با Bash (چک TODO + سلام)"
author: "you"
inputs:
  name:
    description: "نامی که سلام می‌کنی"
    required: false
    default: "world"
  fail_on_todo:
    description: "اگر TODO بود، شکست بده؟"
    required: false
    default: "false"
outputs:
  found_todo:
    description: "true/false/skipped"
runs:
  using: "composite"
  steps:
    - shell: bash
      run: |
        chmod +x "$GITHUB_ACTION_PATH/entry.sh"
        "$GITHUB_ACTION_PATH/entry.sh" "${{ inputs.name }}" "${{ inputs.fail_on_todo }}"
```

> Composite Action‌ها مجموعه‌ای از stepهای `run` هستند و با `using: composite` تعریف می‌شوند. ([GitHub Docs][4])

### استفاده در یک Workflow

```yaml
# .github/workflows/ci.yml
name: CI using my-bash-action
on: [push]

jobs:
  test-action:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Run my local composite action
        id: mybash
        uses: ./.github/actions/my-bash-action
        with:
          name: "Sajad"
          fail_on_todo: "false"
      - name: Use its output
        run: echo "found_todo = ${{ steps.mybash.outputs.found_todo }}"
```

> اگر اکشن را در ریپوی جدا منتشر کنی، مصرفش به‌شکل `uses: yourname/my-bash-action@v1` خواهد بود. ورژن‌گذاری با تگ‌ها انجام می‌شود. ([GitHub Docs][5])

---

# مسیر ۲) Docker Container Action با Bash (محیط ثابت)

## ساختار

```
my-docker-action/
├─ action.yml
├─ Dockerfile
└─ entrypoint.sh
```

### `entrypoint.sh`

```bash
#!/usr/bin/env bash
set -euo pipefail
echo "Hello from Docker action, $INPUT_NAME"
echo "result=ok" >> "$GITHUB_OUTPUT"
```

> در Docker Action ورودی‌ها به‌صورت متغیر محیطی `INPUT_*` تزریق می‌شوند. ([GitHub Docs][6])

### `Dockerfile`

```dockerfile
FROM alpine:3.20
RUN apk add --no-cache bash grep
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
```

### `action.yml`

```yaml
name: "My Docker Bash Action"
description: "Hello via Dockerized Bash"
inputs:
  name:
    description: "who to greet"
    required: false
    default: "world"
outputs:
  result:
    description: "Result string"
runs:
  using: "docker"
  image: "Dockerfile"
```

### مصرف در Workflow

```yaml
jobs:
  use-docker-action:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: ./my-docker-action
        id: dock
        with:
          name: Sajad
      - run: echo "result = ${{ steps.dock.outputs.result }}"
```

> این رویکرد محیط را پایدار و قابل‌تکرار می‌کند؛ برای وابستگی‌های پیچیده عالی است. ([GitHub Docs][6])

---
  <div dir='rtl'>
## چه زمانی Composite و چه زمانی Docker؟

* **Composite (Bash)**: سریع، ساده، بدون build، به runner وابسته (ولی اغلب کافی). ([GitHub Docs][4])
* **Docker**: وقتی به محیط خاص/باینری‌های custom نیاز داری، یا می‌خواهی رفتار در همه runnerها یکسان باشد. ([GitHub Docs][6])

---

## الگوی ورودی/خروجی و عبور اطلاعات

* خروجی step/اکشن: `echo "key=value" >> "$GITHUB_OUTPUT"`
* خروجی جاب به جاب: از **job outputs** استفاده کن. ([GitHub Docs][7])

---

## نکات امنیت و پایداری

* از **`secrets.*`** برای رمزها استفاده کن؛ لاگ‌شان نکن.
* حداقل‌سازی **permissions** روی workflow.
* اکشن‌های خارجی را با **SHA pin** کن، نه فقط نسخه‌ی شناور.
* از `set -euo pipefail` در Bash برای fail-fast استفاده کن.
* از امکانات **workflow commands** (annotationها و …) برای لاگ بهتر بهره ببر. ([GitHub Docs][1])

---

# پیاده‌سازی مینیمال (آمادهٔ کپی/پیست)

### 1) اکشن سفارشی Bash (Composite)

</div>

**`entry.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail
NAME="${1:-world}"
msg="👋 Hello $NAME from my custom Bash action."
echo "$msg"
echo "message=$msg" >> "$GITHUB_OUTPUT"
```

**`action.yml`**

```yaml
name: "hello-bash"
description: "A tiny Bash-based composite action"
inputs:
  name:
    required: false
    default: "world"
outputs:
  message:
    description: "greeting"
runs:
  using: "composite"
  steps:
    - shell: bash
      run: |
        chmod +x "$GITHUB_ACTION_PATH/entry.sh"
        "$GITHUB_ACTION_PATH/entry.sh" "${{ inputs.name }}"
```

**مصرف‌کننده (Workflow)**

```yaml
name: demo
on: [push]
jobs:
  try:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: ./.github/actions/hello-bash
        id: hi
        with:
          name: Sajad
      - run: echo "Output message: ${{ steps.hi.outputs.message }}"
```

> رفرنس ساخت Composite: راهنمای رسمی. ([GitHub Docs][8])

---
  <div dir='rtl'>
  
# دیاگرام‌ها

## فلو اجرای اکشن سفارشی

```mermaid
flowchart TD
  A[push] --> B[Workflow YAML]
  B --> C[Step uses: ./.github/actions/my-bash-action]
  C --> D[Composite runner executes entry.sh]
  D --> E[echo key=val >> $GITHUB_OUTPUT]
  E --> F[Outputs available to next steps]
```

## Gantt مسیر کاری از ایده تا استفاده

```mermaid
gantt
    title ساخت اکشن سفارشی Bash
    dateFormat  YYYY-MM-DD
    section طراحی
    تعریف ورودی/خروجی      :a1, 2025-08-09, 1d
    section پیاده‌سازی
    نوشتن entry.sh         :a2, after a1, 1d
    نوشتن action.yml       :a3, after a2, 1d
    section ادغام
    تست در Workflow        :a4, after a3, 1d
    تگ‌گذاری و نسخه‌دهی    :a5, after a4, 1d
```

---

# منابع رسمی و مستندات

* **Creating a composite action** (راهنمای قدم‌به‌قدم) ([GitHub Docs][8])
* **Metadata syntax (action.yml)** (تعریف inputs/outputs/runs) ([GitHub Docs][5])
* **Workflow commands & GITHUB\_OUTPUT** (روش درست خروجی‌دادن) ([GitHub Docs][1])
* **Passing info between jobs** (خروجی جاب‌ها) ([GitHub Docs][7])
* **Creating a Docker container action** (وقتی محیط ثابت لازم است) ([GitHub Docs][6])
* **Running jobs in a container / Docker & Actions** (نکات تعامل با Docker) ([GitHub Docs][9], [Docker Documentation][10])

---

## جمع‌بندی سریع

* اگر اکشنِ Bash سبک می‌خواهی: **Composite** بساز (سریع‌ترین مسیر). ([GitHub Docs][4])
* اگر به محیط سفارشی/باینری‌های خاص نیاز داری: **Docker Action**. ([GitHub Docs][6])
* خروجی‌ها را با `GITHUB_OUTPUT` منتشر کن و با تگ نسخه بده. ([GitHub Docs][1])

اگر بگویی کدام‌یک را ترجیح می‌دهی (Composite یا Docker)، همان را به ریپوی فعلی‌ات تطبیق می‌دهم (نام ورودی‌ها، خروجی‌های دقیق، و الگوی نسخه‌دهی/tags که با semantic‑release‌ات جور شود).

[1]: https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-commands?utm_source=chatgpt.com "Workflow commands for GitHub Actions"
[2]: https://github.com/orgs/community/discussions/36677?utm_source=chatgpt.com "moving set-output to GITHUB_OUTPUT the output does not ..."
[3]: https://notestoself.dev/posts/github-action-multiline-output-bash/?utm_source=chatgpt.com "Capturing multiline output and exit status in a Github Action ..."
[4]: https://docs.github.com/actions/creating-actions/about-custom-actions?utm_source=chatgpt.com "About custom actions"
[5]: https://docs.github.com/en/actions/reference/workflows-and-actions/metadata-syntax?utm_source=chatgpt.com "Metadata syntax reference - GitHub Actions"
[6]: https://docs.github.com/actions/creating-actions/creating-a-docker-container-action?utm_source=chatgpt.com "Creating a Docker container action"
[7]: https://docs.github.com/actions/writing-workflows/choosing-what-your-workflow-does/passing-information-between-jobs?utm_source=chatgpt.com "Passing information between jobs"
[8]: https://docs.github.com/actions/tutorials/creating-a-composite-action?utm_source=chatgpt.com "Creating a composite action"
[9]: https://docs.github.com/actions/using-jobs/running-jobs-in-a-container?utm_source=chatgpt.com "Running jobs in a container"
[10]: https://docs.docker.com/guides/gha/?utm_source=chatgpt.com "GitHub Actions and Docker"
