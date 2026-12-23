# Utočište za životinje

Projekat iz predmeta *Razvoj multiplatformskih aplikacija*

## Članovi tima

| Ime i prezime | Broj indeksa | GitHub |
|---|---|---|
| Zorana Mrkić | 124/24 SI | zoranamrkic05 |
| Ana Jocić | 110/24 SI | jocicana |

## Opis sistema

Utočište prima napuštene životinje različitih vrsta (psi, krave, koze, konji), brine o njima i traži im novi dom. Budući vlasnici podnose zahteve za udomljavanje, volonteri i veterinari vode dnevnu evidenciju o životinjama, a koordinator odobrava zahteve i prati kapacitet. Životinje koje zbog zdravlja, starosti ili ponašanja ostaju u utočištu trajno otvaraju se za virtuelno kumstvo — mesečnu pomoć u izdržavanju, u kojoj može učestvovati više kumova.

Glavni pojam sistema je **životinja**; zahtevi za udomljavanje i kumstva vezuju se za njen zapis.

## Ispunjenost zahteva

**1. Uloge.** Sistem ima četiri uloge sa različitim ovlašćenjima: posetilac (javni katalog), korisnik (podnosi zahtev i preuzima kumstvo), volonter i veterinar (vode evidenciju nege i zdravlja) i koordinator (odobrava zahteve, upravlja kapacitetom i statusima).

**2. Stanja.** Životinja prolazi kroz stanja: primljena, u karantinu, spremna za udomljavanje, rezervisana i udomljena, uz sporedna stanja trajni štićenik i vraćena.

**3. Pravila.** Korisnik može imati najviše dva aktivna zahteva, a zahtev se povlači samo do odobrenja. O zaključavanju životinje odlučuje server: kada prvi zahtev bude odobren, životinja prelazi u stanje rezervisana i svi ostali zahtevi za nju automatski se odbijaju — a pošto pravo odobravanja imaju koordinator i stariji volonter, dve osobe mogu istovremeno odlučivati o istoj životinji.

**4. Rad bez mreže.** Volonter unosi dnevnu evidenciju nege (hranjenje, šetnja, terapija, fotografija) u boksovima i ispustima gde često nema signala, a zapisi se šalju serveru pri povratku mreže; korisnik bez mreže može povući sopstveni zahtev ili otkazati kumstvo.

**5. Posao za osoblje.** Koordinator radi sa presekom svih zapisa — tabla popunjenosti boksova, kalendar vakcinacija i terapija za sve životinje, uporedni pregled konkurentskih zahteva po životinji i pregled kumstava — što zahteva veći ekran.

**6. Javni sadržaj.** Bez prijave su dostupni katalog životinja spremnih za udomljavanje sa zasebnom stranicom po životinji, lista životinja koje traže kuma, uslovi udomljavanja i radno vreme; stranica pojedinačne životinje je upravo ono što ljudi traže preko pretraživača.

## Pokretanje

Potrebni su Docker Desktop i Flutter 3.47.6.

### Baza i server

Iz korena repozitorijuma (PowerShell):

```powershell
copy .env.example .env
docker compose up -d
```

`compose.yaml` podiže dva servisa:

| Servis | Šta radi | Adresa |
| --- | --- | --- |
| `db` | PostgreSQL 17; pri prvom pokretanju prazne baze sam učitava šemu iz `apps/server/db/schema.sql` | `localhost:5433` |
| `server` | server u Dartu na Relic-u, slika iz `apps/server/Dockerfile` | http://localhost:8080 |

Lozinka baze, `DEMO_PASSWORD`, `JWT_SECRET` i portovi su u `.env`, koji nije u git-u. Ako je port zauzet, promenite ga u `.env`: `POSTGRES_PORT` (i isti port u `DATABASE_URL`), `SERVER_PORT` (aplikacije tada pokrenite sa `--dart-define=SERVER_URL=http://localhost:<port>`) ili `ADMINER_PORT`. Kada je baza prazna, server upisuje početne podatke.

Provera: `curl.exe localhost:8080/health` (odgovor `ok`).

Šema se učitava samo u praznu bazu. Za KT3 dodata je tabela `idempotency_keys`, pa bazu napravljenu pre toga treba napraviti ponovo: `docker compose down -v`, pa `docker compose up -d --build`.

