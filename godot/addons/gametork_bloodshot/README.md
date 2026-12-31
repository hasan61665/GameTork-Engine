# GameTork Bloodshot Bridge

Bu Godot 4 EditorPlugin, Bloodshot tarafından üretilen statik GLB varlıklarını açık sahneye ekler. Bloodshot Android runtime değildir; Linux x86_64 üretim işinde çalışır ve GLB çıktısı Godot'un yerel glTF importer'ına verilir.

## Kurulum

1. Bu klasörü Godot projesinin `addons/gametork_bloodshot/` dizinine kopyala.
2. Project > Project Settings > Plugins bölümünden **GameTork Bloodshot Bridge** eklentisini etkinleştir.
3. Bir 3D sahne aç, sağ dock'taki **GLB varlığı seç ve sahneye ekle** düğmesine bas.
4. Bloodshot çıktısı olan `.glb` dosyasını seç. Godot varlığı sahneye ekler; sahneyi kaydet.

## Sınırlar

- GLB statik geometri ve materyal aktarımı için kullanılır.
- İskelet, animasyon klipleri ve simülasyonların her kombinasyonu otomatik olarak oyun-ready değildir; Godot içinde doğrulanmalıdır.
- Eklenti yalnızca sahneye varlık ekler; Bloodshot CLI'ını Android cihazda çalıştırmaz.
