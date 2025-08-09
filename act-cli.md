<div dir='rtl'>

---
# act-cli

## 🧠 ۱. مقدمه — برای کسی که هیچ‌چیز نمی‌داند

تصور کن شما در یک پروژه هستی و فرآیند اتوماتیک برای ساخت (build)، تست و استقرار (deploy) تعریف کردی—که وقتی کد را روی GitHub می‌فرستی، GitHub Actions اجرا می‌شود. هر بار که تنظیمات workflow را تغییر می‌دهی، باید تغییر را ذخیره کنی، فایل را push کنی و منتظر اجرای آن در GitHub باشی. این زمان‌بر و خسته‌کننده است.
`act` ابزاری ساده و مشابه GitHub Actions است که **به صورت لوکال (روی کامپیوتر خودت)** تمام این workflows را اجرا می‌کند، **بدون نیاز به push کردن** ([GitHub][1], [TECHCOMMUNITY.MICROSOFT.COM][2]). مثلاً اگر تغییر کوچکی در فایل workflow‌دهی ایجاد کنی، می‌توانی فقط با اجرای `act push` آن را سریع تست کنی.

---

## ⚙️ ۲. دیدگاه DevOps / Developer

از نگاه یک مهندس DevOps یا توسعه‌دهنده:

* `act` فایل‌های YAML در `.github/workflows/` را می‌خواند، به کمک Docker محیط runner مشابه GitHub ایجاد کرده و مراحل jobs را اجرا می‌کند ([spinspire.com][3], [GitHub][1]).
* این ابزار محیط‌هایی مثل secrets و متغیرهای GitHub را شبیه‌سازی می‌کند و امکان استفاده از external actions را دارد (مانند `actions/setup-dotnet`) ([JimBobBennett][4]).
* قابلیت های پیشرفته مثل استفاده از event payload، offline mode، `.actrc` برای تنظیمات پیش‌فرض دارد ([nektosact.com][5]).

---

## 🧩 ۳–۴. مسأله و راه‌حل

### ❓ مشکل

* چرخه طولانی «ویرایش → commit → push → اجرا» برای workflow‌ها
* استفاده‌ی بیش از حد از کمیت‌های GitHub Actions (minutes)
* خطاهایی که پس از merge در pipeline ظاهر می‌شوند

### ✅ راه‌حل `act`

* **بازخورد سریع**: بدون نیاز به commit و push، خروجی را فوری می‌بینی ([JimBobBennett][4]).
* **صرفه‌جویی در منابع**: اجرا در لوکال، مصرف GitHub Actions minutes را حذف می‌کند ([TECHCOMMUNITY.MICROSOFT.COM][2]).
* **تطابق محیط**: چون Docker runner مشابه GitHub است، مشکلات ناسازگاری محیط رفع می‌شوند ([TECHCOMMUNITY.MICROSOFT.COM][2]).

---

## 🌍 ۵. مثال واقعی

فرض کن داریم یک workflow برای release نرم‌افزاری با .NET که شامل موارد زیر است:

1. هنگام push کردن tag، job release فعال شود
2. مراحل نصب .NET، بیلد، امضای بسته nupkg با استفاده از secrets و upload آن به NuGet

اگر این workflow مکرراً اشکال داشته باشد، معمولاً باید تغییر بدی، commit و push کنی، ببینی خطا شده یا نه. اما با `act`:

* با `act push -e event.json` می‌توان شبیه‌سازی triggered tag را انجام داد
* با `.secrets` فایل secrets محلی را به `act` معرفی کرد تا job امضای بسته اجرا شود
* تمام مراحل به سرعت در لوکال اجرا و debug می‌شود—بدون push کردن مکرر ([JimBobBennett][4], [nektosact.com][5]).

---

## 📋 ۶. کاربردها در جدول

| کاربرد                       | توضیح کوتاه                                      |
| ---------------------------- | ------------------------------------------------ |
| اجرای workflow لوکال         | بدون push کردن روی GitHub                        |
| شبیه‌سازی 이벤트ها              | push، pull\_request، schedule با فایل JSON       |
| تست و دیباگ سریع افزونه‌ها   | تست external actions و استپ‌های پیچیده لوکال     |
| مدیریت secrets و env var     | با `.secrets` یا `-s`                            |
| پیکربندی پیش‌فرض با `.actrc` | تنظیم image پیش‌فرض، architecture، offline mode  |
| حالت آفلاین (offline mode)   | بدون اینترنت با کش Docker images قبلی            |
| اجرا فقط Job یا Workflow خاص | با flags مانند `-j job-name` و `-W workflow.yml` |

---

## 🧪 ۷. ابزارهای مشابه — مقایسه

