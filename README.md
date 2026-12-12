# Otopark Doluluk Sayacı (AT89C51, Assembly)

Bir otoparka giren ve çıkan araçları sayan, boş yer sayısını 7 segment ekranda gösteren ve otopark dolduğunda giriş bariyerini açmayan bir sistem. Kod tamamen **8051 Assembly** ile **Keil µVision (A51)** kullanılarak yazıldı, devre **Proteus 8** ile simüle edildi.

## Proteus devresi

![Proteus devresi](img/proteus_devre.png)

## Devre şeması

![Devre şeması](img/devre_semasi.png)

## Senaryo

1. Otoparkın kapasitesi **9 araçtır**. Açılışta ekranda **9** yazar ve yeşil LED yanar.
2. **Giriş sensörüne (S1)** basılınca, boş yer varsa bariyer (step motor) **90° açılır**, araç geçer, **3 saniye** sonra bariyer kapanır. Boş yer sayısı 1 azalır.
3. **Çıkış sensörüne (S2)** basılınca boş yer sayısı 1 artar. Bariyer açıkken bile çıkış hemen sayılır ve ekrana yansır.
4. Boş yer **0** olunca **kırmızı LED** yanar; giriş sensörüne basılsa bile **bariyer açılmaz**.
5. Otopark tamamen boşken (9) gelen çıkış sinyali sayılmaz; sayı kapasiteyi aşamaz.

## Assembly'de kullanılan konular

| Konu | Projedeki karşılığı |
|---|---|
| Harici kesmeler (INT0, INT1) | Giriş ve çıkış sensörleri; düşen kenarda tetiklenir (`IT0`, `IT1`) |
| Kesme önceliği (IP register) | Çıkış kesmesi yüksek öncelikli (`SETB PX1`): bir araç çıkarken sayım asla gecikmez |
| Kesme vektörleri | `ORG 0003H` (INT0), `ORG 0013H` (INT1), dönüş `RETI` ile |
| Yığın ve bağlam saklama | ISR'lerde `PUSH ACC` / `PUSH PSW`, yığın `MOV SP,#5FH` ile değişkenlerin üstüne taşındı |
| `INC` / `DEC` | Boş yer sayacı |
| `CJNE` ve `JZ` | Kapasite ve doluluk kontrolü |
| Tablo okuma (`MOVC A,@A+DPTR`) | Sayı → 7 segment kodu, adım no → step motor bobin düzeni |
| Bit komutları (`SETB`, `CLR`, `JB`) | LED'ler ve kesme → ana program bayrağı |
| `DJNZ` ile gecikme | 1 ms'lik gecikme rutini (12 MHz'de 4 çevrim × 250 = 1000 µs) |

## Malzemeler

| Etiket | Bileşen | Proteus adı |
|---|---|---|
| U1 | Mikrodenetleyici | AT89C51 |
| U2 | Motor sürücü | L293D |
| — | 7 segment, ortak anot | 7SEG-COM-ANODE |
| — | Bipolar step motor | MOTOR-BISTEPPER |
| S1, S2 | Giriş / çıkış sensörü | BUTTON |
| — | Yeşil ve kırmızı LED | LED-GREEN, LED-RED |
| RN1 | 8 × 10 kΩ direnç dizisi (P0 pull-up) | RESPACK-8 |
| R1–R7 | 1 kΩ (segment dirençleri) | RES |
| — | 1 kΩ × 2 (LED dirençleri) | RES |
| — | 10 kΩ × 2 (buton pull-up) | RES |

Gerçek devrede ayrıca: 12 MHz kristal + 2 × 33 pF, reset devresi (10 µF + 10 kΩ), butonlara 100 nF, 7805 ile 5 V besleme.

## Bağlantılar

| Birim | Pin | AT89C51 |
|---|---|---|
| 7 segment | a–g | P0.0–P0.6 (her birinde 1 kΩ) |
| RN1 RESPACK-8 | Pin 1 / pin 2–9 | +5V / P0.0–P0.7 (8051 ile 1 kΩ dirençler arasına) |
| 7 segment | COM (ortak anot) | +5V |
| L293D | IN1, IN2, IN3, IN4 (2, 7, 10, 15) | P1.0, P1.1, P1.2, P1.3 |
| L293D | EN1, EN2, VSS (1, 9, 16) | +5V |
| L293D | VS (8) | +12V |
| L293D | OUT1–OUT2 (3, 6) | Step motor bobin A |
| L293D | OUT3–OUT4 (11, 14) | Step motor bobin B |
| S1 (giriş) | +5V – 10 kΩ – pin; buton pin ile GND arasında | P3.2 (INT0) |
| S2 (çıkış) | +5V – 10 kΩ – pin; buton pin ile GND arasında | P3.3 (INT1) |
| Yeşil LED | +5V – 1 kΩ – LED – pin | P3.4 |
| Kırmızı LED | +5V – 1 kΩ – LED – pin | P3.5 |
| AT89C51 | EA (31) | +5V |

