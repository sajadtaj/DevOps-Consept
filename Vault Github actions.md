<div dir='rtl'>

# 1) HashiCorp Vault

**Vault چیست؟** گاوصندوقی برای نگهداری امنِ رمزها، توکن‌ها و کلیدهای API
**مشکل کلاسیک:** گذاشتن رمز دیتابیس یا توکن دیپلوی داخل مخزن یا Secrets گیت‌هاب به‌صورت بلندمدت، ریسک نشت و دردسر چرخش (rotation).
**راه‌حل:** در لحظهٔ اجرا، اکشن شما به Vault **احراز هویت می‌کند** و **سکرت‌های کوتاه‌عمر** یا **دینامیک** می‌گیرد. (اکشن رسمی: `hashicorp/vault-action`.) ([HashiCorp Developer][1], [GitHub][2])

### تصویر مفهومی (Sequence)

```mermaid


















sequenceDiagram
  participant Dev as Developer
  participant GH as GitHub Actions
  participant OIDC as GitHub OIDC
  participant VA as HashiCorp Vault

  Dev->>GH: push code
  GH->>OIDC: درخواست توکن OIDC (JWT)
  OIDC-->>GH: ارسال JWT کوتاه‌عمر
  GH->>VA: احراز هویت با JWT (روش OIDC/JWT)
  VA-->>GH: تحویل توکن Vault/سکرت‌های درخواستی
  GH->>GH: Build/Test/Deploy با سکرت‌ها
  GH-->>VA: (اختیاری) ابطال/انقضای خودکار
```

**دو شیوهٔ احراز هویت رایج:**

* **OIDC/JWT**: بدون سکرت ثابت؛ GitHub یک JWT کوتاه‌عمر می‌دهد و Vault آن را اعتماد می‌کند. امن‌تر و مدرن‌تر. ([GitHub Docs][3])
* **AppRole**: نقش + SecretID از پیش تنظیم شده (ثابت/مدیریت‌شده)؛ ساده‌تر ولی سکرتِ ثابت می‌خواهد. ([HashiCorp Developer][4])

---

# 2) از دید DevOps و Developer

## برای DevOps

* **Hardening**: حذف کرِدهای بلندمدت از ریپو/Secrets؛ اعتماد بر پایهٔ OIDC و Policy دقیق Vault. ([GitHub Docs][3])
* **Least‑Privilege**: تعریف Policy در Vault برای دسترسی فقط به مسیرهای لازم (KV، Database، Cloud creds). ([HashiCorp Developer][1])
* **Rotation اتوماتیک**: با Secret Engineهای دینامیک (مثل دیتابیس)، هر Job کرِد تازه می‌گیرد. ([HashiCorp | An IBM Company][5])

## برای Developer

* **DX بهتر**: ساده مثل چند خط YAML؛ سکرت‌ها به‌صورت env وارد Job. ([GitHub][6])
* **Portability**: یک Workflow برای Dev/Stage/Prod با مسیرهای Vault متفاوت.
* **Observability**: لاگ‌های واضح از اکشن رسمی و Audit Vault. ([GitHub][7])

---

# 3) این راهکار چه چالش‌هایی را حل می‌کند؟

1. **نشت سکرت‌ها و مدیریت چرخهٔ عمر** (چرخش، انقضا، Scope محدود). ([GitHub Docs][8])
2. **ناسازگاری بین محیط‌ها** (سکرت واحد در چند محیط).
3. **Compliance & Audit** (ثبت دسترسی‌ها در Vault). ([HashiCorp Developer][1])
4. **Vendor‑lock در Secrets یک پلتفرم** (خارج‌کردن سکرت‌ها از GitHub Secrets).

---

# 4) چطور چالش را حل می‌کند؟

