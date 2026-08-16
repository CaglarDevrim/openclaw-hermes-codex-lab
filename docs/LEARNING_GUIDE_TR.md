# Öğrenme Rehberi

Bu laboratuvarda amacımız sadece komutları ezberlemek değil. Her adımda sistemin hangi parçasının hangi sorumluluğu taşıdığını gözlemleyeceğiz.

## 1. OpenClaw: giriş ve çıkış kapısı

OpenClaw bir LLM değildir. Telegram mesajını alır, doğru oturuma taşır, kimlik ve kanal kurallarını uygular, sonucu kullanıcıya geri gönderir. Bu projede plan yapmayacak ve uzun süreli iş hafızasının sahibi olmayacak.

Öğrenme kanıtı: Telegram'dan gönderilen mesajın OpenClaw oturumunda göründüğünü ve yanıtın aynı kullanıcıya döndüğünü gösterebilmek.

## 2. Hermes: orkestratör

Hermes görevin ne olduğunu anlar, adımlara böler ve hangi aracı kullanacağına karar verir. "Orkestratör" burada işi kendi başına yapan değil, doğru işi doğru uzmana yönlendiren bileşen demektir.

Öğrenme kanıtı: Aynı istekte sınıflandırma aracını ne zaman kullandığını, Codex'i neden çağırmadığını veya neden çağırdığını açıklayabilmek.

## 3. Codex: kod uzmanı

Codex yalnızca depo analizi, kod değişikliği, test, hata ayıklama ve diff hazırlama gibi yazılım görevleri alır. Telegram bağlantısını veya genel konuşma hafızasını yönetmez.

Öğrenme kanıtı: Salt okunur analiz ile `workspace-write` değişikliği arasındaki yetki farkını gösterebilmek.

## 4. İlk çalışan senaryo

1. Telegram'dan örnek bir destek talebi gönderilir.
2. OpenClaw mesajı yerel Hermes API'sine aktarır.
3. Hermes talebi önem ve kategori açısından değerlendirir.
4. Yerel araç yapılandırılmış bir sonuç üretir.
5. Hermes sonucu anlaşılır bir yanıta dönüştürür.
6. OpenClaw yanıtı Telegram'a iletir.

## 5. İkinci çalışan senaryo

1. Telegram'dan örnek depoda küçük bir kod görevi istenir.
2. Hermes bunun bir yazılım görevi olduğuna karar verir.
3. Codex önce salt okunur analiz yapar.
4. Değişiklik için insan onayı alınır.
5. Codex yalnızca izin verilen örnek depoda değişiklik yapar ve testleri çalıştırır.
6. Hermes sonucu ve diff özetini Telegram'a yollar.

Yerel prova tamamlandı: Hermes Codex becerisini seçti, Codex'e yalnız iki örnek dosyada değişiklik yapma yetkisi verdi, değişiklik kapsamını kontrol etti ve 12 testin tamamını yeniden çalıştırdı. Telegram adımı kanal bağlantısından sonra aynı akışın giriş ve çıkış yüzeyi olacak.

## Bugünkü temel ders

Çok ajanlı sistem, aynı modele farklı isimler vermek değildir. Buradaki iş bölümü gözlemlenebilir:

- OpenClaw mesajı taşır ve kanal kurallarını uygular.
- Hermes görevin türünü belirler, aracı seçer ve sonucu denetler.
- MCP aracı kanıta dayalı, yapılandırılmış sınıflandırma üretir.
- Codex yalnız kod görevini depo ve yetki sınırları içinde gerçekleştirir.

## Tamamlanan Telegram doğrulaması

Telegram üzerinden gönderilen kritik giriş kesintisi talebi şu zinciri başarıyla çalıştırdı:

`Telegram -> OpenClaw -> Hermes -> MCP aracı -> Hermes -> Telegram`

Yanıtta kategori, önem seviyesi, kanıtlar, yönlendirme, güven skoru ve insan onayı alanları görüldü. Ardından ilk eşleştirme politikası yalnız onaylanan sayısal Telegram kullanıcı kimliğine izin veren kalıcı listeye çevrildi; grup erişimi kapalı bırakıldı.

Bir sonraki öğrenme adımı, Telegram'dan güvenli bir örnek kod görevi gönderip Hermes'in Codex'i yalnız izin verilen depo ve dosya kapsamıyla çağırdığını tekrar gözlemlemektir.

## Başarı ölçütü

Sistem bir kez yanıt verdiğinde tamamlanmış sayılmayacak. Her senaryoyu en az üç farklı girdiyle tekrar çalıştıracağız; beklenen araç seçimini, çıktıyı ve hata davranışını kaydedeceğiz.