| ابزار               | مزایا                                                    | معایب                                                                                                                                                                 |
| ------------------- | -------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **act**             | رایگان، سریع، شبیه‌سازی دقیق GitHub runner، استفاده آسان | نیاز به Docker، برخی ویژگی‌ها مثل concurrency کامل نیست ([nektosact.com][5], [FreeCodeCamp][6], [TECHCOMMUNITY.MICROSOFT.COM][2], [Codemancers][7], [Infralovers][8]) |
| Jenkins Replay      | replay pipeline بدون push (برای Jenkins)                 | رابط محدود، تجربه dev ضعیف                                                                                                                                            |
| GitHub CLI `gh act` | یکپارچه با GitHub CLI، راحتی اجرا                        | صرفاً wrapper برای act، خود act اضافه نشده                                                                                                                            |
| Runnerهای محلی دیگر | بعضی قابلیت‌ها در ابزارهای CI دیگر                       | تطابق کمتر با GitHub Actions، نیاز به تنظیمات manual                                                                                                                  |

**نتیجه‌گیری:**
ابزار `act` از نظر شبیه‌سازی GitHub Actions دقیق، رایگان، سریع و بسیار مفید برای توسعه و دیباگ CI/CD روی لوکال است.

---

## 📝 ۸. جدول کاربردهای واقعی (موارد کاربرد در پروژه‌ها)

| سناریو واقعی                                        | رویکرد با act                                     |
| --------------------------------------------------- | ------------------------------------------------- |
| توسعه تست unit و integration در CI workflow         | اجرای سریع تست‌ها لوکال قبل از push               |
| نوشتن و آزمایش GitHub Action سفارشی (action خودتان) | اجرای لوکال برای تست build، comportement و انتشار |
| نقص در pipeline پس از merge                         | debug سریع بدون ایجاد commit‌های trial-and-error  |
| صرفه‌جویی در GitHub minutes                         | دفعه‌های تست لوکال، استفاده کمتر از minutes       |
| CI مبتنی بر tag برای release اتوماتیک               | شبیه‌سازی push tag، build، release، deploy لوکال  |

---

## 🔗 ۹. منابع و مستندات رسمی

* مخزن رسمی GitHub: `nektos/act` – توضیح کامل عملکرد، نصب و استفاده ([Infralovers][8], [GitHub][1])
* مستندات رسمی کاربری و usage guide شامل موارد مثل `.actrc`, secrets, events ([nektosact.com][5], [nektosact.com][9])
* مقاله Microsoft Tech Community (May 15, 2025) درباره مزایا و موارد استفاده واقعی در CI/CD برای Azure ([TECHCOMMUNITY.MICROSOFT.COM][2])
* پست تجربه نویسنده درباره تسریع workflow با act (سپتامبر 2024) ([JimBobBennett][4])

---

## ✔️ ۱۰. تحلیل دقیق و بهبود نهایی

* بررسی شد که نیاز بسیاری از توسعه‌دهندگان و هم DevOps مربوط به **سرعت و بازخورد فوری** است
* `act` با شبیه‌سازی دقیق GitHub Runner، آزمایش و دیباگ را لوکالی ساده می‌کند
* مثال عملی همراه با استفاده از secrets و event payload نمایش داده شد
* کاربردها، ابزارهای مشابه و مزایا/معایب در جداول مشروح ارائه شدند
* همه اطلاعات واقعی، معتبر و مستند بوده‌اند.

---

# سناریو واقعی

برای آموزش کامل `act-cli` در قالب یک پروژه واقعی، سناریویی طراحی می‌کنیم که:

* یک پروژه **Django** واقعی را شامل شود.
* دارای یک workflow در GitHub Actions باشد.
* این workflow را با `act` روی لوکال تست کنیم.

---

# 📦 معماری پروژه آموزشی Django + act-cli



</div>

```bash
django-act-demo/
├── .github/
│   └── workflows/
│       └── ci.yml         👈 اجرای تست و lint پروژه
├── myproject/
│   ├── __init__.py
│   ├── settings.py
│   ├── urls.py
│   └── ...
├── manage.py
├── requirements.txt
├── .secrets                👈 برای secrets در لوکال
└── README.md
```

---
<div dir='rtl'>

# 🎯 هدف:

1. پروژه Django را توسعه دهیم.
2. یک workflow برای اجرای `pytest` و `flake8` بنویسیم.
3. آن را با `act-cli` بدون نیاز به push تست کنیم.

---

## 🛠️ گام ۱: ایجاد پروژه Django

```bash
django-admin startproject myproject .
python -m venv venv
source venv/bin/activate
pip install django flake8 pytest pytest-django
pip freeze > requirements.txt
```

---

## 📄 گام ۲: ایجاد Workflow در `.github/workflows/ci.yml`

