<div dir='rtl'>

# OpenFaaS

## ۱. توضیح مقدماتی، برای فردی بی‌اطلاع (با مثال ساده)

تصور کنید می‌خواهید یک کد کوچک (مثلاً تابعی که یک تصویر را کوچک می‌کند یا یک فایل را ترجمه می‌کند) اجرا کنید بدون اینکه سرور، نصب، نگهداری یا Kubernetes یاد بگیرید. **OpenFaaS** مثل سرویس‌های AWS Lambda یا Google Cloud Functions عمل می‌کند، اما نصب‌پذیر در کشورتان یا دیتاسنتر داخل سازمان است.

مثال:

* شما تابعی می‌نویسید که عکس پروفایل کاربر را به‌اندازه ۱۰۰×۱۰۰ پیکسل برش می‌دهد.
* با OpenFaaS، آن را به شکل container-packaged اجرا می‌کنید.
* وقتی آپلود عکس می‌آید، تابع با HTTP فعال می‌شود، عکس پردازش می‌شود، جواب برمی‌گردد، و اگر تقاضا نبود، هیچ سروری مصرف نمی‌شود.

---

## ۲. دیدگاه مهندس DevOps / توسعه‌دهنده

از دید DevOps/Developer، OpenFaaS چارچوبی است **روی Kubernetes یا Docker Swarm** برای اجرای **تابع‌های سرورلس**:

* توسعه‌دهنده با `faas-cli` تابع (مثلاً Python یا Go) را تعریف می‌کند، manifest YAML می‌نویسد، تصویری می‌سازد و deploy می‌کند ([GitHub][1], [XenonStack][2]).
* DevOps با Helm یا ابزارهایی مانند **arkade** یا Operator Kubernetes آن را نصب و مدیریت می‌کند ([GitHub][3]).
* OpenFaaS components شامل gateway (API + UI)، queue worker (برای async)، Prometheus برای metrics، scaling خودکار تا صفر، و watchdog برای runtime functions هستند ([Medium][4]).

---

## ۳. چه مشکلی/چالشی رفع شده؟

* پیچیدگی استفاده مستقیم از **Kubernetes** برای microservices ساده.
* نیاز به مقیاس خودکار (auto‑scale to zero) و صرفه‌جویی منابع.
* جلوگیری از vendor lock-in در برابر خدمات ابر.
* اجرای event-driven کارها با boilerplate بسیار کمتر و با portability بالا.

---

## ۴. چگونه چالش را حل می‌کند؟

* کار با CLI و UI ساده: ساخت، تست، deploy تابع بدون boilerplate.
* packaging تابع به صورت container(image) که روی هر Kubernetes یا Swarm قابل اجراست ([openfaas.com][5], [GitHub][1], [Medium][6]).
* auto‑scale بر اساس ترافیک، حتی صفر تا کاهش هزینه.
* انتقال function به فضای دیگر (ابر دیگر یا دیتاسنتر داخلی) بدون تغییر کد.
* پشتیبانی از event-connectors (Kafka, SQS, Cron …) و مقیاس‌پذیری built-in ([openfaas.com][7]).

---

## ۵. مثال واقعی با توجه به مورد ۳ و ۴

یک شرکت مالی نیاز دارد روزانه فایل‌های large CSV ورودی را بخواند، داده‌ها را پاک‌سازی و رمزگذاری کرده و در S3 بارگذاری کند. با OpenFaaS یک تابع ETL نوشتند با `faas-cli`:

* تابع را build و deploy کردند.
* وقتی فایل آپلود شد، via event trigger فعال شد.
* تابع اجرا شد، پردازش کرد، نتیجه را ذخیره کرد.
* به‌دلیل low demand، وقتی مصرف نیست، تابع scale to zero می‌شود.
* قابل انتقال به دیتاسنتر air‑gapped با همین کد.

در عمل، what took یک هفته development با AWS Lambda، اینجا داخل چند ساعت تست تا production رفت ([openfaas.com][5], [XenonStack][2], [GitHub][3]).

---

## ۶. جدول کاربردها (use‑cases)

| دسته کاربری                   | کاربرد                                             | توضیح                              |
| ----------------------------- | -------------------------------------------------- | ---------------------------------- |
| ETL / پردازش داده‌ها          | تبدیل داده‌ها، پاک‌سازی، بارگذاری در دیتابیس یا S3 | مثلاً تبدیل CSV -> JSON -> دیتابیس |
| پردازش رسانه‌ای (Media)       | Transcoding، استخراج متن با Whisper، thumbnails    | مقالات و پادکست ↔ متن              |
| تحلیل امنیتی / فرادیتابی      | اسکن malware، fraud detection، spam filtering      | تابع تحلیل لحظه‌ای بر روی پیام‌ها  |
| اتوماسیون رویداد (Automation) | پاسخ به Kafka, SQS، cron jobs، webhooks            | اجرای اتوماتیک پس از رخداد         |
| API سبک / microservices       | انتگرال ساده، glue بین سرویس‌ها                    | پاسخ HTTP با business logic کوچک   |

این موارد عموماً توسط OpenFaaS با auto‑scale، asynchronous / queue execution و portability پیاده‌سازی می‌شوند.

