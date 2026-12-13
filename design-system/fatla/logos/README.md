# تصورات لشعارات فتلة

تصورات بصرية مبنية على ألوان التطبيق في `lib/src/theme.dart`. الشعار المستخدم حاليًا في التطبيق والموقع هو صورة الإبرة والخيط الموجودة في `assets/branding/`.

| الملف | الاستخدام |
| --- | --- |
| `svg/fatla-icon-brown.svg` | تصور بديل للأيقونة (خلفية بنية) |
| `svg/fatla-icon-cream.svg` | نسخة فاتحة من الأيقونة |
| `svg/fatla-icon-monogram.svg` | مونوجرام «ف» — مناسب للأيقونات الصغيرة والـ favicon |
| `svg/fatla-wordmark.svg` | الوردمارك على خلفية فاتحة |
| `svg/fatla-wordmark-cream.svg` | الوردمارك على خلفية غامقة |
| `svg/fatla-lockup-brown.svg` | لوكاب كامل (أيقونة + وردمارك) على خلفية فاتحة |
| `svg/fatla-lockup-cream.svg` | لوكاب كامل (أيقونة + وردمارك) على خلفية غامقة |
| `svg/fatla-mark-cream.svg` | الاسم قدام والعلامة خفيفة وراه — خلفية كريمي `#FAF7F2` |
| `svg/fatla-mark-brown.svg` | الاسم قدام والعلامة خفيفة وراه — خلفية بني `#7C2D12` |

نسخ PNG جاهزة بجانب ملفات SVG، وأحجام `64` و`192` و`512` للمونوجرام والأيقونة البنية.

الألوان: `#7C2D12` بنّي، `#A16207` عسلي، `#FAF7F2` كريمي.

افتح `preview.html` في المتصفح لمعاينة الكل.

لإعادة توليد PNG من SVG:

```bash
cd design-system/fatla/logos
for f in svg/*.svg; do
  n=$(basename "$f" .svg)
  case "$n" in fatla-wordmark*) size=1920,840;; *) size=1024,1024;; esac
  google-chrome --headless=new --no-sandbox --disable-gpu --hide-scrollbars \
    --force-device-scale-factor=1 --default-background-color=00000000 \
    --window-size=$size --screenshot="$PWD/$n.png" "file://$PWD/$f"
done
```

النسختان `fatla-mark-cream` و`fatla-mark-brown` بخلفية معتمة (مش شفافة)، وتتولّدان بالأمر:

```bash
google-chrome --headless=new --no-sandbox --disable-gpu --hide-scrollbars \
  --force-device-scale-factor=1 --default-background-color=FAF7F2 \
  --window-size=1200,1150 --screenshot="$PWD/fatla-mark-cream.png" \
  "file://$PWD/svg/fatla-mark-cream.svg"

google-chrome --headless=new --no-sandbox --disable-gpu --hide-scrollbars \
  --force-device-scale-factor=1 --default-background-color=7C2D12 \
  --window-size=1200,1150 --screenshot="$PWD/fatla-mark-brown.png" \
  "file://$PWD/svg/fatla-mark-brown.svg"
```