* **اکشن رسمی HashiCorp** به‌نام `hashicorp/vault-action` برای Pull سکرت‌ها در Runtime. ([HashiCorp Developer][1], [GitHub][9])
* **OIDC Trust** بین GitHub و Vault: GitHub به Job یک JWT کوتاه‌عمر می‌دهد؛ Vault آن را تأیید می‌کند و توکن Vault/سکرت‌ها را برمی‌گرداند. ([GitHub Docs][3])
* **Policy محور**: هر ریپو/برنچ/ورک‌فلو به سکرت‌های خاص (با path و claimها) دسترسی دارد. ([GitHub Docs][10])

---

# 5) یک مثال واقعی (با اتصال به دیتابیس + دیپلوی)

**سناریو:** بیلد و دیپلوی بک‌اند (مثلاً Django)؛ در لحظه، یوزر/پسورد دیتابیس را از Vault می‌گیریم و سپس به AWS لاگین می‌کنیم—هر دو با OIDC، بدون سکرت ثابت.

* Vault: مسیر `database/creds/ci-role` برای کرِدهای دینامیک Postgres
* GitHub Actions: دریافت JWT → احراز هویت Vault → دریافت `DB_USER/DB_PASS` → دیپلوی

```mermaid
flowchart LR
  A[GitHub Job] -->|JWT| V[Vault OIDC Auth]
  V -->|DB dynamic creds| D[(Postgres)]
  A -->|env: DB_USER/DB_PASS| Build[Build & Test]
  Build --> Deploy[Deploy to AWS/ECS]
```

(تنظیم OIDC با Vault و GitHub طبق مستند رسمی.) ([GitHub Docs][3])

---

# 6) جدول کاربردها

| کاربرد                  | توضیح کوتاه                              | نکتهٔ کلیدی                                                                |
| ----------------------- | ---------------------------------------- | -------------------------------------------------------------------------- |
| کشیدن KV سکرت‌ها        | گرفتن API\_KEY، Webhook، TLS cert        | ساده‌ترین حالت؛ با policy محدود. ([HashiCorp Developer][1])                |
| کرِدهای دیتابیس دینامیک | ساخت یوزر/پسورد کوتاه‌عمر در Build       | کمینه‌سازی نشت و نیاز به rotation دستی. ([HashiCorp \| An IBM Company][5]) |
| دسترسی Cloud با OIDC    | توکن کوتاه‌عمر برای AWS/Azure/GCP        | حذف کلیدهای بلندمدت در ریپو. ([GitHub Docs][11])                           |
| امضای آرتیفکت           | استفاده از سکرت امضا فقط در زمان رهاسازی | لاگ و policy محور. ([HashiCorp Developer][1])                              |
| Multi‑repo governance   | جداسازی دسترسی‌ها بر اساس claims         | کنترل دقیق با subject/claims OIDC. ([GitHub Docs][10])                     |

---

# 7) مقایسه با ابزارهای مشابه (مزایا/معایب + جمع‌بندی)

| ابزار                              | مزایا                                     | معایب                           | جمع‌بندی                                                                                                          |
| ---------------------------------- | ----------------------------------------- | ------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| **HashiCorp Vault + vault-action** | OIDC/JWT، سکرت دینامیک، Policy قوی، Audit | نیاز به راه‌اندازی Vault        | **بهترین برای سازمان با چند پلتفرم و نیاز دینامیک.** ([HashiCorp Developer][1], [HashiCorp \| An IBM Company][5]) |
| **GitHub Secrets**                 | ساده و Built‑in                           | سکرت‌های بلندمدت، چرخش دستی     | مناسب پروژه‌های کوچک/ساده. ([GitHub Docs][8])                                                                     |
| **AWS Secrets Manager**            | یکپارچه با AWS، rotation مدیریت‌شده       | قفل در AWS، خارج از AWS سخت‌تر  | عالی اگر همه‌چیز روی AWS است. ([GitHub Docs][12])                                                                 |
| **1Password Connect/Projects**     | UX خوب، Dev‑friendly                      | کمبود سکرت‌های دینامیک مانند DB | مناسب تیم‌های کوچک با تمرکز UX.                                                                                   |
| **SOPS + KMS/GPG**                 | کنترل گیت‌محور، Audit در Git              | مدیریت کلید سخت، بدون دینامیک   | خوب برای IaC و فایل‌های YAML رمزنگاری‌شده.                                                                        |