| Komanda | Šta radi |
| --- | --- |
| `docker compose logs server` | ispis servera |
| `docker compose up -d --build server` | nova slika servera posle izmene u `apps/server` ili u paketima |
| `docker compose down` | gasi sistem, podaci ostaju |
| `docker compose down -v` | gasi sistem i briše bazu; sledeći `up -d` ponovo učitava šemu i početne podatke |

Baza u pregledaču: `docker compose --profile tools up -d adminer`, pa http://127.0.0.1:8082. SQL iz terminala: `docker compose exec db psql -U utociste -d utociste`.

Server bez kontejnera, za debugger i brži restart:

```powershell
docker compose stop server
dart run apps/server/bin/server.dart
```

Server se zaustavlja sa Ctrl+C.

### Aplikacije

Prvo, u korenu repozitorijuma:

```powershell
flutter pub get
```

Aplikacije rade nad serverom. Android emulator ga nalazi na `10.0.2.2:8080`, a telefon na mreži uz `flutter run --dart-define=SERVER_URL=http://<IP računara>:8080`. Pregledač sme da zove server samo sa adrese iz `CORS_ORIGINS` u `.env`, pa backoffice u pregledaču radi na fiksnom portu 8081.

Mobilna aplikacija (Android emulator ili telefon):

```powershell
cd apps/mobile
flutter run
```

Mobilna aplikacija na Windows-u, gde plugin za obaveštenja nema implementaciju, a ostatak aplikacije radi isto:

```powershell
cd apps/mobile
flutter run -d windows
```

Backoffice (Windows ili pregledač):

```powershell
cd apps/backoffice
flutter run -d windows
```

```powershell
cd apps/backoffice
flutter run -d chrome --web-port 8081
```

Bez prijave su dostupni samo provera servera (`/health`) i sama prijava; katalog, zahtevi i sav rad osoblja traže prijavu.

### Demo nalozi

Lozinka za sve naloge je vrednost `DEMO_PASSWORD` iz `.env`.

| Nalog | Uloga | Aplikacija |
| --- | --- | --- |
| `udomitelj1`, `udomitelj2` | udomitelj | mobilna |
| `volonter1` | volonter | backoffice |
| `stariji1` | stariji volonter | backoffice |
| `veterinar1` | veterinar | backoffice |
| `koordinator1` | koordinator | backoffice |

### Testovi

Testovi paketa, plugina i aplikacija, u folderu svakog od njih (`packages/*`, `plugins/*`, `apps/mobile`, `apps/backoffice`):

```powershell
flutter test
```

Testovi servera traže pokrenutu bazu (`docker compose up -d db`) i rade nad posebnim test bazama `utociste_test_*`, pa ne diraju podatke iz razvoja:

```powershell
cd apps/server
dart test
```

## Odluke za KT2

### Pravila

| Pitanje | Odluka | Odbačeno i zašto |
| --- | --- | --- |
| Vrsta pravila | izbor jednog od više zahteva: prvi odobren zahtev rezerviše životinju, a ostali zahtevi na čekanju za nju se odbijaju; odlučuju koordinator i stariji volonter, pa dvoje može odlučivati istovremeno | „preklapanje u vremenu“ i „prag glasova“ ne opisuju našu temu |
| Ko konačno garantuje | baza, u jednoj transakciji: uslovni `UPDATE animals ... WHERE status = 'ready-for-adoption'` (0 redova znači da je neko već odobrio), pa promena svih zahteva za tu životinju; delimični jedinstveni indeksi dozvoljavaju najviše jedan odobren zahtev po životinji | provera u use case-u ili u kodu servera: dva istovremena poziva prođu proveru pre upisa, pa bi životinja bila odobrena dvaput |
| Šta vidi onaj ko je zakasnio | 409 sa kodom `invalid-request-transition` ili `animal-not-adoptable`, poruka i ponovo učitana lista, na kojoj se vidi da je drugi zahtev odobren | tiho prepisivanje (pobeđuje poslednji): životinja bi bila rezervisana za dva zahteva |
| Najviše 2 aktivna zahteva po korisniku | u transakciji `SELECT ... FROM users WHERE id = @user FOR UPDATE`, pa brojanje i upis; duplikat za istu životinju sprečava delimični jedinstveni indeks, a greška `23505` postaje 409 | samo `count(*)`: ne zaključava ništa, pa dva poziva sa dva uređaja vide isti broj i oba upišu |

