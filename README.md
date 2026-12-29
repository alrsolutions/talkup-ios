# TalkUp iOS App — Free aayi build cheythu iPhone-il install cheyyam 📱💚

Ithu TalkUp-inte **native iPhone app** aanu (Swift + WKWebView).
App open cheythaal https://talkup-cwn.pages.dev/ load aakum, pakshe
**contacts automatic** aayi edukkaan pattum (Import Contacts → Allow),
camera/mic permission-um native aayi kittum. Logo: Premium C neon.
Bundle ID: `com.alrsolutions.talkup`

Mac venda, paisa venda. **GitHub** free aayi build cheythu tharum,
**AltStore / SideStore** free Apple ID vechu iPhone-il install cheyyum.

---

## Step 1 — GitHub-il code iduka (one time)

1. https://github.com il free account undaakku (illenkil).
2. **New repository** → peru `talkup-ios` → **Public** select cheyyu →
   Create. (Public aanel macOS build minutes free aanu. Ee code-il
   secret onnum illa, public aayaalum kuzhappamilla.)
3. Ee `talkup-ios` folder-ile **ellaa files-um** repo-yilekku upload
   cheyyu. `.github/workflows/build-ios.yml` file-um venam — GitHub
   website vazhi upload cheyyumbol hidden `.github` folder miss aakaan
   chance und, athu koodi undennu urappu varuthu.
   Computer-il Git undenkil:
   ```
   git init
   git add .
   git commit -m "TalkUp iOS"
   git branch -M main
   git remote add origin https://github.com/<ningalude-username>/talkup-ios.git
   git push -u origin main
   ```

## Step 2 — IPA build cheyyuka (free)

1. GitHub repo → **Actions** tab → **Build TalkUp iOS (unsigned IPA)**
   → **Run workflow**.
2. Kurachu minute kazhinjaal green tick varum. Aa run open cheythu
   thazhe **Artifacts** → **TalkUp-unsigned-ipa** download cheyyu.
3. Download aayathu oru ZIP aanu, athinullil **`TalkUp-unsigned.ipa`**
   und. Athaanu install cheyyenda file.
   (Artifact 30 divasam kazhinjaal expire aakum; veendum Run workflow
   cheythaal puthiyathu kittum.)

IPA **unsigned** aanu — athu thanne aanu vendathu. AltStore/SideStore
install cheyyumbol ningalude free Apple ID vechu sign cheytholum.

## Step 3 — iPhone-il install cheyyuka (free Apple ID)

Randu vazhi und. **SideStore aanu easy** — computer one time mathram.

### Option A: SideStore (recommended)

1. Computer-il (Windows/Mac/Linux) SideStore setup cheyyu:
   https://sidestore.io — official guide follow cheyyu. Computer
   **first time mathram** venam (pairing file undaakkaan).
   Latest version thanne edukku (pazhaya version-il Apple sign-in
   pani kittiyittund).
2. iPhone-il SideStore open cheythu same Apple ID vechu sign in cheyyu.
   SideStore-inte VPN app (WireGuard / LocalDevVPN) ON aakku —
   install/refresh cheyyumbol athu venam, Wi-Fi-um venam
   (mobile data pattilla).
3. `TalkUp-unsigned.ipa` iPhone-ile **Files** app-il save cheyyu.
4. SideStore → **My Apps** → **+** → IPA select cheyyu.
   TalkUp Home Screen-il varum 💚
5. iOS 16+ aanel **Developer Mode** ON aakkanam:
   Settings → Privacy & Security → Developer Mode → ON → restart.

### Option B: AltStore

1. Computer-il **AltServer** install cheyyu: https://altstore.io
   (Windows aanel iTunes + iCloud Apple website-il ninnu thanne
   install cheyyu, Microsoft Store version venda.)
2. iPhone computer-umayi connect cheythu **Trust** kodukku,
   AltServer menu-vil ninnu AltStore iPhone-il install cheyyu.
3. AltStore-il Apple ID sign in cheythu, **My Apps → +** →
   `TalkUp-unsigned.ipa` select cheyyu.
4. Refresh cheyyaan computer-il AltServer run cheyyanam, iPhone-um
   computer-um **same Wi-Fi**-il venam.

---

## ⚠️ Free Apple ID limits (ariyaan vendi)

Apple free account-inu 3 limit und — AltStore aayalum SideStore
aayalum same:

- **7 divasam:** app 7 divasam kazhinjaal open aakilla.
  AltStore/SideStore-il **Refresh All** tap cheythaal veendum
  7 divasam kittum. Data pokilla, app delete cheyyaruthu.
  SideStore aanel phone-il thanne refresh cheyyaam (Wi-Fi + VPN ON).
  AltStore aanel computer same Wi-Fi-il ON aayirikkanam.
  SideStore thanneyum refresh cheyyanam — athu expire aayaal
  computer veendum venam.
- **3 apps mathram:** oru samayam 3 sideloaded apps mathrame
  pattullu. SideStore/AltStore thanne athil onnaanu.
  Appol TalkUp + SideStore = 2, pinne onnu koodi pattum.
- **10 App IDs / 7 divasam:** puthiya apps kure install cheythaal
  ee limit adikkum. TalkUp mathram aanel kuzhappamilla.

Ee limit ellaam **paid Apple Developer account ($99/year)** eduthaal
pokum: app 1 varsham work cheyyum, **TestFlight** vazhi friends-inu
easy aayi kodukkaam, **App Store**-ilum idam. TalkUp valuthaakumbol
athu nokkaam.

## Push notification — ippo illa

Free Apple ID sideload app-inu Apple push (APNs) kittilla.
App open aayirikkumbol message/call ellaam varum. App close
cheythaalum notification venamenkil ippo **Home Screen PWA**
(website Add to Home Screen) upayogikku, allenkil paid developer
account eduthu APNs add cheyyaam. Code-il placeholder note und.

## Contacts engane work cheyyum

TalkUp app-il **Contacts tab → Import Contacts** tap cheyyu →
iPhone permission chodikkum → **Allow**. Contacts automatic aayi
load aayi, TalkUp users-inu green TalkUp badge kaanikkum.
Contacts phone-il thanne aanu save aakunnathu; number mathram
TalkUp check cheyyaan server-ilekku pokum (Android APK pole thanne).

## Files

- `project.yml` — XcodeGen project spec (Mac undenkil
  `brew install xcodegen && xcodegen generate` cheythu Xcode-il
  open cheyyaam)
- `TalkUp/ContentView.swift` — WebView + contacts bridge
  (`window.TalkUpIOS.getContacts()` → `window.onTalkUpContacts(json)`)
- `TalkUp/Assets.xcassets` — Premium C logo
- `.github/workflows/build-ios.yml` — free cloud build → unsigned IPA
