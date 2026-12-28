import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'postavke_provider.dart';

/// Svi tekstovi aplikacije na dva jezika. Ključ je isti, a tekst zavisi od jezika.
/// Ako tekst za neki jezik ne postoji, koristi se bosanski, a ako ni njega nema, sam ključ.
class Prevodi {
  Prevodi._();

  static String dohvati(LunaJezik jezik, String kljuc) {
    return _tekstovi[jezik.kod]?[kljuc] ?? _tekstovi['bs']?[kljuc] ?? kljuc;
  }

  static const Map<String, Map<String, String>> _tekstovi = {
    'bs': {
      // Opšte
      'postavke': 'Postavke',
      'o_aplikaciji': 'O aplikaciji',
      'email': 'Email',
      'lozinka': 'Lozinka',
      'ime': 'Ime',

      // Dobrodošlica i uvod
      'dobrodoslica_podnaslov': 'Tvoj ciklus, tvoj ritam',
      'zapocni': 'Započni',
      'vec_imam_racun': 'Već imam račun',
      'preskoci': 'Preskoči',
      'dalje': 'Dalje',
      'pocni': 'Počni',
      'slajd1_naslov': 'Prati svoj ciklus',
      'slajd1_opis':
          'Bilježi početak i kraj menstruacije i saznaj kada možeš očekivati sljedeću.',
      'slajd2_naslov': 'Razumij svoje tijelo',
      'slajd2_opis': 'Svakodnevno unosi simptome, raspoloženje, energiju i san.',
      'slajd3_naslov': 'Plodni dani i ovulacija',
      'slajd3_opis':
          'Procjena plodnog perioda na osnovu historije tvojih ciklusa.',
      'slajd4_naslov': 'Podsjetnici i izvještaji',
      'slajd4_opis': 'Obavijesti koje ne zaboravljaju i PDF izvještaj za ginekologa.',

      // Prijava i registracija
      'prijava': 'Prijava',
      'prijava_naslov': 'Dobro došla nazad',
      'prijavi_se': 'Prijavi se',
      'nemas_racun': 'Nemaš račun? Registruj se',
      'registracija': 'Registracija',
      'registracija_naslov': 'Napravi račun',
      'potvrdi_lozinku': 'Potvrdi lozinku',
      'registruj_se': 'Registruj se',
      'vec_imas_racun': 'Već imaš račun? Prijavi se',
      'lozinke_ne_poklapaju': 'Lozinke se ne poklapaju.',

      // Početna
      'zdravo': 'Zdravo',
      'odjavi_se': 'Odjavi se',

      // Postavke
      'jezik': 'Jezik',
      'pristupacnost': 'Pristupačnost',
      'velicina_teksta': 'Veličina teksta',
      'font_mali': 'Mali',
      'font_normalan': 'Normalan',
      'font_veliki': 'Veliki',
      'font_najveci': 'Najveći',
      'visoki_kontrast': 'Visoki kontrast',
      'visoki_kontrast_opis':
          'Jače boje teksta i dugmadi radi bolje čitljivosti',
      'izgled_tema': 'Izgled i tema',

      // Dashboard
      'dash_prazno_naslov': 'Dobrodošla u Lunu',
      'dash_prazno_opis':
          'Zabilježi početak posljednje menstruacije u kalendaru da bismo mogli procijeniti tvoj ciklus.',
      'dash_unesi': 'Otvori kalendar',
      'dash_faza': 'Trenutna faza',
      'dash_dan_ciklusa': 'Dan ciklusa',
      'dash_dana_do': 'Dana do sljedeće menstruacije',
      'dash_danas': 'Menstruacija se očekuje danas',
      'dash_kasni': 'Dana od procijenjenog početka menstruacije',
      'dash_plodni_prozor': 'Plodni prozor',
      'dash_plodni_sada': 'Danas si u plodnom prozoru',
      'dash_plodni_uskoro': 'Plodni prozor tek dolazi',
      'dash_plodni_proslo': 'Plodni prozor je prošao',
      'dash_ovulacija': 'Procijenjena ovulacija',
      'dash_procjena':
          'Ovo su procjene na osnovu tvojih unosa. Ne koristi ih kao jedinu metodu kontracepcije.',
      'dash_kalendar': 'Kalendar',
      'dash_obavijesti': 'Obavijesti',
      'dash_profil': 'Profil',
      'faza_menstrualna': 'Menstrualna',
      'faza_folikularna': 'Folikularna',
      'faza_ovulacija': 'Ovulacija',
      'faza_lutealna': 'Lutealna',

      // Analitika
      'an_naslov': 'Analitika',
      'an_prosjek': 'Prosječna dužina ciklusa',
      'an_najkraci': 'Najkraći ciklus',
      'an_najduzi': 'Najduži ciklus',
      'an_trajanje': 'Prosječno trajanje menstruacije',
      'an_dana': 'dana',
      'an_regularnost': 'Pravilnost ciklusa',
      'an_regularan': 'Ciklusi su prilično redovni',
      'an_regularan_opis': 'Dužine tvojih ciklusa se malo razlikuju.',
      'an_nepravilan': 'Primijećena su odstupanja',
      'an_nepravilan_opis':
          'Dužine ciklusa se značajno razlikuju ili su izvan uobičajenog raspona (21-35 dana). Ako te brine, razgovaraj s ginekologom.',
      'an_graf': 'Dužina ciklusa (dani)',
      'an_prazno':
          'Za analizu su potrebna bar dva zabilježena početka menstruacije. Unesi ih u kalendaru.',
      'an_procjena':
          'Ovo su statistike tvojih unosa i nisu medicinska dijagnoza.',

      // PDF izvještaj
      'iz_naslov': 'PDF izvještaj',
      'iz_opis':
          'Izvještaj sadrži sažetak tvojih ciklusa, procjenu sljedeće menstruacije i historiju ciklusa. Možeš ga pokazati ginekologu.',
      'iz_jezik': 'Izvještaj je uvijek na bosanskom jeziku.',
      'iz_pregled': 'Pregled i štampa',
      'iz_podijeli': 'Podijeli ili sačuvaj',
      'iz_prazno': 'Za izvještaj je potreban bar jedan zabilježen ciklus.',
      'iz_greska': 'Izvještaj nije moguće napraviti. Pokušaj ponovo.',

      // Članci
      'cl_naslov': 'Savjeti i članci',
      'cl_sve': 'Sve',
      'cl_prazno': 'Nema članaka za odabranu fazu.',
      'cl_min': 'min čitanja',
      'cl_offline': 'Nema veze sa serverom. Prikazani su sačuvani članci.',

      // Obavijesti (ob_)
      'ob_naslov': 'Obavijesti i podsjetnici',
      'ob_moji_podsjetnici': 'Moji podsjetnici',
      'ob_moji_podsjetnici_opis': 'Terapija, kontracepcija i pregledi',
      'ob_sekcija_ciklus': 'Podsjetnici za ciklus',
      'ob_pocetak_menstruacije': 'Početak menstruacije',
      'ob_dana_prije_opis': 'Obavijesti me {dani} dana prije očekivanog početka',
      'ob_koliko_dana_unaprijed': 'Koliko dana unaprijed:',
      'ob_1_dan': '1 dan',
      'ob_n_dana': '{dani} dana',
      'ob_plodni_dani': 'Plodni dani',
      'ob_plodni_dani_opis': 'Obavijest na početku plodnog prozora',
      'ob_dan_ovulacije': 'Dan ovulacije',
      'ob_dan_ovulacije_opis': 'Podsjetnik na procijenjeni dan ovulacije',
      'ob_sekcija_dnevno': 'Dnevno praćenje',
      'ob_dnevni_simptomi': 'Podsjetnik za unos simptoma',
      'ob_dnevni_simptomi_opis':
          'Dnevni podsjetnik za bilježenje raspoloženja i simptoma',
      'ob_vrijeme_podsjetnika': 'Vrijeme podsjetnika',
      'ob_vrijeme_podsjetnika_opis': 'Važi za sve dnevne obavijesti',
      'ob_sati_label': 'Sati (0–23)',
      'ob_minute_label': 'Minute (0–59)',
      'ob_otkazi': 'Otkaži',
      'ob_spremi': 'Spremi',
      'ob_probna_dugme': 'Pošalji probnu obavijest',
      'ob_probna_poruka': 'Probna obavijest stiže za 10 sekundi.',

      // Podsjetnici (pod_)
      'pod_naslov': 'Podsjetnici',
      'pod_prazno':
          'Nemaš još nijedan podsjetnik.\nDodaj terapiju, kontracepciju ili pregled.',
      'pod_dodaj': 'Dodaj',
      'pod_novi': 'Novi podsjetnik',
      'pod_tip_label': 'Tip podsjetnika',
      'pod_tip_terapija': 'Terapija',
      'pod_tip_kontracepcija': 'Kontracepcija',
      'pod_tip_pregled': 'Ginekološki pregled',
      'pod_naslov_label': 'Naslov',
      'pod_naslov_hint': 'npr. Vitamin D, Tableta, Redovni pregled',
      'pod_ponavljanje_label': 'Ponavljanje',
      'pod_pon_nema': 'Nema',
      'pod_pon_dnevno': 'Dnevno',
      'pod_pon_sedmicno': 'Sedmično',
      'pod_pon_mjesecno': 'Mjesečno',
      'pod_odaberi_vrijeme': 'Odaberi vrijeme',
      'pod_spremi_podsjetnik': 'Spremi podsjetnik',
      'pod_u': 'u',

      // Profil (prof_)
      'prof_naslov': 'Moj profil',
      'prof_licni_podaci': 'Lični podaci',
      'prof_ime_label': 'Ime i prezime',
      'prof_ime_greska': 'Unesi ime',
      'prof_email_label': 'Email adresa',
      'prof_email_greska': 'Unesi ispravan email',
      'prof_parametri': 'Parametri ciklusa',
      'prof_duzina_ciklusa': 'Prosječna dužina ciklusa',
      'prof_trajanje_menstruacije': 'Trajanje menstruacije',
      'prof_dana': 'dana',
      'prof_sacuvaj': 'Sačuvaj izmjene',
      'prof_sacuvano': 'Podaci profila su uspješno sačuvani.',

      // Tema i palete (tema_, paleta_)
      'tema_naslov': 'Izgled i tema',
      'tema_rezim': 'Režim prikaza',
      'tema_tamna': 'Tamna tema',
      'tema_tamna_opis': 'Uključena tamna pozadina',
      'tema_svijetla_opis': 'Uključena svijetla pozadina',
      'tema_paleta': 'Paleta boja',
      'paleta_ruza': 'Ruža',
      'paleta_lavanda': 'Lavanda',
      'paleta_menta': 'Menta',

      // Kalendar (kal_)
      'kal_naslov': 'Kalendar',
      'kal_mjesec': 'Mjesec',
      'kal_menstruacija': 'Menstruacija',
      'kal_predvidjena': 'Predviđena menstruacija',
      'kal_plodni_dani': 'Plodni dani',
      'kal_ovulacija': 'Ovulacija',
      'kal_trenutna_faza': 'Trenutna faza',
      'kal_nema_podataka': 'nema dovoljno podataka',
      'kal_sljedeca_nema': 'Sljedeća menstruacija: nema dovoljno podataka',
      'kal_sljedeca_procjena': 'Sljedeća menstruacija (procjena)',
      'kal_plodni_nema': 'Plodni prozor: nema dovoljno podataka',
      'kal_plodni_procjena': 'Plodni prozor (procjena)',
      'kal_ovulacija_procjena': 'Ovulacija (procjena)',
      'kal_napomena':
          'Ovo je samo procjena na osnovu tvojih prethodnih ciklusa. Stvarna ovulacija može biti drugačija, pa se ne smije koristiti kao kontracepcija ni kao medicinska dijagnoza.',
      'kal_odabrani_dan': 'Odabrani dan',
      'kal_kraj_menstruacije': 'Kraj menstruacije',
      'kal_pocetak_menstruacije': 'Početak menstruacije',
      'kal_unos_simptoma': 'Unos simptoma',
      'kal_historija_simptoma': 'Historija simptoma',
      'kal_historija_ciklusa': 'Historija ciklusa',
      'kal_nema_ciklusa': 'Još nema zabilježenih ciklusa.',
      'kal_u_toku': 'u toku',
      'kal_dana': 'dana',
      'kal_obrisi': 'Obriši',
      'kal_brisanje_naslov': 'Brisanje ciklusa',
      'kal_brisanje_opis': 'Da li sigurno želiš obrisati ovaj ciklus?',
      'kal_odustani': 'Odustani',

      // Simptomi (simp_)
      'simp_naslov': 'Unos simptoma',
      'simp_spremljeno': 'Unos je spremljen.',
      'simp_uredujes': 'Uređuješ postojeći unos.',
      'simp_kako_se_osjecas': 'Kako se osjećaš',
      'simp_bol': 'Bol',
      'simp_grcevi': 'Grčevi',
      'simp_pms': 'PMS',
      'simp_energija': 'Energija',
      'simp_san': 'San',
      'simp_raspolozenje': 'Raspoloženje',
      'simp_biljeska': 'Bilješka',
      'simp_biljeska_hint': 'Npr. glavobolja, umor, žudnja za slatkim...',
      'simp_spremi': 'Spremi',

      // Historija simptoma (hist_)
      'hist_naslov': 'Historija simptoma',
      'hist_brisanje_naslov': 'Brisanje unosa',
      'hist_brisanje_opis': 'Da li sigurno želiš obrisati ovaj unos?',
      'hist_odustani': 'Odustani',
      'hist_obrisi': 'Obriši',
      'hist_prethodni_mjesec': 'Prethodni mjesec',
      'hist_sljedeci_mjesec': 'Sljedeći mjesec',
      'hist_prazno': 'Nema unosa za ovaj mjesec.',
            // Dashboard: simptomi i savjet dana
      'dash_simptomi_naslov': 'Kako se osjećaš danas?',
      'dash_simptomi_prazno': 'Unesi simptome i raspoloženje',
      'dash_simptomi_spremljeno': 'Današnji unos je spremljen',
      'dash_savjet_naslov': 'Savjet dana',
            // O aplikaciji
      'ab_verzija': 'Verzija',
      'ab_o_luni': 'O Luni',
      'ab_opis':
          'Luna ti pomaže da pratiš menstrualni ciklus, simptome i raspoloženje, da procijeniš plodne dane i ovulaciju, te da dobiješ podsjetnike, pregled statistike i izvještaj za ginekologa.',
      'ab_tim': 'Tim',
      'ab_predmet': 'Razvoj mobilnih aplikacija, UNZE, PTF, 2026/2027',
      'ab_napomena':
          'Luna ne zamjenjuje savjet ljekara. Predviđanja menstruacije, ovulacije i plodnih dana su samo procjene na osnovu tvojih unosa i ne smiju se koristiti kao jedina metoda kontracepcije ili dijagnostike. Za zdravstvene probleme obrati se ginekologu.',

    },


    'en': {
      // General
      'postavke': 'Settings',
      'o_aplikaciji': 'About',
      'email': 'Email',
      'lozinka': 'Password',
      'ime': 'Name',

      // Welcome and intro
      'dobrodoslica_podnaslov': 'Your cycle, your rhythm',
      'zapocni': 'Get started',
      'vec_imam_racun': 'I already have an account',
      'preskoci': 'Skip',
      'dalje': 'Next',
      'pocni': 'Start',
      'slajd1_naslov': 'Track your cycle',
      'slajd1_opis':
          'Log the start and end of your period and find out when to expect the next one.',
      'slajd2_naslov': 'Understand your body',
      'slajd2_opis': 'Log symptoms, mood, energy and sleep every day.',
      'slajd3_naslov': 'Fertile days and ovulation',
      'slajd3_opis':
          'Estimate your fertile window based on your cycle history.',
      'slajd4_naslov': 'Reminders and reports',
      'slajd4_opis':
          'Notifications that never forget and a PDF report for your gynecologist.',

      // Sign in and sign up
      'prijava': 'Sign in',
      'prijava_naslov': 'Welcome back',
      'prijavi_se': 'Sign in',
      'nemas_racun': "Don't have an account? Sign up",
      'registracija': 'Sign up',
      'registracija_naslov': 'Create an account',
      'potvrdi_lozinku': 'Confirm password',
      'registruj_se': 'Sign up',
      'vec_imas_racun': 'Already have an account? Sign in',
      'lozinke_ne_poklapaju': 'Passwords do not match.',

      // Home
      'zdravo': 'Hello',
      'odjavi_se': 'Sign out',

      // Settings
      'jezik': 'Language',
      'pristupacnost': 'Accessibility',
      'velicina_teksta': 'Text size',
      'font_mali': 'Small',
      'font_normalan': 'Normal',
      'font_veliki': 'Large',
      'font_najveci': 'Largest',
      'visoki_kontrast': 'High contrast',
      'visoki_kontrast_opis':
          'Stronger text and button colors for better readability',
      'izgled_tema': 'Appearance and theme',

      // Dashboard
      'dash_prazno_naslov': 'Welcome to Luna',
      'dash_prazno_opis':
          'Log the start of your last period in the calendar so we can estimate your cycle.',
      'dash_unesi': 'Open calendar',
      'dash_faza': 'Current phase',
      'dash_dan_ciklusa': 'Cycle day',
      'dash_dana_do': 'Days until your next period',
      'dash_danas': 'Your period is expected today',
      'dash_kasni': 'Days since your estimated period start',
      'dash_plodni_prozor': 'Fertile window',
      'dash_plodni_sada': 'You are in your fertile window today',
      'dash_plodni_uskoro': 'Your fertile window is coming up',
      'dash_plodni_proslo': 'Your fertile window has passed',
      'dash_ovulacija': 'Estimated ovulation',
      'dash_procjena':
          'These are estimates based on your entries. Do not rely on them as your only method of contraception.',
      'dash_kalendar': 'Calendar',
      'dash_obavijesti': 'Notifications',
      'dash_profil': 'Profile',
      'faza_menstrualna': 'Menstrual',
      'faza_folikularna': 'Follicular',
      'faza_ovulacija': 'Ovulation',
      'faza_lutealna': 'Luteal',

      // Analytics
      'an_naslov': 'Analytics',
      'an_prosjek': 'Average cycle length',
      'an_najkraci': 'Shortest cycle',
      'an_najduzi': 'Longest cycle',
      'an_trajanje': 'Average period length',
      'an_dana': 'days',
      'an_regularnost': 'Cycle regularity',
      'an_regularan': 'Your cycles are fairly regular',
      'an_regularan_opis': 'The length of your cycles varies only a little.',
      'an_nepravilan': 'Irregularities noticed',
      'an_nepravilan_opis':
          'Your cycle lengths differ a lot or fall outside the usual range (21-35 days). If you are concerned, talk to your gynecologist.',
      'an_graf': 'Cycle length (days)',
      'an_prazno':
          'At least two logged period starts are needed for analysis. Add them in the calendar.',
      'an_procjena':
          'These are statistics of your entries and not a medical diagnosis.',

      // PDF report
      'iz_naslov': 'PDF report',
      'iz_opis':
          'The report contains a summary of your cycles, an estimate of your next period and your cycle history. You can show it to your gynecologist.',
      'iz_jezik': 'The report is always in Bosnian.',
      'iz_pregled': 'Preview and print',
      'iz_podijeli': 'Share or save',
      'iz_prazno': 'At least one logged cycle is needed for the report.',
      'iz_greska': 'The report could not be created. Please try again.',

      // Articles
      'cl_naslov': 'Tips and articles',
      'cl_sve': 'All',
      'cl_prazno': 'No articles for the selected phase.',
      'cl_min': 'min read',
      'cl_offline': 'No connection to the server. Showing saved articles.',

      // Notifications (ob_)
      'ob_naslov': 'Notifications and reminders',
      'ob_moji_podsjetnici': 'My reminders',
      'ob_moji_podsjetnici_opis': 'Medication, contraception and check-ups',
      'ob_sekcija_ciklus': 'Cycle reminders',
      'ob_pocetak_menstruacije': 'Period start',
      'ob_dana_prije_opis': 'Notify me {dani} days before expected start',
      'ob_koliko_dana_unaprijed': 'How many days in advance:',
      'ob_1_dan': '1 day',
      'ob_n_dana': '{dani} days',
      'ob_plodni_dani': 'Fertile days',
      'ob_plodni_dani_opis': 'Notification at the start of your fertile window',
      'ob_dan_ovulacije': 'Ovulation day',
      'ob_dan_ovulacije_opis': 'Reminder on your estimated ovulation day',
      'ob_sekcija_dnevno': 'Daily tracking',
      'ob_dnevni_simptomi': 'Symptom logging reminder',
      'ob_dnevni_simptomi_opis':
          'Daily reminder to log your mood and symptoms',
      'ob_vrijeme_podsjetnika': 'Reminder time',
      'ob_vrijeme_podsjetnika_opis': 'Applies to all daily notifications',
      'ob_sati_label': 'Hours (0–23)',
      'ob_minute_label': 'Minutes (0–59)',
      'ob_otkazi': 'Cancel',
      'ob_spremi': 'Save',
      'ob_probna_dugme': 'Send test notification',
      'ob_probna_poruka': 'Test notification will arrive in 10 seconds.',

      // Reminders (pod_)
      'pod_naslov': 'Reminders',
      'pod_prazno':
          'You have no reminders yet.\nAdd medication, contraception or a check-up.',
      'pod_dodaj': 'Add',
      'pod_novi': 'New reminder',
      'pod_tip_label': 'Reminder type',
      'pod_tip_terapija': 'Medication',
      'pod_tip_kontracepcija': 'Contraception',
      'pod_tip_pregled': 'Gynecologist check-up',
      'pod_naslov_label': 'Title',
      'pod_naslov_hint': 'e.g. Vitamin D, Pill, Routine check-up',
      'pod_ponavljanje_label': 'Repeat',
      'pod_pon_nema': 'None',
      'pod_pon_dnevno': 'Daily',
      'pod_pon_sedmicno': 'Weekly',
      'pod_pon_mjesecno': 'Monthly',
      'pod_odaberi_vrijeme': 'Select time',
      'pod_spremi_podsjetnik': 'Save reminder',
      'pod_u': 'at',

      // Profile (prof_)
      'prof_naslov': 'My profile',
      'prof_licni_podaci': 'Personal information',
      'prof_ime_label': 'Full name',
      'prof_ime_greska': 'Enter your name',
      'prof_email_label': 'Email address',
      'prof_email_greska': 'Enter a valid email',
      'prof_parametri': 'Cycle parameters',
      'prof_duzina_ciklusa': 'Average cycle length',
      'prof_trajanje_menstruacije': 'Period length',
      'prof_dana': 'days',
      'prof_sacuvaj': 'Save changes',
      'prof_sacuvano': 'Profile details saved successfully.',

      // Theme and palettes (tema_, paleta_)
      'tema_naslov': 'Appearance and theme',
      'tema_rezim': 'Display mode',
      'tema_tamna': 'Dark theme',
      'tema_tamna_opis': 'Dark background enabled',
      'tema_svijetla_opis': 'Light background enabled',
      'tema_paleta': 'Color palette',
      'paleta_ruza': 'Rose',
      'paleta_lavanda': 'Lavender',
      'paleta_menta': 'Mint',

      // Calendar (kal_)
      'kal_naslov': 'Calendar',
      'kal_mjesec': 'Month',
      'kal_menstruacija': 'Period',
      'kal_predvidjena': 'Predicted period',
      'kal_plodni_dani': 'Fertile days',
      'kal_ovulacija': 'Ovulation',
      'kal_trenutna_faza': 'Current phase',
      'kal_nema_podataka': 'not enough data',
      'kal_sljedeca_nema': 'Next period: not enough data',
      'kal_sljedeca_procjena': 'Next period (estimate)',
      'kal_plodni_nema': 'Fertile window: not enough data',
      'kal_plodni_procjena': 'Fertile window (estimate)',
      'kal_ovulacija_procjena': 'Ovulation (estimate)',
      'kal_napomena':
          'This is only an estimate based on your previous cycles. Actual ovulation may differ, so it must not be used as contraception or as a medical diagnosis.',
      'kal_odabrani_dan': 'Selected day',
      'kal_kraj_menstruacije': 'End period',
      'kal_pocetak_menstruacije': 'Start period',
      'kal_unos_simptoma': 'Log symptoms',
      'kal_historija_simptoma': 'Symptom history',
      'kal_historija_ciklusa': 'Cycle history',
      'kal_nema_ciklusa': 'No cycles logged yet.',
      'kal_u_toku': 'ongoing',
      'kal_dana': 'days',
      'kal_obrisi': 'Delete',
      'kal_brisanje_naslov': 'Delete cycle',
      'kal_brisanje_opis': 'Are you sure you want to delete this cycle?',
      'kal_odustani': 'Cancel',

      // Symptoms (simp_)
      'simp_naslov': 'Log symptoms',
      'simp_spremljeno': 'Entry saved.',
      'simp_uredujes': 'You are editing an existing entry.',
      'simp_kako_se_osjecas': 'How are you feeling',
      'simp_bol': 'Pain',
      'simp_grcevi': 'Cramps',
      'simp_pms': 'PMS',
      'simp_energija': 'Energy',
      'simp_san': 'Sleep',
      'simp_raspolozenje': 'Mood',
      'simp_biljeska': 'Note',
      'simp_biljeska_hint': 'E.g. headache, fatigue, sweet cravings...',
      'simp_spremi': 'Save',

      // Symptom history (hist_)
      'hist_naslov': 'Symptom history',
      'hist_brisanje_naslov': 'Delete entry',
      'hist_brisanje_opis': 'Are you sure you want to delete this entry?',
      'hist_odustani': 'Cancel',
      'hist_obrisi': 'Delete',
      'hist_prethodni_mjesec': 'Previous month',
      'hist_sljedeci_mjesec': 'Next month',
      'hist_prazno': 'No entries for this month.',
            // Dashboard: symptoms and tip of the day
      'dash_simptomi_naslov': 'How do you feel today?',
      'dash_simptomi_prazno': 'Log your symptoms and mood',
      'dash_simptomi_spremljeno': "Today's entry is saved",
      'dash_savjet_naslov': 'Tip of the day',
            // About
      'ab_verzija': 'Version',
      'ab_o_luni': 'About Luna',
      'ab_opis':
          'Luna helps you track your menstrual cycle, symptoms and mood, estimate fertile days and ovulation, and get reminders, statistics and a report for your gynecologist.',
      'ab_tim': 'Team',
      'ab_predmet': 'Mobile Application Development, UNZE, PTF, 2026/2027',
      'ab_napomena':
          'Luna does not replace medical advice. Predictions of your period, ovulation and fertile days are only estimates based on your entries and must not be used as the only method of contraception or diagnosis. For health problems, see your gynecologist.',  
      
    },
  };
}

/// Skraćenica za prevod: context.t('kljuc').
/// Koristi se samo unutar build metode, jer osvježava ekran kad se jezik promijeni.
/// Za tekst unutar validatora ili klika prvo uzmi prevod na početku build metode.
extension PrevodiKontekst on BuildContext {
  String t(String kljuc) {
    final jezik = Provider.of<PostavkeProvider>(this).jezik;
    return Prevodi.dohvati(jezik, kljuc);
  }
}