### Ugovor

| Pitanje | Odluka | Odbačeno i zašto |
| --- | --- | --- |
| Šta vidi koja uloga | udomitelj i posetilac vide javne podatke životinje i samo svoje zahteve; osoblje vidi sve; tuđ zahtev je 404 | jedan odgovor za sve i sakrivanje u klijentu: podaci bi ipak stigli preko mreže |
| Vreme | trenutak u UTC-u, ISO 8601 (`2026-11-08T10:00:00Z`); datum rođenja je datum (`2023-04-15`) | lokalno vreme bez zone: telefon i server ga čitaju u različitim zonama |
| Stanja | objekat sa poljem `kind` i poljima tog stanja, npr. `{"kind": "in-quarantine", "since": ..., "until": ...}`; stanja zahteva kao string | broj (`status: 2`): nečitljivo i lomi se pri promeni redosleda |
| Greške | RFC 9457 (`application/problem+json`) sa kodom pravila i granicama; klijent od koda pravi istu domensku grešku kao pri proveri na uređaju | samo tekst poruke: klijent ne bi znao koje pravilo je prekršeno |
| Deo velike liste | filter na serveru (`?status=...&species=...`), bez straničenja, jer utočište ima desetine životinja | straničenje kursorom: više posla bez koristi za ovu količinu podataka |

### Klijenti

| Pitanje | Odluka | Odbačeno i zašto |
| --- | --- | --- |
| Kako klijent saznaje za tuđu promenu | osvežavanje: povlačenje nadole u mobilnoj, dugme u backoffice-u; ponovno učitavanje posle svake akcije i posle odbijenog poziva | WebSocket ili SSE: dovoljno je da se promena vidi posle osvežavanja, a push traži dodatni server i stanje veze |
| Šta pregledač ne dozvoljava | poziv sa druge adrese rešava CORS na serveru (`CORS_ORIGINS`, backoffice na fiksnom portu 8081); nema `dart:io`, pa `api_client` uslovnim importom bira `BrowserClient`; nema bezbednog skladišta, pa je sesija u HttpOnly kolačiću | `Access-Control-Allow-Origin: *`: ne radi sa kolačićima i dozvoljava bilo kom sajtu da zove server |

### Korisnici

| Pitanje | Odluka | Odbačeno i zašto |
| --- | --- | --- |
| Šta je dostupno bez prijave | ništa osim provere servera i same prijave; udomitelj se prijavljuje na ulazu u aplikaciju, jer je aplikacija alat za podnošenje i praćenje zahteva | javni katalog: zapis životinje nosi stanje sa podacima o drugim korisnicima (ko je primio, kome je rezervisana), pa bi javni odgovor tražio poseban, okrnjen DTO; katalog u aplikaciji bez prijave, sa prijavom tek kod slanja zahteva: više stanja i ruta, a posetilac bez naloga ionako ne može ništa da uradi sa životinjom |
| Prijava | korisničko ime i lozinka; lozinke su heširane Argon2id-om; pogrešna lozinka i nepostojeći nalog daju isti odgovor | čuvanje lozinke u čistom tekstu ili brzim hešom: krađa baze otkriva lozinke |
| Sesija | JWT (HS256) sa korisnikom, ulogom i istekom; mobilna i Windows ga šalju u zaglavlju `Authorization: Bearer`, a pregledač ga dobija samo u HttpOnly kolačiću; istekla ili izmenjena sesija je 401 `session-expired`, a aplikacija vraća korisnika na prijavu | token u `localStorage` pregledača: dostupan svakom skriptu na stranici |
| Ko sme da menja tuđi zapis | udomitelj povlači samo svoj zahtev i samo dok je na čekanju; koordinator i stariji volonter odlučuju o zahtevima na čekanju; prijem i promena stanja životinje: koordinator; kraj karantina: koordinator ili veterinar; server proverava svaku akciju (403 `not-allowed`) | provera samo u aplikaciji: poziv mimo aplikacije bi prošao |

### Ostalo