---

# 8) نمونه‌های واقعیِ کاربرد

| صنعت/سناریو       | شرح                                                                                      |
| ----------------- | ---------------------------------------------------------------------------------------- |
| فین‌تک            | گرفتن کرِد دیتابیس/Queue کوتاه‌عمر هنگام تست‌های E2E. ([HashiCorp \| An IBM Company][5]) |
| SaaS چندمستاجره   | Policy بر اساس repo/org/branch با OIDC claims. ([GitHub Docs][10])                       |
| دیپلوی مولتی‌کلاد | دریافت کرِدهای موقت برای AWS/Azure/GCP بدون ذخیرهٔ کلید. ([GitHub Docs][11])             |
| امنیت و کامپلاینس | Audit Trail در Vault + حذف اسرار ثابت از CI. ([HashiCorp Developer][1])                  |

---

# 9) پیاده‌سازی مینیمال (End‑to‑End)

> هدف: یک Workflow که با **OIDC** به Vault لاگین می‌کند و یک سکرت KV و (اختیاری) کرِد دیتابیس دینامیک می‌گیرد.

## 9.1 پیش‌نیاز Vault (اکانت ادمین)

### A) فعال‌سازی JWT/OIDC در Vault و تعریف Role

```bash
# فعال‌سازی auth jwt
vault auth enable jwt

# کانفیگ اعتماد به صادرکننده OIDC گیت‌هاب (issuer و JWKS)
vault write auth/jwt/config \
  oidc_discovery_url="https://token.actions.githubusercontent.com" \
  bound_issuer="https://token.actions.githubusercontent.com"

# پالیسی حداقلی (kv فقط روی مسیر پروژه)
vault policy write gh-ci - <<'HCL'
path "kv/data/myapp/*" {
  capabilities = ["read"]
}
# اگر دیتابیس دینامیک می‌خواهید:
# path "database/creds/ci-role" { capabilities = ["read"] }
HCL

# نقش JWT که براساس claims گیت‌هاب محدود می‌شود
vault write auth/jwt/role/gh-role \
  role_type="jwt" \
  user_claim="sub" \
  bound_audiences="https://github.com/${owner}" \
  bound_claims='{"repository":"OWNER/REPO","ref":"refs/heads/main"}' \
  policies="gh-ci" \
  ttl="15m"
```

> الگو و فیلدها بر مبنای مستندات رسمی GitHub‑OIDC و Vault است. مقداردهی دقیق `bound_claims` و `aud` را مطابق ریپو/برنچ خود تنظیم کنید. ([GitHub Docs][3])

### B) فعال‌سازی و بارگذاری سکرت در KV

```bash
vault secrets enable -path=kv kv
vault kv put kv/myapp/api KEYSERVICE="super-secret-token"
```

*(اختیاری)* دیتابیس دینامیک (مثلاً Postgres) را با Database Secrets Engine پیکربندی کنید و رول `ci-role` بسازید. منبع: بلاگ و داک Vault Action. ([HashiCorp | An IBM Company][5])

## 9.2 Workflow گیت‌هاب با اکشن رسمی HashiCorp

`.github/workflows/ci.yml`

```yaml
name: CI with Vault OIDC
on:
  push:
    branches: [ "main" ]

permissions:
  id-token: write   # لازم برای OIDC
  contents: read

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      # احراز هویت به Vault با OIDC؛ بدون سکرت ثابت
      - name: Login to Vault via OIDC and read KV
        uses: hashicorp/vault-action@v3
        with:
          url: https://vault.example.com
          method: jwt
          role: gh-role
          exportToken: true
          secrets: |
            kv/data/myapp/api KEYSERVICE | KEYSERVICE

      - name: Show masked env
        run: |
          echo "Vault token acquired."
          echo "KEYSERVICE length: ${#KEYSERVICE}"
```