## Tasarım notları

- **7 segment ortak anottur ve P0'a bağlıdır.** Ortak anotlu ekranda segment, pin 0 olunca yanar; P0 da lojik 0'da akım çekmekte iyidir. 1 kΩ ile segment başına ~2,6 mA akar; 7 segment birden yansa da toplam ~18 mA, P0'ın 26 mA'lik sınırının altında kalır.
- **P0'da RN1 (RESPACK-8) pull-up dizisi var.** P0'ın içinde pull-up yoktur; lojik 1 olan pin boşta kalır. Proteus bu boşta kalan hatları 1 kΩ'luk dirençlerin arkasında doğru hesaplayamadığı için ekran yanmıyordu. RN1 her hattın seviyesini netleştirir; gerçek devrede de zararı yoktur.
- **LED'ler de aynı nedenle aktif düşüktür:** pin 0 → LED yanar.
- **Step motor L293D ile sürülür.** L293D'nin girişleri çok az akım çektiği için 8051'in zayıf "1" çıkışı yeterlidir; içindeki diyotlar bobinlerin ters gerilimine karşı korur. Tam adım dizisi `05h → 06h → 0Ah → 09h`; ters sırayla gönderilince motor geri döner. Hareket bitince bobinlerin enerjisi kesilir (`P1 = 00h`), böylece motor ve L293D boşuna ısınmaz.
- **Kesme ile ana program arasındaki iş bölümü:** Kesmeler kısa tutuldu. Giriş kesmesi yalnızca bir bayrak (`GIRIS_ISTEK`) kurar; bariyeri ana program açar. Böylece bariyer açılırken bile çıkış kesmesi anında çalışabilir.
- **Yarış durumuna karşı önlem:** Ana program önce `DEC BOS` yapar, sonra bayrağı siler. Sıra ters olsaydı, iki komut arasına denk gelen ikinci bir giriş sinyali son boş yer için iki kez sayım yaptırıp sayacı 255'e düşürebilirdi.

## Çalıştırma

1. **Keil:**
   - **Project → New µVision Project**, cihaz olarak **AT89C51** seçin. "Copy STARTUP.A51?" sorusuna **Hayır** deyin.
   - `src/otopark.a51` dosyasını **Source Group 1**'e ekleyin.
   - **Options for Target → Target:** Xtal = **12 MHz**; **Output:** **Create HEX File** işaretli.
   - **F7** ile derleyin.
2. **Proteus:**
   - AT89C51 → Program File: `.hex`, Clock Frequency: **12MHz**
   - MOTOR-BISTEPPER → **Step Angle: 7.5** (12 adım = 90°)
   - 5 V için **POWER**, L293D'nin VS ucu için etiketi **+12V** olan bir POWER terminali, toprak için **GROUND**.
3. Simülasyonu başlatın:
   - **S1**'e tıklayın: bariyer açılır, ekran 8 olur, 3 sn sonra bariyer kapanır.
   - S1'e 9 kez basıp otoparkı doldurun: ekran **0**, kırmızı LED yanar, S1 artık bariyeri açmaz.
   - **S2**'ye basın: ekran 1 olur, yeşil LED yeniden yanar.

## Notlar

- Kapasite tek haneli ekran nedeniyle en fazla 9'dur. Koddaki `KAPASITE EQU 9` satırıyla 1–9 arasında değiştirilebilir.
- Aynı anda tek araç işlenir: bariyer açıkken gelen ikinci giriş isteği, bariyer kapandıktan sonra sırayla işlenir.
- Kod, bir 8051 emülatöründe senaryolarla test edildi: giriş, bariyer açıkken çıkış, otoparkın dolması, doluyken giriş denemesi, aynı anda giriş ve çıkış (çıkış önce sayılır) ve boşken çıkış.
- Kod boyutu 246 byte'tır; Keil'in ücretsiz sürümünün 2 KB sınırının çok altındadır.