---

## ۷. ابزارها و نمونه‌های مشابه / مزایا و معایب – جدول

ابزارهای مشابه: AWS Lambda / Google Cloud Functions (ابر) – Knative – Fission – Kubeless

| ابزار        | مزایا                                                                                                                                         | معایب                                                                      |
| ------------ | --------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------- |
| **OpenFaaS** | Portable (cloud & on‑premise)، کنترل کامل منابع، templates زبان متعدد، auto‑scale تا صفر، استقرار آسان روی Kubernetes/SWARM، event connectors | نیازبه مدیریت infra خودتان، کمتر از AWS Lambda محدودیت زمان و payload دارد |
| Knative      | کامل Kubernetes-native، integration با Knative Eventing                                                                                       | پیچیده‌تر نصب و پیکربندی، overhead بیشتر                                   |
| Fission      | lightweight، مناسب edge و Kubernetes                                                                                                          | پشتیبانی محدود‌تر، جامعه کمتر                                              |
| Kubeless     | native Kubernetes CRD                                                                                                                         | کمتر توسعه‌یافته، مقیاس‌پذیری کمتر نسبت به OpenFaaS                        |
| Lambda (AWS) | بدون نیاز infra، مدیریت کامل، ecosystem بزرگ                                                                                                  | lock‑in به AWS، محدودیت‌های timeout و runtime، هزینه بالا                  |

---

## ۸. جدول کاربردهای واقعی در دنیا

| سازمان نمونه                   | کاربرد واقعی                                                        | نتیجه / تاثیر                                                                                                                                                                                                                |
| ------------------------------ | ------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Deel.com                       | مهاجرت از AWS Lambda به Kubernetes + OpenFaaS برای مقیاس‌پذیری بهتر | با OpenFaaS توانستند بارکاری بالا را مدیریت کرده و به سرعت انتشار دهند ([openfaas.com][5], [XenonStack][2], [openfaas.com][7], [GitHub][1], [docs.openfaas.com][8], [arXiv][9], [Medium][6], [Cisco Blogs][10], [GitHub][3]) |
| شرکت مالی فرضی (mortgage firm) | ETL داده‌های وام و اخذ از منابع مختلف                               | ظرف ساعت‌ها توسعه و deploy → صرفه‌جویی در زمان و منابع ([openfaas.com][5])                                                                                                                                                   |
| صنایع IoT صنعتی                | deployment on-premises یا airgapped برای تابع‌های IoT               | توانستند تولید تابع را در edge دستگاه‌ها بدون تغییر کد اجرا کنند                                                                                                                                                             |

---

## ۹. منابع معتبر

تمام موارد بالا با استناد به منابع رسمی OpenFaaS و وبلاگ رسمی و مستندات آن آمده‌اند:

* GitHub رسمی و مستندات پروژه OpenFaaS ([GitHub][11])
* وبلاگ Integration / use‑cases (ژانویه ۲۰۲۵) ([openfaas.com][5])
* Cisco DevOps Series درباره نصب و استفاده ([Cisco Blogs][10])

---

## نتیجه‌گیری نهایی (خلاصه جدول)

| نکته کلیدی   | OpenFaaS                                                   |
| ------------ | ---------------------------------------------------------- |
| مناسب برای   | توسعه‌دهندگان و DevOps که سرورلس داخل Kubernetes می‌خواهند |
| مزیت اصلی    | کنترل کامل، portable، multi‑language، auto‑scale           |
| جایگزین رایج | Lambda (ابر)، Knative، Fission                             |
| محدودیت      | نیاز مدیریت خود — زیرساخت باید خودتان نگه دارید            |





# 🧭 سناریو آموزشی

> "می‌خواهیم یک تابع پایتون بسازیم که پیام‌های Kafka را بخواند، پردازش کند (مثلاً پیام را log کند یا در DB ذخیره کند)، و روی OpenFaaS اجرا شود. تابع به صورت کانتینر شخصی ساخته می‌شود."

* شما را با ساخت کانتینر تابع سرورلس آشنا می‌کند.
* اتصال OpenFaaS به Kafka را برای رویداد-محور کردن آموزش می‌دهد.
* کاملاً real-world است (مثلاً در پروژه‌هایی برای ingestion یا ETL کاربرد دارد).

---

## 🎯 اهداف این بخش:

| مرحله | مهارت مورد نیاز               | ابزار                    |
| ----- | ----------------------------- | ------------------------ |
| 1     | ساخت تابع پایتون ساده         | Python                   |
| 2     | Dockerfile سفارشی             | Docker                   |
| 3     | پیکربندی فایل `yaml`          | OpenFaaS YAML            |
| 4     | اتصال به Kafka از تابع        | Kafka Python Client      |
| 5     | اتصال تابع به Kafka connector | OpenFaaS Event Connector |

---

## 🔨 مرحله ۱: تابع Kafka Listener پایتون

ساخت پوشه تابع:

```
functions/kafka-logger/
├── handler.py
├── requirements.txt
├── Dockerfile
```

### 📄 handler.py