| Pitanje | Odluka | Odbačeno i zašto |
| --- | --- | --- |
| Baza | PostgreSQL 17 u Docker-u: transakcije, zaključavanje redova, delimični jedinstveni indeksi | SQLite: zaključava celu bazu pri upisu i nema poseban servis; MongoDB: transakcija nad više dokumenata je složenija |
| Šema | bez alata za migracije: jedan `apps/server/db/schema.sql`, koji Postgres izvršava pri prvom podizanju; posle izmene `docker compose down -v` pa `up -d` | migracije: korisne kada baza ima podatke koje čuvamo, a mi uvek krećemo od početnih podataka |
| Početni podaci | server ih upisuje kada je baza prazna | SQL skripta sa podacima: heševi lozinki bi morali da budu u repozitorijumu |
| Spoljni servis | obaveštenje podnosiocu kada je zahtev odobren ili odbijen: port `AdoptionNotifier`, lažna implementacija na serveru koja piše u log, ključ `NOTIFIER_API_KEY` samo u `.env` servera | poziv servisa iz aplikacije: ključ bi bio u aplikaciji, koju svako može da raspakuje |

## Odluke za KT3

### Koji klijent radi bez mreže

Bez mreže radi **mobilna aplikacija udomitelja** (Android).

- **Čiji posao staje i koliko dugo.** Udomitelj dolazi u utočište da upozna životinje. U boksovima i ispustima često nema signala, a put do utočišta vodi van grada, pa je bez mreže od nekoliko minuta do celog dana.
- **Šta tada mora da vidi i uradi.** Mora da vidi svoje zahteve, njihovo stanje i životinju na koju se odnose (ime, vrsta, fotografija). Mora i da povuče zahtev na čekanju kada se posle upoznavanja životinje predomisli, bez čekanja da se vrati u domet.
- **Koliko uređaja menja iste podatke.** Udomitelj obično koristi jedan telefon, ponekad dva. O istom zahtevu odlučuju i koordinator i stariji volonter iz backoffice-a, pa isti zahtev menjaju bar dve strane.
- **Zašto ne backoffice.** Osoblje radi u kancelariji, sa stabilnom mrežom. O tome koji zahtev dobija životinju mora da odluči server (KT2), pa odobravanje bez mreže ne sme da postoji, a backoffice bi bez mreže mogao samo da čita. Backoffice u pregledaču ionako radi samo uz mrežu, pa samo prikazuje traku „Nema veze sa serverom. Izmene nisu moguće dok se veza ne vrati.“
- **Odbačeno: dnevnik nege za volontere** (zahtev 4 teme). Taj deo sistema još ne postoji, a traži novu ulogu u mobilnoj aplikaciji, koja je sada samo za udomitelje. Ako se napravi, ide kroz isti red operacija.

Da je izabran backoffice, `LocalFirstRequests` i drift baza bi prešli u `apps/backoffice` (desktop bi dobio lokalnu bazu, a pregledač `OnlineRequestsFeed`). Portovi u `use_cases` i `AdoptionRequestBloc` bi ostali isti.

### Šta je na uređaju

| Pitanje | Odluka | Odbačeno i zašto |
| --- | --- | --- |
| Koji ekrani rade bez mreže | **Moji zahtevi** i **Detalj zahteva**; čitaju samo iz lokalne baze (drift), preko `RequestsFeed.watch()` | katalog bez mreže: novi zahtev ionako ne sme da se pošalje bez mreže, pa katalog nije posao koji udomitelj mora da završi u boksu |
| Koji su namerno samo uz mrežu | katalog, detalj životinje i forma zahteva; bez veze pokazuju „Katalog traži vezu sa serverom. Vaši zahtevi su dostupni i bez mreže.“ i dugme „Pokušaj ponovo“ | prazan ekran ili beskrajno učitavanje |
| Šta se čuva i u kom obliku | moji zahtevi i životinje na koje se odnose, kao JSON iz ugovora (`AdoptionRequestDto`, `AnimalDto`); prijavljeni korisnik; vreme poslednjeg osvežavanja; red operacija (`Outbox`) | kolona za svako polje: svaka izmena DTO-a bi tražila izmenu šeme na telefonu |
| Koliko unapred | svi moji zahtevi (najviše nekoliko desetina); fotografije su u aplikaciji (paket `ui`), pa im ne treba keš | keš celog kataloga: više podataka, a ne koristi poslu koji radi bez mreže |
| Kako korisnik zna koliko su podaci stari | lampica na vrhu ekrana: „Povezano · osveženo u 10:42“ ili „Nema veze sa serverom · poslednji podaci od 10:42“ | podaci bez vremena: korisnik ne zna da gleda staro stanje |
| Šta se briše pri odjavi i isteku prijave | zahtevi, životinje, korisnik i vreme osvežavanja (`clearCache`); **red operacija ostaje**; prijava drugog korisnika na istom telefonu takođe briše keš | brisanje cele baze: tiho bi obrisalo neposlata povlačenja |
| Pokretanje bez mreže | prijavljen korisnik otvara aplikaciju sa zapamćenim podacima (`LocalFirstSessions`) | ekran prijave bez mreže: korisnik ne bi video ni svoje zahteve |

