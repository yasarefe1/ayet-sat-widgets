# Ayet ve SATBite

Ayet, AlQuran Cloud üzerinden alınan Diyanet mealini internet bağlantısı olmadan gösterir. Metin 114 sure ve 6.236 ayet içerir. SATBite, Vocab, Math ve Grammar kategorilerinde 60 özgün alıştırma içerir.

## Derleme

Xcode 26 ve XcodeGen gereklidir. Her uygulamanın dizininde `xcodegen generate` çalıştırın ve üretilen projeyi açın. Minimum sürüm iOS 17'dir. iOS 26'da düğmeler Liquid Glass kullanır.

GitHub Actions, main dalından iki ayrı imzasız IPA üretir. Her IPA uygulamayı ve WidgetKit uzantısını içerir. Cihazda kurulum için ikisinin de uygun geliştirme profilleriyle yeniden imzalanması gerekir.

## Yerel kayıt ve App Groups

IPA paketlerinde App Group yetkisi varsayılan olarak kapalıdır. Uygulama ve widget kendi UserDefaults alanlarında çalışır. Bu kurulumda ayet konumu, font ve tema ayarları, özel sorular ve quiz istatistikleri iki süreç arasında paylaşılmaz. Uygulama ve widget birlikte kullanılacaksa aynı App Group yetkisini iki hedefe de ekleyip her ikisini o grubu destekleyen profillerle imzalayın. Kod Ayet için `group.com.yasarefe.ayet`, SATBite için `group.com.yasarefe.satbite` grubunu kullanır.

Kilit ekranında iOS, widget düğmelerini kullanmadan önce kimlik doğrulaması isteyebilir.

## Kaynak

Diyanet Türkçe meali: https://api.alquran.cloud/v1/quran/tr.diyanet