```python
from kafka import KafkaConsumer
import json

def handle(event, context):
    consumer = KafkaConsumer(
        'my-topic',
        bootstrap_servers='kafka:9092',
        auto_offset_reset='latest',
        group_id='openfaas-group',
        value_deserializer=lambda x: x.decode('utf-8')
    )

    for message in consumer:
        print(f"[Kafka Message] {message.value}")
        return f"Processed: {message.value}"
```

> تابع هر بار اجرا شود، یک پیام از Kafka مصرف کرده و برگرداند.

---

## 📦 مرحله ۲: Dockerfile سفارشی برای تابع

```Dockerfile
FROM python:3.10-slim

WORKDIR /function

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY handler.py .

CMD ["python", "handler.py"]
```

---

### 📄 requirements.txt

```txt
kafka-python==2.0.2
```

---

## ⚙️ مرحله ۳: فایل `kafka-logger.yml`

```yaml
version: 1.0
provider:
  name: openfaas
  gateway: http://gateway.openfaas.local

functions:
  kafka-logger:
    lang: Dockerfile
    handler: ./functions/kafka-logger
    image: yourdockerhub/kafka-logger:latest
```

ساخت و انتشار:

```bash
faas-cli build -f kafka-logger.yml
faas-cli push -f kafka-logger.yml
faas-cli deploy -f kafka-logger.yml
```

---

## 🔄 مرحله ۴: اتصال تابع به Kafka Connector

نصب Kafka Connector از OpenFaaS:

```bash
kubectl apply -f https://raw.githubusercontent.com/openfaas/kafka-connector/master/yaml/kafka-connector.yaml
```

یا در Docker Swarm:

```bash
docker service create --name kafka-connector \
  --network openfaas \
  -e gateway_url=http://gateway:8080 \
  -e topics=my-topic \
  openfaas/kafka-connector:latest
```

---

## 🪝 مرحله ۵: اتصال Kafka Connector به تابع

تابع باید annotation داشته باشد:

```yaml
    annotations:
      topic: my-topic
```

در فایل YAML اضافه کن:

```yaml
functions:
  kafka-logger:
    ...
    annotations:
      topic: my-topic
```

---

## ✅ تست نهایی

1. Kafka را بالا بیاور (با Docker Compose یا Confluent Platform).
2. تابع را Deploy کن.
3. با producer ساده Kafka پیام بفرست:

```bash
echo "Hello from Kafka!" | kafka-console-producer --topic=my-topic --bootstrap-server=localhost:9092
```

4. خروجی را در `faas-cli logs kafka-logger` ببین.

---

## 🧩 نتیجه نهایی: اکوسیستم کوچک اما قدرتمند

```mermaid
graph LR
A[Kafka Topic: my-topic] -->|Trigger| B[OpenFaaS Kafka Connector]
B --> C[kafka-logger Function]
C --> D[Docker Image + Python KafkaClient]
C --> E[Log, DB, File, API call...]
```

---

## 🔗 منابع تکمیلی

* [OpenFaaS Kafka Connector GitHub](https://github.com/openfaas/kafka-connector)
* [faas-cli docs](https://docs.openfaas.com/cli/)
* [OpenFaaS with Kafka – Blog](https://www.openfaas.com/blog/kafka-connector/)
* [Confluent Kafka Docs](https://docs.confluent.io/)

---

[1]: https://github.com/openfaas/faas?utm_source=chatgpt.com "openfaas/faas - Serverless Functions Made Simple - GitHub"
[2]: https://www.xenonstack.com/blog/serverless-open-faas-java?utm_source=chatgpt.com "Serverless Architecture with OpenFaaS and Java - XenonStack"
[3]: https://github.com/openfaas/faas-netes?utm_source=chatgpt.com "openfaas/faas-netes: Serverless Functions For Kubernetes - GitHub"
[4]: https://admantium.medium.com/openfaas-serverless-functions-deepdive-ef703e10fd5?utm_source=chatgpt.com "OpenFaaS: Serverless Functions Deepdive | by Sebastian - Medium"
[5]: https://www.openfaas.com/blog/integrate-with-openfaas/?utm_source=chatgpt.com "How to Build & Integrate with Functions using OpenFaaS"
[6]: https://medium.com/hackernoon/an-introduction-to-serverless-devops-with-openfaas-b978ab0eb2b?utm_source=chatgpt.com "An Introduction to Serverless DevOps with OpenFaaS - Medium"
[7]: https://www.openfaas.com/?utm_source=chatgpt.com "Home | OpenFaaS - Serverless Functions Made Simple"
[8]: https://docs.openfaas.com/tutorials/first-python-function/?utm_source=chatgpt.com "First Python Function - OpenFaaS"
[9]: https://arxiv.org/abs/2405.21009?utm_source=chatgpt.com "FunLess: Functions-as-a-Service for Private Edge Cloud Systems"
[10]: https://blogs.cisco.com/developer/serverless-openfaas-devops-17?utm_source=chatgpt.com "Serverless with OpenFaaS – DevOps Series, Part 17 - Cisco Blogs"
[11]: https://github.com/openfaas?utm_source=chatgpt.com "OpenFaaS - GitHub"