### Operacija bez mreže

| Pitanje | Odluka | Odbačeno i zašto |
| --- | --- | --- |
| Koja operacija radi bez mreže | **povlačenje zahteva na čekanju**: odmah se vidi na telefonu, uz oznaku „Čeka slanje“, i ulazi u red | — |
| Koja ne sme | **novi zahtev**: server proverava najviše dva aktivna zahteva i da li je životinja još slobodna, a ona za to vreme može biti rezervisana; **odobravanje i odbijanje**: odlučuju trku između zahteva | novi zahtev iz reda: udomitelj bi mislio da je poslao zahtev za životinju koja je možda već rezervisana |
| Čije vreme važi | redosled dolaska na server; vreme sa telefona služi samo za prikaz | vreme sa telefona: povlačenje napravljeno pre odobravanja bi moralo da poništi već odobren zahtev, rezervaciju životinje i automatski odbijene tuđe zahteve |
| Kada red šalje | odmah posle izmene, pri pokretanju aplikacije, pri osvežavanju (povlačenje nadole), na svakih 30 s dok je aplikacija otvorena i pri povratku u aplikaciju | samo na dugme: slanje mora da počne bez akcije korisnika; paket `connectivity_plus`: kaže da postoji Wi-Fi, a ne da je server dostupan |
| Kako server zna da je operacija ponovljena | svaka operacija pri upisu u red dobija ključ (UUID v4), u istoj transakciji sa izmenom na telefonu; šalje se u zaglavlju `Idempotency-Key` pri svakom pokušaju | ključ pri slanju: ako odgovor ne stigne, sledeći pokušaj bi imao drugi ključ i server bi ga izvršio ponovo |
| Šta server radi sa ključem | ključ važi za jednog korisnika; isti ključ i isti zahtev vraćaju sačuvan odgovor, sa `Idempotent-Replayed: true`; isti ključ za drugi zahtev je `422 idempotency-key-reused`; ključ čiji zahtev još traje je `409 idempotency-key-in-use`; odgovor `5xx` se ne pamti | pamćenje samo stanja zahteva: drugi pokušaj ne bi dobio isti odgovor kao prvi |
| Koliko server pamti ključ | 24 sata; zahtev koji je počeo pre više od 60 s, a nije završen, smatra se napuštenim i sme da se izvrši ponovo | zauvek: tabela raste bez kraja, a posle 24 h ponovljeno povlačenje svejedno ne pravi novu izmenu, jer je ista namera (vidi sukob) |

### Pravilo ponavljanja

| Odgovor servera | Šta red radi |
| --- | --- |
| `200` | operacija izlazi iz reda; telefon upisuje stanje iz odgovora |
| `200` sa `Idempotent-Replayed: true` | isto, ali još jednom čita zahtev sa servera, jer sačuvan odgovor može biti star |
| nema veze, isteklo vreme (10 s), `5xx`, `409 idempotency-key-in-use` | operacija ostaje u redu; slanje staje i kreće ponovo pri sledećem okidaču |
| `401 session-expired` | operacija ostaje i šalje se kada se isti korisnik ponovo prijavi |
| `409 withdraw-not-allowed`, druga domenska greška, `422 idempotency-key-reused` | operacija je **odbijena**: više se ne šalje, telefon uzima stanje sa servera, a korisnik vidi poruku |

Operacije se šalju jedna po jedna, redom kojim su napravljene, i samo za korisnika koji ih je napravio. Red ne odustaje posle određenog broja pokušaja: povlačenje čeka koliko god treba, jer se ne briše tiho.

### Sukob