* `vault-action@v3` اکشن رسمی است (رجوع به Marketplace/ریلیز). ([GitHub][6])
* `permissions.id-token: write` برای گرفتن JWT از GitHub ضروری است. ([GitHub Docs][13])

### (جایگزین) اگر OIDC ندارید: AppRole

```yaml
- name: Login via AppRole (fallback)
  uses: hashicorp/vault-action@v3
  with:
    url: https://vault.example.com
    method: approle
    roleId: ${{ secrets.VAULT_ROLE_ID }}
    secretId: ${{ secrets.VAULT_SECRET_ID }}
    secrets: |
      kv/data/myapp/api KEYSERVICE | KEYSERVICE
```

> ساده‌تر اما نیازمند نگهداری `ROLE_ID/SECRET_ID` در GitHub Secrets است. ([GitHub][2], [HashiCorp Developer][4])

---

# 10) منابع معتبر (برای هر بخشِ کلیدی استناد دادیم)

* داک رسمی Vault + GitHub Actions و اکشن رسمی HashiCorp: نمونه، Policy و ورودی‌های اکشن. ([HashiCorp Developer][1], [GitHub][6])
* OIDC با Vault و GitHub: پیکربندی Trust و نیازمندی‌های `id-token`. ([GitHub Docs][3])
* AppRole: مفهوم و API. ([HashiCorp Developer][4])
* سکرت‌های دینامیک و رویکردهای سازمانی: بلاگ HashiCorp. ([HashiCorp | An IBM Company][5])

---

# 11) تحلیل و بهبود (کیفیت و ریسک)

* **امنیت پیش‌فرض بهتر**: OIDC به‌جای سکرت‌های ثابت، حملهٔ سرریز/نشت را سخت می‌کند. (Short‑lived JWT + Policy مبتنی بر claims). ([GitHub Docs][8])
* **قابلیت سکوئنس و معماری**: نمودار Sequence و Flow بالادستی اضافه شد تا نقش‌ها شفاف باشد.
* **Fail‑safe**: پیشنهاد کردیم AppRole فقط fallback باشد؛ برای ریپوی پابلیک/Contributor PRها، حتماً با `if:` و `conditions` محدود کنید (بر اساس claims). ([GitHub Docs][10])
* **Observability**: rely بر Audit Vault و عدم Echo سکرت‌ها—اکشن رسمی masking را رعایت می‌کند. ([GitHub][7])

---

# 12) تصاویر/نمودارهای بخش‌به‌بخش

* **Sequence** برای درک جریان OIDC (بخش 1).
* **Flowchart** برای سناریوی واقعی دیتابیس (بخش 5).
* **Gantt** برای زمان‌بندی Rollout (پایین).

```mermaid
gantt
    dateFormat  YYYY-MM-DD
    title  برنامه‌ی استقرار امن Vault + GitHub Actions
    section آماده‌سازی
    طراحی Policy و paths      :done,    p1, 2025-08-05, 2d
    راه‌اندازی OIDC در Vault  :active,  p2, 2025-08-07, 2d
    section پیاده‌سازی
    نوشتن Workflow YAML       :         p3, 2025-08-09, 1d
    تست روی Branch محافظت‌شده :         p4, 2025-08-10, 1d
    section بهبود
    فعال‌سازی DB دینامیک      :         p5, 2025-08-11, 2d
    اضافه‌کردن Policy دقیق    :         p6, 2025-08-13, 1d
```

---

# 13) سرفصل آموزشی ساختارمند (از مبتدی تا حرفه‌ای)

1. مفاهیم پایه Vault و GitHub Actions
2. تهدیدشناسی سکرت‌ها و چرا OIDC؟
3. نصب/پیکربندی Vault (KV و Database Engines)
4. احراز هویت‌ها: AppRole vs OIDC (مزایا/معایب)
5. نوشتن Policy و بایند کردن Claims (repo/branch/env)
6. Workflowهای نمونه: KV ساده، DB دینامیک، دیپلوی کلود
7. Observability و Audit، Security Hardening در CI
8. الگوهای چندمخزن/چندمحیط، Governance و rollout plan

