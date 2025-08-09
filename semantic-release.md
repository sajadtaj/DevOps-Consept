<div dir='rtl'>

# semantic-release

## ۱. توضیح مقدماتی برای افراد ناآشنا + مثال

**semantic-release** یک ابزار خودکارسازی برای انتشار نسخه‌های نرم‌افزار است.

📌 **تعریف ساده**:
وقتی برنامه‌ای می‌نویسی و می‌خواهی نسخه جدیدی منتشر کنی (مثلاً v1.2.0)، باید تصمیم بگیری که آیا این نسخه یک تغییر بزرگ است یا جزئی؟ آیا باعث شکستن کدهای قدیمی می‌شود؟ semantic-release به‌صورت **خودکار** این تصمیمات را بر اساس **پیام‌های commit** تو می‌گیرد.

📌 **مثال شفاف**:

فرض کنیم توسعه‌دهنده‌ای ۳ تغییر روی پروژه اعمال کرده:

| commit message                            | توضیح                                                                           |
| ----------------------------------------- | ------------------------------------------------------------------------------- |
| `fix: اصلاح باگ در لاگین`                 | یعنی یک باگ را رفع کرده – semantic-release این را یک **patch** می‌داند (v1.0.1) |
| `feat: افزودن امکان جستجوی پیشرفته`       | یعنی یک ویژگی جدید اضافه کرده – این یک **minor** است (v1.1.0)                   |
| `feat!: حذف فیلد password از فرم ثبت‌نام` | علامت `!` یعنی تغییر ناسازگار (breaking change) – این یک **major** است (v2.0.0) |

🔄 در پایان، semantic-release نسخه مناسب را **خودکار** تولید می‌کند، تگ Git می‌سازد، در NPM یا PyPI یا DockerHub منتشر می‌کند و changelog هم می‌نویسد.

---

## ۲. دیدگاه DevOps و Developer

| نقش                 | توضیح کاربردی semantic-release                                                                   |
| ------------------- | ------------------------------------------------------------------------------------------------ |
| **DevOps Engineer** | مدیریت انتشار خودکار، حذف خطای انسانی در ورژن‌دهی، تسهیل CI/CD                                   |
| **Developer**       | فقط کافی‌ست پیام commit را به‌درستی بنویسد، انتشار و ساخت changelog دیگر نیازی به دخالت او ندارد |

**مزیت DevOps**: انتشار بدون دخالت دستی
**مزیت Developer**: تمرکز روی کدنویسی به‌جای مراحل انتشار

---

## ۳. حل چه مشکلی؟

**چالش‌های رایج قبل از semantic-release:**

| مشکل                              | توضیح                                             |
| --------------------------------- | ------------------------------------------------- |
| نسخه‌دهی نامنظم                   | هرکس دستی نسخه می‌داد، استانداردی نبود            |
| تغییرات بدون سند                  | هیچ changelog مشخصی نبود                          |
| خطاهای انسانی                     | نسخه اشتباه یا دوبار منتشر شدن                    |
| CI/CD پیچیده و پر از اسکریپت دستی | اسکریپت‌های bash طولانی برای تگ‌گذاری، آپلود، ... |

---

## ۴. چگونه این چالش‌ها را حل می‌کند؟

semantic-release با رویکرد زیر مشکلات بالا را حل می‌کند:

| راهکار                | توضیح                                                                        |
| --------------------- | ---------------------------------------------------------------------------- |
| **تحلیل commit‌ها**   | با استفاده از پیام‌های commit استاندارد (conventional commits)               |
| **محاسبه نسخه جدید**  | با بررسی نوع تغییر (fix, feat, breaking)                                     |
| **ساخت changelog**    | به‌صورت خودکار با ابزارهایی مثل conventional-changelog                       |
| **تگ‌گذاری و انتشار** | ایجاد تگ در Git، انتشار در رجیستری‌ها (npm, GitHub Releases, DockerHub, ...) |
| **یکپارچه در CI/CD**  | به راحتی در GitHub Actions، GitLab CI، Jenkins و غیره قابل استفاده است       |

---

## ۵. مثال واقعی از کاربرد برای چالش بالا

📍 **پروژه‌ی React.js (فیسبوک)** از semantic-release برای انتشار نسخه‌های رسمی استفاده می‌کند.

* کدهای اصلی در GitHub هستند.
* هر commit با فرمت `feat:`، `fix:`، `perf!:` نوشته می‌شود.
* فرآیند انتشار توسط GitHub Actions انجام می‌شود.
* نسخه جدید به NPM، GitHub Release و changelog منتقل می‌شود.

