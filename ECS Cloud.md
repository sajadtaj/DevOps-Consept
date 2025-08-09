<div dir='rtl'>

# 📘 آموزش جامع ECS Cloud (AWS Elastic Container Service)

---

## 1️⃣ مقدمه برای افراد بدون پیش‌زمینه

**ECS Cloud** یا **Amazon Elastic Container Service** یک سرویس مدیریت کانتینر در بستر ابری آمازون (AWS) است که به شما اجازه می‌دهد **اپلیکیشن‌های کانتینری‌شده (Docker)** را **بدون نیاز به مدیریت مستقیم سرور** اجرا و مقیاس‌دهی کنید.

### 🔹 مثال ساده:

فرض کن شما یک رستوران دارید:

* غذاها = اپلیکیشن شما
* ظرف‌ها = کانتینر
* آشپزخانه = سرور

به جای اینکه خودت آشپزخانه رو بسازی، برق بکشی، گاز بذاری، … **ECS** آشپزخانه رو برات آماده می‌کنه، فقط ظرف‌ها (کانتینرها) رو می‌آری و شروع به سرویس‌دهی می‌کنی.

---

## 2️⃣ دید یک مهندس DevOps / Developer

از نظر فنی:

* **ECS** = سیستم ارکستریشن کانتینر AWS (مشابه Kubernetes ولی tightly integrated با AWS).
* دو حالت اجرا:

  1. **EC2 Launch Type** → کانتینرها روی EC2ها (VM) اجرا می‌شوند.
  2. **Fargate Launch Type** → کانتینرها بدون نیاز به مدیریت ماشین‌ها اجرا می‌شوند (serverless containers).
* استفاده از **Task Definition** برای تعریف کانتینرها (image، memory، CPU، env vars، ports).
* استفاده از **Service** برای مدیریت طول عمر کانتینرها و مقیاس‌دهی.

---

## 3️⃣ مشکل یا چالش اولیه

قبل از ECS، برای اجرای چندین کانتینر:

* باید سرورها رو خودت مدیریت می‌کردی (Scaling، Networking، Load Balancing).
* هماهنگی کانتینرها سخت بود (deployment، logging، update).
* به ابزارهایی مثل Kubernetes نیاز داشتی که راه‌اندازی‌شون پیچیده بود.

---

## 4️⃣ چگونه ECS این مشکل را حل کرد

| مشکل قبل از ECS       | راه‌حل ECS                      |
| --------------------- | ------------------------------- |
| نیاز به مدیریت سرورها | Fargate: بدون سرور (serverless) |
| پیچیدگی در مقیاس‌دهی  | Auto Scaling داخلی              |
| هماهنگی و deployment  | Task Definition + Service       |
| امنیت و شبکه          | AWS IAM + VPC Integration       |
| مانیتورینگ            | CloudWatch Integration          |

---

## 5️⃣ مثال واقعی

**سناریو:** یک استارتاپ فروش آنلاین، وب‌سایت و API خود را با Docker ساخته است و می‌خواهد بدون تیم زیرساخت بزرگ، آن را در AWS اجرا کند.

* اپلیکیشن را dockerize می‌کند.
* در **ECS Fargate** تعریف می‌کند.
* از **Application Load Balancer (ALB)** برای توزیع ترافیک استفاده می‌کند.
* Auto Scaling را فعال می‌کند تا در Black Friday مقیاس بالا برود و بعد کم شود.

---

## 6️⃣ جدول کاربردهای ECS

| کاربرد                     | توضیح                          |
| -------------------------- | ------------------------------ |
| اجرای سرویس‌های میکروسرویس | هر سرویس در یک کانتینر مجزا    |
| API Backend                | مدیریت مقیاس‌دهی APIهای پرمصرف |
| پردازش Batch               | اجرای کانتینر برای پردازش داده |
| CI/CD Pipeline             | اجرای تست و Build در کانتینر   |
| Event-driven processing    | با SQS یا Kafka                |

---

## 7️⃣ ابزارها و نمونه‌های مشابه

| ابزار            | مزایا                      | معایب                     | مقایسه با ECS                    |
| ---------------- | -------------------------- | ------------------------- | -------------------------------- |
| Kubernetes (EKS) | انعطاف بالا، اکوسیستم بزرگ | پیچیدگی زیاد              | ECS ساده‌تر و tightly integrated |
| Docker Swarm     | نصب سریع                   | امکانات کمتر              | ECS یکپارچگی بهتر با AWS         |
| Nomad            | سبک، cross-platform        | کوچک‌تر بودن جامعه کاربری | ECS پشتیبانی رسمی AWS            |

---

## 8️⃣ کاربردهای واقعی در دنیا

| شرکت / پروژه | استفاده                       |
| ------------ | ----------------------------- |
| Netflix      | پردازش ویدئو در میکروسرویس‌ها |
| Airbnb       | سرویس‌های داخلی رزرو          |
| Samsung      | IoT device management         |
| Coinbase     | پردازش تراکنش‌های کریپتو      |

---

## 9️⃣ پیاده‌سازی مینیمال (Fargate)

### 1. ساخت Dockerfile:

```dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY app.py .
RUN pip install flask
CMD ["python", "app.py"]
```

### 2. app.py:

```python
from flask import Flask
app = Flask(__name__)

@app.route("/")
def home():
    return "Hello ECS!"

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
```

### 3. مراحل در AWS ECS:

1. `docker build -t hello-ecs .`
2. Push به **ECR**:

```bash
aws ecr create-repository --repository-name hello-ecs
docker tag hello-ecs:latest <AWS_ACCOUNT_ID>.dkr.ecr.<REGION>.amazonaws.com/hello-ecs:latest
docker push <AWS_ACCOUNT_ID>.dkr.ecr.<REGION>.amazonaws.com/hello-ecs:latest
```

3. ساخت **Task Definition** در ECS.
4. ساخت Service → انتخاب **Fargate** → اتصال به ALB.
5. باز کردن URL و دیدن خروجی.

---

## 10️⃣ نمودار Mermaid – معماری ECS

```mermaid
flowchart TD
    A[User Request] --> B[Application Load Balancer]
    B --> C[ECS Service]
    C --> D[Task Definition]
    D --> E[Docker Container]
    E --> F[App Code]
```

---

## 11️⃣ نمودار Gantt – فرآیند Deployment

```mermaid
gantt
    dateFormat  YYYY-MM-DD
    title  ECS Deployment Pipeline
    section Build & Push
    Build Docker Image       :done,    a1, 2025-08-09, 1d
    Push to ECR               :done,    a2, after a1, 1d
    section ECS Config
    Create Task Definition    :active,  a3, after a2, 1d
    Create Service            :         a4, after a3, 1d
    section Test & Deploy
    Test Service              :         a5, after a4, 1d
    Scale & Monitor           :         a6, after a5, 2d
```

---

## 12️⃣ منابع رسمی و معتبر

* [AWS ECS Documentation](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/what-is-ecs.html)
* [AWS Fargate Docs](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/AWS_Fargate.html)
* [AWS CLI ECS Commands](https://docs.aws.amazon.com/cli/latest/reference/ecs/)