| Pitanje | Odluka | Odbačeno i zašto |
| --- | --- | --- |
| Pravilo | **prva izmena koja stigne na server važi**. Udomitelj bez mreže povuče zahtev, a koordinator u međuvremenu odobri taj zahtev (ili drugi zahtev za istu životinju, pa je ovaj automatski odbijen). Kada se veza vrati, server odbija povlačenje sa `409 withdraw-not-allowed` | poslednja izmena važi: povlačenje bi poništilo rezervaciju i već odbijene tuđe zahteve; da korisnik bira: udomitelj ne sme da poništi odluku osoblja |
| Ista namera | povlačenje već povučenog zahteva (sa drugog telefona istog udomitelja, ili posle isteka ključa) je uspeh, bez nove izmene | sukob: udomitelj bi dobio poruku o grešci za nešto što je i hteo |
| Šta je sukob | povlačenje zahteva koji je u međuvremenu odobren ili odbijen | povlačenje odbijenog kao ista namera: udomitelj mora da sazna da je osoblje odlučilo |
| Gde korisnik vidi odbijanje | traka na vrhu ekrana Moji zahtevi i na detalju zahteva; ostaje i posle gašenja aplikacije, dok korisnik ne pritisne „U redu“; uz to obaveštenje na telefonu, kada je dozvola data | samo SnackBar: nestaje i ne vidi se ako korisnik nije na tom ekranu |
| Šta korisnik može dalje | poruka kaže šta se desilo i šta da radi: „Zahtev za udomljavanje (Maza) je u međuvremenu odobren, pa povlačenje nije prihvaćeno. Ako ne želite udomljavanje, javite se utočištu.“; stanje zahteva na telefonu se vraća na stanje sa servera | — |

Pravilo je provereno serverskim testovima u `apps/server/test/conflict_test.dart` (odobreno pa povučeno, povlačenje sa dva telefona, povlačenje i odobravanje u isto vreme) i `idempotency_test.dart` (isti ključ dvaput, ključ za drugi zahtev, ključ u toku i napušten ključ).

### Greške i odjava

| Pitanje | Odluka | Odbačeno i zašto |
| --- | --- | --- |
| Koje greške korisnik vidi | nema veze sa serverom (lampica sa vremenom poslednjih podataka), odbijena izmena sa razlogom, istekla prijava | svaki neuspeo pokušaj slanja: korisnik tu ništa ne može da uradi |
| Šta red rešava sam | nema veze, isteklo vreme, `5xx` i `idempotency-key-in-use`: operacija ostaje i šalje se ponovo | — |
| Beskrajno učitavanje | svaki poziv servera ima rok od 10 s; posle toga ekran pokazuje grešku i dugme „Pokušaj ponovo“, a ekrani zahteva ostaju na poslednjim podacima | čekanje bez roka |
| Odjava sa neposlatim povlačenjima | povlačenja **čekaju** svog korisnika i šalju se kada se ponovo prijavi; pre odjave dijalog kaže koliko ih čeka i da prijava traži vezu sa serverom | slanje pre odjave: bez mreže ne može; brisanje: korisnik bi tiho izgubio povlačenje |
| Istekla prijava | ekran prijave kaže koliko povlačenja čeka da se korisnik ponovo prijavi | tiho brisanje reda |

### Plugin: obaveštenje na telefonu

Paket `plugins/device_notifications` prikazuje lokalno obaveštenje kada server odbije povlačenje iz reda, na primer „Povlačenje nije prihvaćeno“. Udomitelj tako sazna ishod i kada nije na ekranu Moji zahtevi.