🔗 نمونه واقعی changelog:
[https://github.com/reactjs/react-transition-group/releases](https://github.com/reactjs/react-transition-group/releases)

---

## ۶. جدول کاربردهای semantic-release

| کاربرد                           | توضیح                                          |
| -------------------------------- | ---------------------------------------------- |
| انتشار خودکار NPM Package        | مناسب برای پروژه‌های Node.js                   |
| انتشار نسخه Docker Image         | در ترکیب با GitHub Actions و DockerHub         |
| تگ‌گذاری خودکار Git              | با توجه به تغییرات واقعی                       |
| تولید changelog                  | مستندات تغییرات هر نسخه                        |
| یکپارچه‌سازی با GitHub/GitLab CI | اجرای کل فرآیند انتشار بعد از merge            |
| حفظ سازگاری بین تیم‌ها           | همه commit می‌نویسند، ابزار خودش تصمیم می‌گیرد |

---

## ۷. مقایسه با ابزارهای مشابه

| ابزار                | مزایا                                              | معایب                                | تفاوت با semantic-release                       |
| -------------------- | -------------------------------------------------- | ------------------------------------ | ----------------------------------------------- |
| **Standard Version** | ساده‌تر، مخصوص Node.js                             | نیاز به اجرای دستی `npm run release` | نیمه‌خودکار، فقط برای NPM مناسب است             |
| **Release-it**       | پیکربندی انعطاف‌پذیر                               | نیاز به اسکریپت جداگانه              | منتشر می‌کند اما نسخه‌دهی را از commit نمی‌گیرد |
| **Changesets**       | مخصوص پروژه‌های monorepo                           | پیچیده‌تر                            | به monorepoها بهتر پاسخ می‌دهد                  |
| **semantic-release** | کاملاً خودکار، استاندارد بالا، پشتیبانی چندپلتفرمی | نیازمند رعایت دقیق commit convention | جامع‌ترین راهکار برای انتشار خودکار             |

✅ **نتیجه‌گیری**: اگر دنبال انتشار کاملاً خودکار، امن و استاندارد هستید → `semantic-release` بهترین انتخاب است.

---

## ۸. جدول کاربردهای واقعی در دنیای واقعی

| پروژه/شرکت | کاربرد                     | آدرس                                                                                                   |
| ---------- | -------------------------- | ------------------------------------------------------------------------------------------------------ |
| React.js   | انتشار رسمی نسخه‌ها        | [https://github.com/reactjs/react-transition-group](https://github.com/reactjs/react-transition-group) |
| Vue CLI    | نسخه‌دهی ابزارهای CLI      | [https://github.com/vuejs/vue-cli](https://github.com/vuejs/vue-cli)                                   |
| Babel      | انتشار ماژول‌ها در npm     | [https://github.com/babel/babel](https://github.com/babel/babel)                                       |
| Prisma ORM | انتشار سریع و پیوسته       | [https://github.com/prisma/prisma](https://github.com/prisma/prisma)                                   |
| TypeORM    | مدیریت changelog و release | [https://github.com/typeorm/typeorm](https://github.com/typeorm/typeorm)                               |

---

## ۹. منابع معتبر

* 🔗 Semantic-release GitHub: [https://github.com/semantic-release/semantic-release](https://github.com/semantic-release/semantic-release)
* 📘 مستند رسمی: [https://semantic-release.gitbook.io](https://semantic-release.gitbook.io)
* 📦 NPM Package: [https://www.npmjs.com/package/semantic-release](https://www.npmjs.com/package/semantic-release)
* 🧠 Conventional Commits: [https://www.conventionalcommits.org](https://www.conventionalcommits.org)
* 🛠 Release-it: [https://github.com/release-it/release-it](https://github.com/release-it/release-it)
* 📄 Changesets: [https://github.com/changesets/changesets](https://github.com/changesets/changesets)

---

## ۱۰. نتیجه نهایی (تحلیل چندلایه)

| لایه                 | تحلیل                                                                                 |
| -------------------- | ------------------------------------------------------------------------------------- |
| **مفهومی**           | semantic-release استانداردسازی انتشار و ورژن‌دهی خودکار را فراهم می‌کند               |
| **فنی**              | با تحلیل پیام‌های commit، تعیین نوع نسخه و ساخت مستندات، فرآیند انتشار را کامل می‌کند |
| **عملیاتی (DevOps)** | جایگزین اسکریپت‌های پیچیده CI/CD و کاهش ریسک خطاهای انسانی                            |
| **سازمانی**          | انسجام تیمی، قابلیت اطمینان بیشتر، مستندسازی بهتر                                     |
| **تحلیلی**           | ابزار مناسب DevOps مدرن در پروژه‌های کوچک تا سازمانی                                  |

--
# سناریو واقعی

## 🎯 سناریو پروژه: انتشار خودکار پکیج Django

### مشخصات پروژه:

| ویژگی        | مقدار                                             |
| ------------ | ------------------------------------------------- |
| زبان         | Python 3.11+                                      |
| فریمورک      | Django 5.x                                        |
| نوع پروژه    | پکیج Django قابل نصب (مثلاً یک اپ احراز هویت OTP) |
| محل انتشار   | PyPI و GitHub Releases                            |
| کنترل نسخه   | GitHub                                            |
| CI/CD        | GitHub Actions                                    |
| ابزار انتشار | `semantic-release` با نسخه مخصوص پایتون           |

---

## ⚙️ ساختار پروژه Django قابل نصب

```
django-otp-auth/
├── otp_auth/                # اپلیکیشن Django شما
│   ├── __init__.py
│   ├── models.py
│   └── views.py
├── tests/
│   └── test_views.py
├── setup.py
├── pyproject.toml
├── .releaserc
├── .github/
│   └── workflows/
│       └── release.yml
├── README.md
└── CHANGELOG.md            # تولید خودکار
```

---

## ۱. پیام‌های استاندارد commit (Conventional Commits)

```bash
git commit -m "feat: اضافه‌کردن view برای ارسال کد OTP"
git commit -m "fix: اصلاح validation کد OTP"
git commit -m "feat!: حذف پشتیبانی از SMS و فقط ایمیل"
```

---

## ۲. نصب ابزارها

```bash
pip install python-semantic-release
```

یا در `pyproject.toml`:

```toml
[tool.semantic_release]
version_source = "tag"
upload_to_pypi = true
upload_to_release = true
build_command = "python -m build"
```

و تنظیم GitHub Token در CI.

---

## ۳. پیکربندی `.releaserc` یا `pyproject.toml`

### گزینه ۱: `.releaserc`

```json
{
  "branch": "main",
  "plugins": [
    "@semantic-release/commit-analyzer",
    "@semantic-release/release-notes-generator",
    "@semantic-release/changelog",
    "@semantic-release/git",
    "@semantic-release/github",
    [
      "@semantic-release/exec",
      {
        "publishCmd": "python -m build && twine upload dist/*"
      }
    ]
  ]
}
```

### گزینه ۲: با `pyproject.toml` (پیشنهادی)

```toml
[tool.semantic_release]
version_source = "tag"
upload_to_pypi = true
build_command = "python -m build"
commit_parser = "semantic_release.history.angular_parser"
version_variable = [
  "otp_auth/__init__.py:__version__"
]
```

در `otp_auth/__init__.py` مقدار نسخه را اضافه کن:

```python
__version__ = "0.0.0"
```

---

## ۴. فایل GitHub Actions (`release.yml`)

```yaml
name: Release

on:
  push:
    branches:
      - main

jobs:
  release:
    name: Semantic Release
    runs-on: ubuntu-latest

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.11'

      - name: Install dependencies
        run: |
          pip install -U pip setuptools wheel
          pip install build twine
          pip install python-semantic-release

      - name: Run semantic-release
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
          PYPI_TOKEN: ${{ secrets.PYPI_TOKEN }}
        run: semantic-release publish
```

> `GH_TOKEN` و `PYPI_TOKEN` باید در GitHub Secrets تعریف شوند.

---

## ۵. روند انتشار بعد از merge

| commit                         | نتیجه semantic-release   |
| ------------------------------ | ------------------------ |
| `fix: اصلاح تایمر OTP`         | نسخه patch (مثلاً 1.0.1) |
| `feat: افزودن پنل مدیریت کدها` | نسخه minor (مثلاً 1.1.0) |
| `feat!: حذف view قدیمی OTP`    | نسخه major (مثلاً 2.0.0) |

در پایان:

* نسخه در PyPI منتشر می‌شود.
* changelog در `CHANGELOG.md` تولید می‌شود.
* GitHub Release ساخته می‌شود.

---

## ✅ مزایای این معماری در پروژه Django

| جنبه          | مزیت                                          |
| ------------- | --------------------------------------------- |
| DevOps        | انتشار PyPI و GitHub به‌صورت یکپارچه و خودکار |
| Documentation | تولید changelog بدون زحمت                     |
| Code Hygiene  | commit‌های تمیز و قابل‌تحلیل                  |
| Collaboration | کاهش وابستگی به مهندس انتشار یا DevOps        |
| امنیت         | بدون دخالت دستی، با CI امن GitHub Secrets     |

---

## 🔗 نمونه‌های واقعی مشابه در PyPI

| پروژه                                                      | توضیح                                               |
| ---------------------------------------------------------- | --------------------------------------------------- |
| [django-environ](https://github.com/joke2k/django-environ) | استفاده از GitHub Actions و changelog نیمه‌اتوماتیک |
| [httpx](https://github.com/encode/httpx)                   | با changelog ساختاریافته و فرمت commit              |
| [poetry](https://github.com/python-poetry/poetry)          | استفاده از conventional commits و انتشار خودکار     |
| [Typer](https://github.com/tiangolo/typer)                 | پروژه با commit‌های استاندارد و changelog ماشینی    |

---

## نتیجه نهایی

| معیار                      | توضیح                                          |
| -------------------------- | ---------------------------------------------- |
| میزان اتوماسیون            | 100٪ بدون دخالت دست                            |
| سازگاری با Django و Python | کاملاً قابل اجرا و پایدار                      |
| مناسب تیم‌های کوچک تا بزرگ | بله، چون تمرکز تیم از DevOps برداشته می‌شود    |
| ابزار جایگزین              | GitHub Release + changelog manually (غیرمطلوب) |
| مقیاس‌پذیری                | بالا (در پروژه‌های بزرگ و ماژولار)             |


# ✅ گام‌های تغییر حالت پیش‌فرض commitها

### 🔧 1. تعریف قوانین commit سفارشی

در فایل `.releaserc.json` یا `release.config.js` (یا `pyproject.toml` در پایتون)، باید بخش `commit-analyzer` را به شکل زیر پیکربندی کنی:

### مثال برای `.releaserc.json`:

```json
{
  "branches": ["main"],
  "plugins": [
    [
      "@semantic-release/commit-analyzer",
      {
        "preset": "conventionalcommits",
        "releaseRules": [
          { "type": "docs", "release": "patch" },
          { "type": "refactor", "release": "minor" },
          { "type": "perf", "release": "patch" },
          { "type": "breaking", "release": "major" },
          { "type": "chore", "release": false }  // نادیده‌گرفتن chore
        ],
        "parserOpts": {
          "noteKeywords": ["BREAKING CHANGE", "BREAKING"]
        }
      }
    ],
    "@semantic-release/release-notes-generator",
    "@semantic-release/changelog",
    "@semantic-release/github",
    "@semantic-release/git"
  ]
}
```

---

### 🔎 توضیح گزینه‌ها:

| گزینه            | معنی                                                             |
| ---------------- | ---------------------------------------------------------------- |
| `"preset"`       | نوع commit message – معمولاً `conventionalcommits`               |
| `"releaseRules"` | قواعد سفارشی برای تصمیم‌گیری روی نوع نسخه                        |
| `"type"`         | نوع commit (همان چیزی که قبل از `:` می‌آید مثل `refactor:`)      |
| `"release"`      | چه نسخه‌ای باید اعمال شود: `major`, `minor`, `patch`, یا `false` |
| `"noteKeywords"` | کلیدواژه‌هایی که به عنوان breaking change شناخته شوند            |

---

## 📌 مثال کاربردی:

| commit message                   | تصمیم نسخه‌دهی                    |
| -------------------------------- | --------------------------------- |
| `refactor: بازنویسی مدل‌های OTP` | `minor` (با تنظیم بالا)           |
| `docs: اضافه کردن راهنمای نصب`   | `patch`                           |
| `chore: آپدیت dependency`        | نادیده گرفته می‌شود               |
| `breaking: حذف API قبلی OTP`     | `major` (به‌واسطه نوع `breaking`) |

---

## 🔄 اگر از Python استفاده می‌کنی (`pyproject.toml`)

در این صورت باید از گزینه‌های معادل در `[tool.semantic_release]` استفاده کنی:

```toml
[tool.semantic_release]
version_source = "tag"
commit_parser = "semantic_release.history.angular_parser"  # پیش‌فرض
changelog_sections = [
  { section = "Features", types = ["feat", "refactor"] },
  { section = "Bug Fixes", types = ["fix"] },
  { section = "Docs", types = ["docs"] }
]
```

> اگر بخواهی نسخه‌دهی بر اساس `refactor` یا `perf` هم انجام شود، باید آن را در سورس کد `semantic_release/history/angular_parser.py` توسعه دهی یا با custom parser کار کنی (پیشرفته‌تر است).

---

## 💡 نکته امنیتی و عملیاتی

* بهتر است commit convention تیم خودت را به صورت یک داکیومنت رسمی در پروژه بنویسی.
* از ابزارهایی مثل [`commitlint`](https://github.com/conventional-changelog/commitlint) در کنار semantic-release استفاده کن تا commitهای اشتباه reject شوند.
* در CI/CD حتماً قبل از اجرای semantic-release بررسی کن که آیا آخرین commit واجد شرایط release هست یا نه.

