const baza = require('./baza');

const pocetniClanci = [
    {
        naslov: 'Kako ublažiti simptome PMS-a',
        naslov_en: 'How to relieve PMS symptoms',
        faza: 'lutealna',
        kategorija: 'PMS',
        kategorija_en: 'PMS',
        vrijeme_citanja: 4,
        sadrzaj:
            'Predmenstrualni sindrom (PMS) javlja se u lutealnoj fazi ciklusa. Redovna lagana fizička aktivnost, dovoljan unos vode, smanjenje soli i kofeina te kvalitetan san mogu značajno ublažiti nadutost, umor i promjene raspoloženja.',
        sadrzaj_en:
            'Premenstrual syndrome (PMS) occurs during the luteal phase of the cycle. Regular light physical activity, drinking enough water, reducing salt and caffeine, and getting quality sleep can significantly ease bloating, fatigue, and mood swings.',
    },
    {
        naslov: 'Osnove sindroma policističnih jajnika (PCOS)',
        naslov_en: 'Basics of Polycystic Ovary Syndrome (PCOS)',
        faza: 'folikularna',
        kategorija: 'PCOS',
        kategorija_en: 'PCOS',
        vrijeme_citanja: 5,
        sadrzaj:
            'PCOS je čest hormonski poremećaj koji može uzrokovati neredovne cikluse, akne ili promjene tjelesne težine. Praćenje ciklusa u aplikaciji pomaže u prepoznavanju obrazaca koje je korisno podijeliti sa ginekologom.',
        sadrzaj_en:
            'PCOS is a common hormonal condition that can cause irregular cycles, acne, or weight changes. Tracking your cycle in the app helps identify patterns that are useful to share with your gynecologist.',
    },
    {
        naslov: 'Intimna higijena tokom menstruacije',
        naslov_en: 'Intimate hygiene during your period',
        faza: 'menstrualna',
        kategorija: 'Higijena',
        kategorija_en: 'Hygiene',
        vrijeme_citanja: 3,
        sadrzaj:
            'Tokom menstruacije preporučuje se mijenjanje uložaka ili tampona svaka 4 do 6 sati, nošenje pamučnog veša i pranje toplom vodom bez agresivnih parfemiranih sapuna kako bi se očuvala prirodna ravnoteža.',
        sadrzaj_en:
            'During your period, it is recommended to change pads or tampons every 4 to 6 hours, wear cotton underwear, and wash with warm water without harsh scented soaps to maintain your natural balance.',
    },
    {
        naslov: 'Šta je endometrioza i kada se javiti ljekaru',
        naslov_en: 'What is endometriosis and when to see a doctor',
        faza: 'menstrualna',
        kategorija: 'Endometrioza',
        kategorija_en: 'Endometriosis',
        vrijeme_citanja: 5,
        sadrzaj:
            'Endometrioza je stanje u kojem tkivo slično sluznici maternice raste izvan nje. Izrazito bolne menstruacije koje ometaju svakodnevne aktivnosti nisu nešto što treba trpjeti — bilježenje jačine bola pomaže ljekaru u dijagnostici.',
        sadrzaj_en:
            'Endometriosis is a condition in which tissue similar to the lining of the uterus grows outside it. Severely painful periods that interfere with daily activities are not something you should endure — logging pain intensity helps your doctor with diagnosis.',
    },
    {
        naslov: 'Perimenopauza: promjene koje treba znati',
        naslov_en: 'Perimenopause: changes you should know about',
        faza: 'ovulacija',
        kategorija: 'Perimenopauza',
        kategorija_en: 'Perimenopause',
        vrijeme_citanja: 4,
        sadrzaj:
            'Perimenopauza je prelazni period prije menopauze tokom kojeg nivo estrogena varira. Najčešći znakovi su neredovniji ciklusi, valunzi i poremećaji sna. Kontinuirano praćenje ciklusa pomaže u boljem razumijevanju promjena.',
        sadrzaj_en:
            'Perimenopause is the transitional period before menopause during which estrogen levels fluctuate. The most common signs are irregular cycles, hot flashes, and sleep disturbances. Continuous cycle tracking helps you better understand these changes.',
    },
];

function osigurajKoloneZaEngleski() {
    const kolone = baza.prepare('PRAGMA table_info(clanci)').all().map((k) => k.name);
    if (!kolone.includes('naslov_en')) {
        baza.prepare('ALTER TABLE clanci ADD COLUMN naslov_en TEXT').run();
    }
    if (!kolone.includes('kategorija_en')) {
        baza.prepare('ALTER TABLE clanci ADD COLUMN kategorija_en TEXT').run();
    }
    if (!kolone.includes('sadrzaj_en')) {
        baza.prepare('ALTER TABLE clanci ADD COLUMN sadrzaj_en TEXT').run();
    }
}

function ubaciClanke() {
    osigurajKoloneZaEngleski();

    const { broj } = baza.prepare('SELECT COUNT(*) AS broj FROM clanci').get();
    if (broj > 0) {
        // Ako su članci već u bazi, samo dopuni engleske prevode
        const update = baza.prepare(
            `UPDATE clanci
       SET naslov_en = ?, kategorija_en = ?, sadrzaj_en = ?
       WHERE naslov = ?`
        );
        for (const clanak of pocetniClanci) {
            update.run(
                clanak.naslov_en,
                clanak.kategorija_en,
                clanak.sadrzaj_en,
                clanak.naslov
            );
        }
        return;
    }

    const insert = baza.prepare(
        `INSERT INTO clanci (naslov, naslov_en, faza, kategorija, kategorija_en, sadrzaj, sadrzaj_en, vrijeme_citanja)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`
    );

    for (const clanak of pocetniClanci) {
        insert.run(
            clanak.naslov,
            clanak.naslov_en,
            clanak.faza,
            clanak.kategorija,
            clanak.kategorija_en,
            clanak.sadrzaj,
            clanak.sadrzaj_en,
            clanak.vrijeme_citanja
        );
    }

    console.log(`Ubačeno ${pocetniClanci.length} edukativnih članaka.`);
}

module.exports = ubaciClanke;