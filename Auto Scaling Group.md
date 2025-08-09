<div dir='rtl'>

## 1. **Auto Scaling Group (ASG)**

### تعریف ساده:

Auto Scaling Group یا **گروه مقیاس‌پذیری خودکار** یک قابلیت در سرویس‌های ابری (مثل AWS، Azure، GCP) است که به صورت خودکار تعداد سرورهای شما را زیاد یا کم می‌کند تا:

* وقتی کاربران زیاد شدند، سرورها اضافه شوند.
* وقتی کاربران کم شدند، سرورها حذف شوند تا هزینه کاهش یابد.

### مثال شفاف:

فرض کنید یک سایت فروش بلیط کنسرت دارید.
در روزهای عادی، **۲ سرور** کافی هستند.
اما روز فروش بلیط، کاربران ناگهان ۱۰ برابر می‌شوند!
ASG به‌صورت خودکار سرورهای جدید ایجاد می‌کند و بعد از پایان شلوغی، آن‌ها را حذف می‌کند.

---

## 2. از دید یک مهندس DevOps و Developer

### برای **DevOps**:

* مدیریت بهینه منابع
* کاهش هزینه‌های زیرساخت
* تنظیم **Scaling Policies** بر اساس معیارهایی مثل CPU، Memory، یا تعداد درخواست‌ها
* قابلیت ترکیب با **Load Balancer** برای توزیع بار

### برای **Developer**:

* برنامه بدون تغییر کد می‌تواند روی چندین سرور اجرا شود.
* نیازی نیست دغدغه ظرفیت سرور را داشته باشید.
* قابلیت High Availability و Fault Tolerance فراهم می‌شود.

---

## 3. مشکل یا چالش اصلی که باعث ایجادش شد

قبل از ASG، دو مشکل بزرگ وجود داشت:

1. **Overprovisioning**: همیشه سرور زیاد می‌خریدیم که بیشتر وقت‌ها بیکار بودند → هزینه بالا
2. **Underprovisioning**: وقتی ترافیک ناگهانی زیاد می‌شد، سیستم از کار می‌افتاد → نارضایتی کاربر

---

## 4. چگونه این چالش را حل کرده

ASG این مشکلات را با:

* **Monitoring** مداوم بار سرورها
* **Dynamic Scaling** (اضافه/حذف خودکار)
* **Integration** با Load Balancer و Health Checks

حل کرده است.

---

## 5. مثال واقعی

📌 **Netflix** از ASG استفاده می‌کند تا هنگام پخش قسمت جدید یک سریال محبوب، تعداد سرورها را افزایش دهد و پس از چند روز دوباره کاهش دهد.

---

## 6. جدول کاربردها

| کاربرد                     | توضیح                                  |
| -------------------------- | -------------------------------------- |
| مدیریت ترافیک ناگهانی      | جلوگیری از Crash سایت در رویدادهای خاص |
| کاهش هزینه‌ها              | حذف سرورهای اضافی در زمان کم‌باری      |
| Fault Tolerance            | جایگزینی خودکار سرور خراب              |
| Load Balancing Integration | توزیع بهینه بار بین سرورها             |

---

## 7. ابزارها و نمونه‌های مشابه

| ابزار                         | مزایا                           | معایب              |
| ----------------------------- | ------------------------------- | ------------------ |
| AWS Auto Scaling Group        | یکپارچه با EC2، تنظیمات پیشرفته | فقط روی AWS        |
| Azure VM Scale Set            | ادغام با Azure Monitor          | محدود به Azure     |
| Google Managed Instance Group | تنظیم ساده، Cross-Zone          | محدودیت‌های GCP    |
| Kubernetes HPA                | مقیاس‌پذیری Podها               | نیاز به Kubernetes |

📌 **نتیجه‌گیری:** اگر زیرساخت شما VM محور است → ASG. اگر کانتینر محور هستید → Kubernetes HPA.

---

## 8. جدول کاربردهای واقعی در دنیای واقعی

| صنعت       | کاربرد                             |
| ---------- | ---------------------------------- |
| E-Commerce | مقیاس‌پذیری در زمان فروش ویژه      |
| Streaming  | افزایش ظرفیت هنگام انتشار محتوا    |
| Gaming     | افزایش سرور در زمان لانچ بازی      |
| FinTech    | کنترل ترافیک در زمان بازار پرنوسان |

---

## 9. پیاده‌سازی مینیمال (AWS CLI)

```bash
# 1. ایجاد Launch Configuration
aws autoscaling create-launch-configuration \
  --launch-configuration-name my-lc \
  --image-id ami-0abcd1234efgh5678 \
  --instance-type t2.micro

# 2. ایجاد Auto Scaling Group
aws autoscaling create-auto-scaling-group \
  --auto-scaling-group-name my-asg \
  --launch-configuration-name my-lc \
  --min-size 1 \
  --max-size 3 \
  --desired-capacity 1 \
  --vpc-zone-identifier subnet-12345678

# 3. اضافه کردن Policy
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name my-asg \
  --policy-name scale-out \
  --scaling-adjustment 1 \
  --adjustment-type ChangeInCapacity
```

---

## 10. نمودار Mermaid — معماری Auto Scaling Group

```mermaid
flowchart TD
    U[Users] --> LB[Load Balancer]
    LB --> ASG[Auto Scaling Group]
    ASG --> EC2_1[EC2 Instance 1]
    ASG --> EC2_2[EC2 Instance 2]
    ASG --> EC2_N[EC2 Instance N]
    ASG -.-> CloudWatch[CloudWatch Metrics]
    CloudWatch -->|Trigger| ASG
```

---

## 11. نمودار Gantt — فرآیند Auto Scaling در یک سناریو واقعی

```mermaid
gantt
    dateFormat  YYYY-MM-DD
    title فرآیند افزایش و کاهش سرورها
    section افزایش سرور
    مانیتورینگ بار سرورها     :done,    des1, 2025-08-01, 1d
    تریگر Scaling Policy       :active,  des2, 2025-08-02, 1d
    ایجاد EC2 جدید            :         des3, 2025-08-03, 2d
    section کاهش سرور
    بررسی کاهش بار            :         des4, 2025-08-05, 1d
    حذف سرورهای اضافی         :         des5, 2025-08-06, 1d
```

---

## 12. منابع معتبر

* [AWS Auto Scaling Documentation](https://docs.aws.amazon.com/autoscaling/ec2/userguide/what-is-amazon-ec2-auto-scaling.html)
* [Azure VM Scale Sets](https://learn.microsoft.com/en-us/azure/virtual-machine-scale-sets/overview)
* [Google Managed Instance Groups](https://cloud.google.com/compute/docs/instance-groups)
* [Kubernetes HPA](https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/)