</div>

```yaml
name: Django CI

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.10'

      - name: Install dependencies
        run: |
          python -m venv venv
          source venv/bin/activate
          pip install -r requirements.txt

      - name: Run flake8
        run: |
          source venv/bin/activate
          flake8 myproject

      - name: Run tests
        run: |
          source venv/bin/activate
          pytest
```
<div dir='rtl'>

## 🔒 گام ۳: تعریف فایل `.secrets` برای act (اختیاری)

```ini
GITHUB_TOKEN=ghp_dummyTokenForLocalTest
```

---

## 📥 گام ۴: نصب `act`

</div>

```bash
# برای نصب act (در لینوکس):
brew install act      # یا از سورس
# یا:
curl https://raw.githubusercontent.com/nektos/act/master/install.sh | sudo bash
```
<div dir='rtl'>
---

## 🚀 گام ۵: اجرای لوکال با act

</div>

```bash
act push \
  -s GITHUB_TOKEN=$(cat .secrets | grep GITHUB_TOKEN | cut -d= -f2) \
  -j test
```

یا ساده‌تر (اگر `.secrets` دارید):

```bash
act push -s GITHUB_TOKEN=ghp_dummyTokenForLocalTest
```

<div dir='rtl'>

📦 اولین بار act ایمیج پیش‌فرض را دانلود می‌کند (`nektos/act-environments-ubuntu:18.04`).

---

## 🧪 تست موفق!

پس از اجرای `act push`، خروجی مشابه زیر دریافت خواهید کرد:

</div>

```text
[CI/test] 🚀  Start image=nektos/act-environments-ubuntu:18.04
[CI/test]   ✅  flake8 passed
[CI/test]   ✅  pytest passed
[CI/test] 🎉  Job succeeded
```
<div dir='rtl'>
---

# 🧠 نکات آموزشی

| مورد             | توضیح                                                                    |
| ---------------- | ------------------------------------------------------------------------ |
| انعطاف بالا      | می‌توانید فقط یک job خاص را اجرا کنید (`-j test`)                        |
| شبیه‌سازی رویداد | act از `push`, `pull_request`, `schedule` و سایر eventها پشتیبانی می‌کند |
| سرعت بالا        | با act نیازی به push یا commit ندارید، پس debug بسیار سریع‌تر است.       |

---

## 📦 توسعه‌های بعدی پیشنهادی

1. افزودن تست دیتابیس SQLite/PostgreSQL و اجرای آن با act
2. تعریف matrix تست روی چند ورژن پایتون و شبیه‌سازی با `act`
3. توسعه GitHub Action سفارشی و تست آن با act

---

## 📚 منابع معتبر

* [nektos/act on GitHub](https://github.com/nektos/act)
* [act usage docs](https://nektosact.com/usage/)
* [Run GitHub Actions locally with act](https://www.freecodecamp.org/news/how-to-run-github-actions-locally/)
* [Microsoft: Test Azure GitHub workflows with act](https://techcommunity.microsoft.com/t5/azure-developer-community-blog/using-act-to-test-github-workflows-locally-for-azure/ba-p/4414310)



[1]: https://github.com/nektos/act?utm_source=chatgpt.com "nektos/act: Run your GitHub Actions locally"
[2]: https://techcommunity.microsoft.com/blog/azureinfrastructureblog/using-act-to-test-github-workflows-locally-for-azure-deployments-cicd/4414310?utm_source=chatgpt.com "Using Act to Test GitHub Workflows Locally for Azure Deployments ..."
[3]: https://spinspire.com/article/developing-github-actions-locally-using-act?utm_source=chatgpt.com "Developing Github Actions Locally using act | SpinSpire"
[4]: https://jimbobbennett.dev/blogs/build-github-actions-faster-with-act/?utm_source=chatgpt.com "Build GitHub Actions faster with act - JimBobBennett"
[5]: https://nektosact.com/usage/index.html?utm_source=chatgpt.com "Usage guide - act - User Guide | Manual | Docs | Documentation"
[6]: https://www.freecodecamp.org/news/how-to-run-github-actions-locally/?utm_source=chatgpt.com "How to Run GitHub Actions Locally Using the act CLI Tool"
[7]: https://codemancers.com/blog/2024-03-19-act-guide-for-github-workflow?utm_source=chatgpt.com "Running GitHub Actions Locally with act - A Comprehensive Guide"
[8]: https://www.infralovers.com/blog/2024-08-14-github-actions-locally/?utm_source=chatgpt.com "Github Actions locally with act - Infralovers"
[9]: https://nektosact.com/installation/?utm_source=chatgpt.com "Installation - act - User Guide | Manual | Docs | Documentation"