---

## ضمیمه: یک ریپوی مینیمال (استاندارد و آماده)

**ساختار:**

```
.
├─ .github/workflows/ci.yml
└─ README.md
```

**README.md (خلاصه گام‌ها):**

* در Vault: `auth jwt` را فعال و `role gh-role` بسازید (بخش 9.1).
* `kv/myapp/api` را مقداردهی کنید.
* دامنه Vault را در Workflow قرار دهید، `permissions.id-token: write` را فراموش نکنید. ([GitHub Docs][13])

**ci.yml** را دقیقاً از بخش 9.2 بردارید. (نسخه اکشن و ورودی‌ها مطابق Marketplace/Release رسمی هستند.) ([GitHub][6])

---

اگر خواستی، مرحلهٔ بعد با توجه به پروژه‌هات:

* اضافه‌کردن **Dynamic DB creds** و تزریق به تست‌های Django/pytest. ([HashiCorp | An IBM Company][5])
* اتصال همزمان به **AWS/Azure/GCP با OIDC** بدون هیچ کلید ثابت. ([GitHub Docs][11])

هرجا نیاز داری کد/Policy را دقیقاً بر اساس ساختار ریپوی فعلی‌ات بنویسم (با مسیر فایل، بخش تغییر، توضیح اثرات جانبی)، کدت را بفرست—طبق روال همیشگی پیش می‌بریم.

[1]: https://developer.hashicorp.com/vault/docs/platform/github-actions?utm_source=chatgpt.com "GitHub actions | Vault"
[2]: https://github.com/hashicorp/vault-action?utm_source=chatgpt.com "A GitHub Action that simplifies using HashiCorp Vault™ secrets as build variables."
[3]: https://docs.github.com/actions/deployment/security-hardening-your-deployments/configuring-openid-connect-in-hashicorp-vault?utm_source=chatgpt.com "Configuring OpenID Connect in HashiCorp Vault"
[4]: https://developer.hashicorp.com/vault/docs/auth/approle?utm_source=chatgpt.com "Use AppRole authentication | Vault"
[5]: https://www.hashicorp.com/fr/blog/vault-github-action?utm_source=chatgpt.com "Automate Secret Injection into CI/CD Workflows with the GitHub Action for Vault"
[6]: https://github.com/marketplace/actions/hashicorp-vault?utm_source=chatgpt.com "Marketplace - Actions - HashiCorp Vault"
[7]: https://github.com/hashicorp/vault-action/blob/main/action.yml?utm_source=chatgpt.com "vault-action/action.yml at main · hashicorp/vault-action"
[8]: https://docs.github.com/enterprise-cloud%40latest/actions/security-for-github-actions/security-hardening-your-deployments/about-security-hardening-with-openid-connect?utm_source=chatgpt.com "OpenID Connect - GitHub Enterprise Cloud Docs"
[9]: https://github.com/hashicorp/vault-action/releases?utm_source=chatgpt.com "Releases · hashicorp/vault-action"
[10]: https://docs.github.com/en/actions/reference/openid-connect-reference?utm_source=chatgpt.com "OpenID Connect reference"
[11]: https://docs.github.com/actions/security-for-github-actions/security-hardening-your-deployments/configuring-openid-connect-in-cloud-providers?utm_source=chatgpt.com "Configuring OpenID Connect in cloud providers"
[12]: https://docs.github.com/actions/security-for-github-actions/security-hardening-your-deployments/configuring-openid-connect-in-amazon-web-services?utm_source=chatgpt.com "Configuring OpenID Connect in Amazon Web Services"
[13]: https://docs.github.com/en/actions/concepts/security/openid-connect?utm_source=chatgpt.com "OpenID Connect"
