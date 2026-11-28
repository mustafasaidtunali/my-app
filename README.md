# my_app

Flutter ile hazırlanmış örnek uygulama:

- **Ana ekran** (`lib/screens/home_screen.dart`): logo/başlık, banner, tarayıcıyı açan buton, ayarlar ve geri bildirim alanı
- **Ayarlar ekranı** (`lib/screens/settings_screen.dart`): 4 menü butonu ve geri oku
- **Tarayıcı** (`lib/screens/browser_screen.dart`): `webview_flutter` ile arama/adres çubuğu ve boykot uyarısı
- **Boykot listesi** (`lib/screens/boycott_list_screen.dart`): "Ekle" tuşuyla link + neden eklenir, liste cihaza kaydedilir

## Kullanım

1. Ana ekrandan tarayıcıyı açın.
2. Sağ üstteki engel simgesine basarak **Boykot listesi**ne girin.
3. **Ekle** tuşuyla bir link ve (isteğe bağlı) neden yazın.
4. Tarayıcıda o siteye girilmeye çalışılırsa "Girmeye çalıştığınız site boykot." uyarısı çıkar.
   Kullanıcı **Nedenini göster**, **Bunu yoksay ve devam et** veya **Vazgeç** seçeneklerinden birini seçer.

## Kurulum

Bu zip yalnızca `lib/` ve `pubspec.yaml` dosyalarını içerir. Android/iOS klasörlerini oluşturmak için proje klasöründe şunu çalıştırın:

```bash
flutter create . --project-name my_app --platforms=android,ios
flutter pub get
flutter run
```

## Android ayarı

`flutter create` sonrası `android/app/src/main/AndroidManifest.xml` dosyasında, `<application>` etiketinden önce internet iznini ekleyin:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Derleme sırasında minSdk hatası alırsanız `android/app/build.gradle` içinde `minSdkVersion` değerini 21 veya üzerine çıkarın.
