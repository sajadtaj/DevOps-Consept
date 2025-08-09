<div dir='rtl'>

# **«destroy در چرخه CI/CD»** 

---

## 🔍 ۱. توضیح مقدماتی برای فرد بدون دانش فنی (با مثال ساده)

فرض کنید شما یک منزل مجازی (سرور، دیتابیس،…) در ابر ایجاد می‌کنید تا نرم‌افزار خود را تست کنید. وقتی دیگر نیاز ندارید، می‌خواهید آن را کاملاً حذف کنید تا هزینه‌اش متوقف شود.

مفهوم **destroy** در CI/CD دقیقاً همین است: مرحله‌ای در pipeline که  **محیط موقتی یا تستی ایجاد شده را پاک می‌کند** . مثلاً:

* ایجاد محیط تست
* اجرا و تست اپلیکیشن
* سپس اجرای **destroy** که همه آن منابع را حذف می‌کند

  این‌طوری، هزینه‌ها کنترل می‌شود و محیط‌های ناپاک ایجاد نمی‌شوند.

---

## 👩‍💻 ۲. از دیدگاه مهندس DevOps / توسعه‌دهنده

برای یک مهندس DevOps یا توسعه‌دهنده:

* در CI/CD pipeline، معمولاً چند مرحله گذاشته می‌شود: `plan` → `apply` → (بعد از تست) → **`destroy`**
* مرحله **destroy** با اجرای دستورات مثل `terraform destroy` می‌تواند منابع ایجادشده را به‌صورت خودکار یا دستی حذف کند ([purestorage.com](https://www.purestorage.com/knowledge/terraform-destroy.html?utm_source=chatgpt.com "What Is Terraform Destroy? - Pure Storage"), [Medium](https://medium.com/%40jayshwor.khadka/setting-up-a-terraform-ci-cd-pipeline-in-gitlab-a-step-by-step-guide-for-gitlab-backed-terraform-575e83755f1e?utm_source=chatgpt.com "Terraform CI/CD Pipeline in GitLab: A Step-by-Step Guide ... - Medium"), [Medium](https://muditmathur121.medium.com/gitlab-ci-cd-for-terraform-plan-apply-destroy-managing-infrastructure-e253f3340916?utm_source=chatgpt.com "GitLab CI/CD for Terraform | Plan, Apply, Destroy - Mudit Mathur"))
* غالباً این مرحله در Branch اصلی یا محیط تست اجرا می‌شود، گاهی با `-auto-approve` اجرا تا بدون تأیید دستی پیش برود ([Medium](https://muditmathur121.medium.com/gitlab-ci-cd-for-terraform-plan-apply-destroy-managing-infrastructure-e253f3340916?utm_source=chatgpt.com "GitLab CI/CD for Terraform | Plan, Apply, Destroy - Mudit Mathur"))

---

## ⚠️ ۳. مشکل / چالش که برای آن راه‌حل ارائه می‌دهد

چالش رایج:

* وقتی CI/CD منابع موقت (مثلاً environment های branch-specific یا sandbox) ایجاد می‌کند، بعد از اتمام کار، باید این منابع حذف شوند تا هزینه و پیچیدگی ذخیره‌سازی کاهش یابد.
* اگر این منابع به‌صورت دستی پاک نشوند، محیط‌های بلا استفاده در cloud انباشته می‌شوند و هزینه‌بر و خطرناک می‌شوند.

---

## ✅ ۴. چگونه چالش را حل یا تسهیل کرده است؟

* **خودکارسازی پاک‌سازی محیط** : در انتهای pipeline مرحله destroy اجرا می‌شود که منابع را به‌صورت اتوماتیک حذف می‌کند ([env0.com](https://www.env0.com/blog/terraform-destroy-command-a-guide-to-controlled-infrastructure-removal?utm_source=chatgpt.com "Terraform Destroy Command: A Guide to Controlled Infrastructure ..."))
* **کنترل دستی یا خودکار اجرا** : معمولاً به‌صورت manual trigger است (برای جلوگیری از حذف ناخواسته)، یا با `-auto-approve` اجرا می‌شود در محیط‌های ephemeral ([Medium](https://muditmathur121.medium.com/gitlab-ci-cd-for-terraform-plan-apply-destroy-managing-infrastructure-e253f3340916?utm_source=chatgpt.com "GitLab CI/CD for Terraform | Plan, Apply, Destroy - Mudit Mathur"))
* **مدیریت درست state** : Terraform وابسته به فایل state است؛ برای prevent_destroy یا target destruction و حذف کنترل‌شده از گزینه‌های lifecycle استفاده می‌شود (مثل `prevent_destroy`) ([scalr.com](https://scalr.com/blog/lifecycle-meta-argument?utm_source=chatgpt.com "The Three Stages of Terraform's Lifecycle Meta Argument - Scalr"))

---

## 🏭 ۵. مثال واقعی مرتبط با موارد ۳ و ۴

فرض کنید شرکت شما برای هر درخواست merge یک محیط تست موقت روی AWS با Terraform ایجاد می‌کند:

**Flow واقعی:**

1. Pipeline `plan` و `apply` اجرا می‌شود → محیط تست ساخته می‌شود
2. تست‌ها انجام می‌شوند (integration)
3. در پایان یک مرحله **destroy** با دستور `terraform destroy -auto-approve` اجرا می‌شود تا محیط تست حذف شود
4. دیتابیس، سرورها و منابع مرتبط پاک شده تا هزینه متوقف شود و محیط تمیز بماند

این مثال شبیه آنچه در GitLab یا AWS CodePipeline مرسوم است ([AWS Documentation](https://docs.aws.amazon.com/prescriptive-guidance/latest/patterns/create-a-ci-cd-pipeline-to-validate-terraform-configurations-by-using-aws-codepipeline.html?utm_source=chatgpt.com "Create a CI/CD pipeline to validate Terraform configurations by ..."), [Medium](https://muditmathur121.medium.com/gitlab-ci-cd-for-terraform-plan-apply-destroy-managing-infrastructure-e253f3340916?utm_source=chatgpt.com "GitLab CI/CD for Terraform | Plan, Apply, Destroy - Mudit Mathur"), [Medium](https://medium.com/%40jayshwor.khadka/setting-up-a-terraform-ci-cd-pipeline-in-gitlab-a-step-by-step-guide-for-gitlab-backed-terraform-575e83755f1e?utm_source=chatgpt.com "Terraform CI/CD Pipeline in GitLab: A Step-by-Step Guide ... - Medium"))

---

## 📊 ۶. کاربردها (جدول)

| کاربرد                                    | توضیح                                                              |
| ----------------------------------------------- | ----------------------------------------------------------------------- |
| پاک‌سازی محیط‌های تست        | حذف خودکار منابع پس از تست CI                      |
| مدیریت sandboxها                        | محیط‌های branch-specific که بعد از merge حذف شوند |
| مدیریت فضای ابری و هزینه    | جلوگیری از مصرف غیرضروری منابع                |
| قابل استفاده در IaC با Terraform | هماهنگ با state و چرخه Terraform                           |
| پشتیبانی از هدفمند (target)     | حذف تنها منابع خاص با `-target`                      |

---

## 🛠️ ۷. ابزارها و نمونه‌های مشابه + مقایسه

| ابزار                            | نحوه کاربرد destroy                                                                                                                                                                                                                                                                                                                                                                                                                         | مزایا                                                                                                                                                                                                                                                                                    | معایب                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             |
| ------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Terraform CLI (`terraform destroy`) | دستور خطی یا در CI pipeline                                                                                                                                                                                                                                                                                                                                                                                                               | دقیق، وابسته به state، قابل target سازی                                                                                                                                                                                                                                 | اگر state خراب شود حذف ناقص می‌ماند ([Spacelift](https://spacelift.io/blog/how-to-destroy-terraform-resources?utm_source=chatgpt.com "How to Destroy Resources from Terraform - Destroy Command ..."),[purestorage.com](https://www.purestorage.com/knowledge/terraform-destroy.html?utm_source=chatgpt.com "What Is Terraform Destroy? - Pure Storage"),[Stack Overflow](https://stackoverflow.com/questions/72251502/how-can-i-destroy-my-infra-when-pipeline-fails-on-build-stage?utm_source=chatgpt.com "How can I destroy my infra when pipeline fails on 'build' stage?")) |
| GitLab CI/CD                          | تعریف job مرحله destroy در `.gitlab-ci.yml`، معمولاً manual trigger ([Medium](https://muditmathur121.medium.com/gitlab-ci-cd-for-terraform-plan-apply-destroy-managing-infrastructure-e253f3340916?utm_source=chatgpt.com "GitLab CI/CD for Terraform                                                                                                                                                                           | Plan, Apply, Destroy - Mudit Mathur"),[Medium](https://medium.com/%40jayshwor.khadka/setting-up-a-terraform-ci-cd-pipeline-in-gitlab-a-step-by-step-guide-for-gitlab-backed-terraform-575e83755f1e?utm_source=chatgpt.com "Terraform CI/CD Pipeline in GitLab: A Step-by-Step Guide ... - Medium")) | ادغام مستقیم با GitLab، قابل کنترل دستی                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| AWS CodePipeline + CodeBuild          | مرحله destroy بعد از apply در pipeline ([AWS Documentation](https://docs.aws.amazon.com/prescriptive-guidance/latest/patterns/create-a-ci-cd-pipeline-to-validate-terraform-configurations-by-using-aws-codepipeline.html?utm_source=chatgpt.com "Create a CI/CD pipeline to validate Terraform configurations by ..."))                                                                                                                        | مناسب در AWS، کاملاً خودکار                                                                                                                                                                                                                                               | محدود به AWS، نیاز IAM دقیق                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| Spacelift / env0                      | قابلیت زمان‌بندی حذف خودکار یا TTL برای محیط‌ها ([Spacelift](https://spacelift.io/blog/how-to-destroy-terraform-resources?utm_source=chatgpt.com "How to Destroy Resources from Terraform - Destroy Command ..."),[env0.com](https://www.env0.com/blog/terraform-destroy-command-a-guide-to-controlled-infrastructure-removal?utm_source=chatgpt.com "Terraform Destroy Command: A Guide to Controlled Infrastructure ...")) | مدیریت پیشرفته IaC، TTL، سیاست‌ها                                                                                                                                                                                                                                      | ابزار تجاری، هزینه بیشتر                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |

**نتیجه‌گیری:** Terraform و CI/CDهای استاندارد از جمله GitLab بهترین ترکیب رایگان و دقیق هستند، ولی اگر نیاز به مدیریت پیشرفته‌ای مثل زمان‌بندی، TTL یا policy لازم است ابزارهایی مثل Spacelift یا env0 مناسب‌ترند.

---

## 📋 ۸. جدول کاربردهای واقعی

| سناریو                            | شرح                                                                               |
| --------------------------------------- | ------------------------------------------------------------------------------------ |
| محیط feature branch                 | هر branch ایجاد محیط موقت و پس از merge destroyed می‌شود   |
| تست‌های integration خودکار | پس از تست کامل، محیط و منابع پاک می‌شوند             |
| sandbox برای مشتریان دمو  | محیط دمو پس از اتمام جلسه پاک شود                          |
| cleanup دوره‌ای                  | با زمان‌بندی cron، منابع تست قدیمی حذف شوند          |
| محیط staging                        | قبل از deploy production، محیط staging ساخته و بعد destroy شود |

---

## 🧠 ۹. منابع معتبر و واقعی

* توضیح stages و destroy در GitLab CI/CD و Terraform ([Medium](https://medium.com/%40jayshwor.khadka/setting-up-a-terraform-ci-cd-pipeline-in-gitlab-a-step-by-step-guide-for-gitlab-backed-terraform-575e83755f1e?utm_source=chatgpt.com "Terraform CI/CD Pipeline in GitLab: A Step-by-Step Guide ... - Medium"), [HashiCorp Developer](https://developer.hashicorp.com/terraform/cli/commands/plan?utm_source=chatgpt.com "terraform plan command reference - HashiCorp Developer"), [Medium](https://muditmathur121.medium.com/gitlab-ci-cd-for-terraform-plan-apply-destroy-managing-infrastructure-e253f3340916?utm_source=chatgpt.com "GitLab CI/CD for Terraform | Plan, Apply, Destroy - Mudit Mathur"))
* نحوه حذف منابع در AWS CodePipeline به‌بعد از apply ([AWS Documentation](https://docs.aws.amazon.com/prescriptive-guidance/latest/patterns/create-a-ci-cd-pipeline-to-validate-terraform-configurations-by-using-aws-codepipeline.html?utm_source=chatgpt.com "Create a CI/CD pipeline to validate Terraform configurations by ..."))
* بنیان دستور `terraform destroy` و options مثل `-auto-approve`, `-target`, با best practices ([Spacelift](https://spacelift.io/blog/how-to-destroy-terraform-resources?utm_source=chatgpt.com "How to Destroy Resources from Terraform - Destroy Command ..."))
* Lifecycle meta مثل `prevent_destroy` و `create_before_destroy` ([scalr.com](https://scalr.com/blog/lifecycle-meta-argument?utm_source=chatgpt.com "The Three Stages of Terraform's Lifecycle Meta Argument - Scalr"))

---

## 📈 نمودار Mermaid و Gantt

**Mermaid: نمایش خطی مراحل CI/CD با destroy**

```mermaid
graph LR
  A[write terraform code] --> B(init/validate)
  B --> C(plan)
  C --> D(apply)
  D --> E[test/integration]
  E --> F(destroy)
```

**Gantt: زمان‌بندی اجرای CI/CD**

```mermaid
gantt
  title CI/CD Pipeline Example
  dateFormat  YYYY-MM-DD
  section Pipeline
  Plan      :plan, 2025-07-01, 1d
  Apply     :apply, after plan, 1d
  Test      :test, after apply, 1d
  Destroy   :destroy, after test, 1d
```

---

## ✅ جمع‌بندی نهایی

* **Destroy** در CI/CD مرحله‌ای حیاتی برای پاک‌سازی منابع ایجادشده توسط Terraform یا IaC است.
* این مرحله چالش **هزینه و انباشتگی منابع تست** را حل می‌کند.
* ابزارهای معمول مانند GitLab CI/CD، AWS CodePipeline و Terraform CLI این قابلیت را فراهم می‌کنند.
* برای مدیریت پیشرفته‌تر ابزارهای چون env0 و Spacelift با گزینه‌هایی مانند TTL و scheduling نیز در دسترس هستند.
* نمودارها، جداول و توضیحات چندلایه در بالا به شما کمک می‌کنند تا مفهوم را هم ساده‌تر و هم فنی‌تر درک کنید.

اگر نیاز به گسترش بیشتر (مثلاً کد YAML واقعی، مثال‌های عملی ابزار) دارید، خوشحال می‌شوم تکمیل کنم 😊
