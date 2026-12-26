# NOS for Windows 11

**English** · [Türkçe](#türkçe) · [Package manifest](manifest.json) · [License](LICENSE)

## Windows 11 optimization kit

For an existing Windows 11 installation, use the standalone kit. Back up your files before applying system changes. Only apply settings you understand on computers you own or manage.

1. Open [manifest.json](manifest.json). Its `url` points to the current ZIP. The same file provides the version and SHA-256 checksum.
2. In PowerShell, run `Get-FileHash .\NOS-vX.Y.Z.zip -Algorithm SHA256` using the downloaded filename. Compare the output with `sha256` in the manifest. Stop if they differ.
3. Extract the entire ZIP. Open `Launch-GUI.cmd` for the graphical interface or `Launch.cmd` for the toolbox.

For install or repair, review [install.ps1](install.ps1) first. The installer requests administrator access, checks the package hash and installs under `C:\NOS`. Installed copies can check for updates with **[U]** in the toolbox.

## Windows installation media

No NOS installation image is currently available here. The standalone ZIP is a toolkit for an existing Windows installation. For standard installation media, use [Microsoft’s Windows 11 download page](https://www.microsoft.com/software-download/windows11).

## Türkçe

### Windows 11 optimizasyon kiti

Mevcut Windows 11 kurulumunda bağımsız kiti kullanabilirsin. Sistem ayarlarını değiştirmeden önce dosyalarını yedekle. Yalnızca sana ait veya yönetmeye yetkili olduğun bilgisayarlarda, etkisini bildiğin ayarları uygula.

1. [manifest.json](manifest.json) dosyasını aç. `url` güncel ZIP’in indirme bağlantısıdır. Aynı dosyada sürüm ve SHA-256 değeri de bulunur.
2. PowerShell’de indirdiğin dosyanın adını kullanarak `Get-FileHash .\NOS-vX.Y.Z.zip -Algorithm SHA256` komutunu çalıştır. Sonuç `sha256` ile eşleşmiyorsa devam etme.
3. ZIP’i tüm içeriğiyle çıkar. Görsel arayüz için `Launch-GUI.cmd`, araç kutusu için `Launch.cmd` dosyasını aç.

Kurulum veya onarım için önce [install.ps1](install.ps1) dosyasını incele. Kurucu yönetici izni ister, paket özetini doğrular ve `C:\NOS` klasörüne kurar. Kurulu kopyalarda araç kutusundaki **[U]** ile güncellemeleri denetleyebilirsin.

### Windows kurulum medyası

Şu anda burada NOS içeren bir kurulum imajı sunulmuyor. ZIP paketi mevcut Windows üzerinde kullanılır. Standart Windows 11 medyasını [Microsoft’tan](https://www.microsoft.com/tr-tr/software-download/windows11) edinebilirsin.
