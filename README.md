# 🍳 AI Chef Master - Akıllı Mutfak Yönetimi ve Kişiselleştirilmiş Beslenme Platformu

AI Chef Master; evsel gıda israfını önlemek, mutfak envanterini optimize etmek ve çok modlu yapay zeka yaklaşımlarıyla kişiye özel beslenme programları oluşturmak amacıyla geliştirilmiş mobil tabanlı bir platformdur. Kullanıcıyı günlük yemek planlama kaygısından kurtarırken, mutfaktaki malzemelerin en etkin şekilde kullanılmasını sağlar.

---

## 🛠️ Teknolojik Katmanlar ve Mimari

Proje, yazılım mühendisliği ilkeleri doğrultusunda **istemci (Client)** ve **sunucu (Backend)** olmak üzere iki ana katmana ayrılarak uçtan uca kodlanmış ve asenkron veri iletişim protokolleri üzerine inşa edilmiştir.

* **Mobil İstemci (Frontend):** Çapraz platform uyumluluğu sunan **Flutter (Dart)** yazılım geliştirme kitiyle geliştirilmiştir. Veri iletimi, arayüzde donma yaşanmaması adına HTTP katmanında asenkron ve çok parçalı (multipart request) istek mimarisiyle yapılandırılmıştır.
* **Merkez Sunucu (Backend):** Python tabanlı, yüksek performanslı ve asenkron **FastAPI** çerçevesi ile **Uvicorn** sunucusu entegre edilerek kararlı bir API altyapısı kurulmuştur.
* **Yapay Zeka Katmanı:** Görüntü ve doğal dil işleme süreçlerinin uçtan uca yönetimi amacıyla **Google Gemini 2.5 Flash-Lite** çok modlu (multimodal) API mimarisi sisteme dahil edilmiştir.
* **Veri Katmanı (Database):** Semantik çıktıların yerel cihazda kalıcı, güvenli ve bulut bağımlılığından izole depolanması amacıyla gömülü ilişkisel **SQLite** veritabanı altyapısı kurgulanmıştır.

---

## 🚀 Öne Çıkan Fonksiyonel Modüller

### 📸 1. Şeften Tarif İste Modülü
Kullanıcının kamerayla buzdolabındaki malzemelerin fotoğrafını çektiği veya elindeki malzemeleri listelediği bölümdür. 
* Gönderilen görsel ve metinsel veriler sunucu katmanında karşılanır.
* Prompt mühendisliği yaklaşımlarıyla optimize edilmiş katı sistem talimatları çerçevesinde yapay zeka modeli beslenir.
* Kullanıcının seçtiği diyet tercihlerine (Vegan, Keto, Glutensiz vb.) ve alerjen hassasiyetlerine tam uyumlu, adım adım açıklamalı özgün reçeteler üretilir.

### 📅 2. Mutfak Planlayıcı Modülü
Eldeki malzemelerin ziyan olmasını engellemek amacıyla geliştirilmiş israf karşıtı bir modüldür.
* Kullanıcı değerlendirmek istediği malzemeleri ve kaç günlük bir yemek planı istediğini sisteme girer.
* Yapay zeka algoritması eldeki envanteri günlere dengeli bir şekilde bölüştürerek, malzemelerin etkin kullanımını sağlayan çok günlük bütünsel menü matrisleri hazırlar.

### 💾 3. Yerel Güvenli Arşivleme ve Dinamik Filtreleme
* Üretime hazır bu sistemde kullanıcılar beğendikleri tarifleri özel başlıklar vererek **SQLite** veritabanına kaydedebilirler.
* Verilerin internet bağımsız (offline) olarak güvenli bir şekilde saklanması sağlanmıştır.
* SQL tabanlı dinamik arama algoritmaları sayesinde, alt küme sorgulamalarında yüksek hız elde edilerek gerçeğe yakın zamanlı filtreleme gerçeklenmiştir.

---

## ⚙️ Kurulum ve Çalıştırma

### 1. Çevre Değişkenlerinin Ayarlanması
Projenin kök dizininde bir `.env` dosyası oluşturun ve Google AI Studio'dan aldığınız Gemini API anahtarını ekleyin:
```text
GEMINI_API_KEY=your_gemini_api_key_here