- **Zašto ova mogućnost.** Pomaže pravilu sukoba, jer korisnik vidi odbijanje i van aplikacije. Na Androidu 13 i novijem traži dozvolu `POST_NOTIFICATIONS`, pa se vidi i slučaj kada korisnik dozvolu odbije.
- **Odbačeno.** Deljenje profila životinje: jednostavnije, ali ne traži dozvolu i ne pomaže kod sukoba. Kamera: mnogo više nativnog koda, a udomitelju ne treba. Gotov paket `flutter_local_notifications`: nativni kôd smo napisale same.
- **Veza Dart–Kotlin.** Definisana je na jednom mestu, u Pigeon fajlu `plugins/device_notifications/pigeons/notifications_api.dart` (`requestPermission`, `show`). Generisani kôd (`notifications_api.g.dart`, `NotificationsApi.g.kt`) je u git-u.
- **Nativni kôd.** `plugins/device_notifications/android/src/main/kotlin/rs/raf/rma/device_notifications/DeviceNotificationsPlugin.kt`: traženje dozvole, kanal „Zahtevi za udomljavanje“ i obaveštenje čiji dodir otvara aplikaciju.
- **Aplikacija ne zna za plugin.** Koristi port `DeviceAlerts` iz `use_cases` (use case-ovi `AnnounceRejection` i `AskForAlerts`). Adapter `apps/mobile/lib/data/plugin_device_alerts.dart` prevodi odgovore plugina, a tekst obaveštenja je isti kao na traci odbijenih izmena.
- **Ostale platforme.** Windows, iOS, macOS, Linux i web dobijaju `UnavailableNotifications`, koji uvek kaže da obaveštenja nisu dostupna. Aplikacija na njima radi normalno, a odbijanje se vidi na traci.
- **Stanje za korisnika.** Ekran „Obaveštenja“ (zvono na ekranu Moji zahtevi) kaže da su obaveštenja uključena, isključena (uz uputstvo da ih uključi u podešavanjima telefona) ili da nisu dostupna na ovom uređaju.

## Kako proveriti rad bez mreže

Server i baza moraju biti pokrenuti (`docker compose up -d`), a mobilna aplikacija na Android emulatoru (`flutter run` u `apps/mobile`).

**Rad bez mreže i slanje jednom**

1. Prijavite se kao `udomitelj1` i otvorite Moji zahtevi.
2. Isključite mrežu: avionski režim na emulatoru, ili `docker compose stop server`. Lampica pokazuje „Nema veze sa serverom“ i vreme poslednjih podataka, a zahtevi su i dalje tu.
3. Povucite zahtev za Lunu. Odmah se vidi kao povučen, uz oznaku „Čeka slanje“.
4. Ugasite aplikaciju i pokrenite je ponovo, i dalje bez mreže. Zahtev je povučen i čeka slanje.
5. Vratite mrežu (`docker compose start server`) i povucite listu nadole. Oznaka „Čeka slanje“ nestaje, a u backoffice-u je zahtev povučen jednom.

**Sukob**

1. Kao `udomitelj1` dozvolite obaveštenja (zvono na ekranu Moji zahtevi).
2. Zaustavite server (`docker compose stop server`), povucite zahtev za Mrvicu i ugasite aplikaciju na telefonu, da ne pošalje povlačenje čim se server vrati.
3. Pokrenite server (`docker compose start server`) i kao `koordinator1` u backoffice-u odobrite taj zahtev.
4. Pokrenite aplikaciju na telefonu. Stiže obaveštenje, a na vrhu ekrana je traka sa porukom da je zahtev u međuvremenu odobren. Zahtev je odobren i na telefonu i u backoffice-u.

Početno stanje za ponovnu proveru vraćaju `docker compose down -v` i `docker compose up -d`.

**Isti ključ dvaput**

Udomitelj `udomitelj2` povlači svoj zahtev dvaput, sa istim ključem. Lozinka je `DEMO_PASSWORD` iz `.env`; u primeru je podrazumevana vrednost iz `.env.example`.

```powershell
$login = @{ username = 'udomitelj2'; password = 'utociste-demo' } | ConvertTo-Json
$token = (Invoke-RestMethod -Method Post -Uri http://localhost:8080/api/v1/sessions -ContentType 'application/json' -Body $login).token
curl.exe -i -X POST -H "Authorization: Bearer $token" -H "Idempotency-Key: demo-1" http://localhost:8080/api/v1/adoption-requests/00000000-0000-4000-8000-000000000001/withdrawal
curl.exe -i -X POST -H "Authorization: Bearer $token" -H "Idempotency-Key: demo-1" http://localhost:8080/api/v1/adoption-requests/00000000-0000-4000-8000-000000000001/withdrawal
```

Oba odgovora su `200` sa istim telom, a drugi ima zaglavlje `Idempotent-Replayed: true`. U bazi je jedan ključ:

```powershell
docker compose exec db psql -U utociste -d utociste -c "SELECT user_id, key, status FROM idempotency_keys;"
```