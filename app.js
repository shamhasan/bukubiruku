// app.js · BukuBiruKu Landing Page Logic + Dynamic i18n (loads I18N & CHANGELOG_EN_MAP from i18n.js)

const MOCK_TX = [
    { titleKey: 'Warteg Sari Rasa', titleEn: 'Warteg Sari Rasa', catKey: 'mkCatFood', type: 'out', amt: '- Rp 28.000' },
    { titleKey: 'Gaji Bulanan', titleEn: 'Monthly Salary', catKey: 'mkCatSalary', type: 'in', amt: '+ Rp 2.000.000' },
    { titleKey: 'Bayar Kos', titleEn: 'Rent Payment', catKey: 'mkCatRent', type: 'out', amt: '- Rp 500.000' },
    { titleKey: 'Penjualan Produk', titleEn: 'Product Sales', catKey: 'mkCatSales', type: 'in', amt: '+ Rp 650.000' }
];

const MK_ICONS = {
    mkCatFood: '<path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2M7 2v20M21 15V2a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3v7"/>',
    mkCatSalary: '<rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="2"/>',
    mkCatRent: '<path d="M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/>',
    mkCatSales: '<path d="M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"/><circle cx="7" cy="7" r="1"/>',
    mkCatTransport: '<rect x="3" y="6" width="18" height="11" rx="2"/><circle cx="7.5" cy="17" r="1.5"/><circle cx="16.5" cy="17" r="1.5"/>',
    mkCatShop: '<path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"/><path d="M3 6h18"/><path d="M16 10a4 4 0 0 1-8 0"/>'
};

const mkSvg = k => `<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${MK_ICONS[k] || MK_ICONS.mkCatFood}</svg>`;

let currentLang = localStorage.getItem('bbk_lang') || 'en';
let currentMockFilter = 'all';
let cachedReleaseData = null;
let mkAddType = 'out', mkSelectedIdx = 0, toastTimer;

function t(key) {
    const dict = (window.I18N && window.I18N[currentLang]) || {};
    return dict[key] !== undefined ? dict[key] : key;
}

function getTxTitle(tx) {
    if (tx.customTitle) return tx.customTitle;
    return currentLang === 'en' ? (tx.titleEn || tx.titleKey) : tx.titleKey;
}

function getTxCat(tx) {
    return tx.catKey ? t(tx.catKey) : (tx.cat || '');
}

function filterMock(f, btn) {
    currentMockFilter = f || currentMockFilter;
    document.querySelectorAll('#mk-view-home .mk-tab').forEach(b => b.classList.remove('active'));
    if (btn) {
        btn.classList.add('active');
    } else {
        const idx = currentMockFilter === 'all' ? 0 : currentMockFilter === 'out' ? 1 : 2;
        const tabs = document.querySelectorAll('#mk-view-home .mk-tab');
        if (tabs[idx]) tabs[idx].classList.add('active');
    }
    const rows = MOCK_TX.filter(tx => currentMockFilter === 'all' || tx.type === currentMockFilter);
    const listEl = document.getElementById('mk-list');
    if (!listEl) return;
    listEl.innerHTML = rows.map(tx => `
        <div class="mk-tx" onclick="mkOpenDetail(${MOCK_TX.indexOf(tx)})">
            <div class="mk-tx-ico">${mkSvg(tx.catKey)}</div>
            <div class="mk-tx-info"><b>${getTxTitle(tx)}</b><small>${getTxCat(tx)}</small></div>
            <span class="${tx.type}">${tx.amt}</span>
        </div>`).join('');
}

function switchMkView(view) {
    ['home', 'cat', 'add', 'detail'].forEach(v => {
        const el = document.getElementById('mk-view-' + v);
        if (el) el.style.display = v === view ? 'flex' : 'none';
    });
    document.getElementById('mk-nav-home')?.classList.toggle('active', view === 'home');
    document.getElementById('mk-nav-cat')?.classList.toggle('active', view === 'cat');
}

function setMkAddType(type) {
    mkAddType = type;
    document.getElementById('mk-add-out')?.classList.toggle('active', type === 'out');
    document.getElementById('mk-add-in')?.classList.toggle('active', type === 'in');
}

function mkSimulateScan() {
    setMkAddType('out');
    const amtEl = document.getElementById('mk-add-amt');
    const titleEl = document.getElementById('mk-add-title');
    const catEl = document.getElementById('mk-add-cat');
    if (amtEl) amtEl.value = 45000;
    if (titleEl) titleEl.value = 'Brewok Prime Coffee';
    if (catEl) catEl.value = 'mkCatFood';
    mkToastKey('mkToastScan');
}

function mkSaveTx() {
    const amt = parseInt(document.getElementById('mk-add-amt')?.value) || 0;
    const rawTitle = (document.getElementById('mk-add-title')?.value || '').trim();
    const catKey = document.getElementById('mk-add-cat')?.value || 'mkCatFood';
    if (amt <= 0) return mkToastKey('mkToastAmtZero');
    const sign = mkAddType === 'in' ? '+ ' : '- ';
    MOCK_TX.unshift({
        customTitle: rawTitle || t('mkDefaultNewTx'),
        catKey,
        type: mkAddType,
        amt: sign + 'Rp ' + amt.toLocaleString('id-ID')
    });
    filterMock('all');
    mkToastKey('mkToastAdded');
    switchMkView('home');
}

function mkOpenDetail(idx) {
    mkSelectedIdx = idx;
    const tx = MOCK_TX[idx];
    if (!tx) return;
    const b = document.getElementById('mk-det-badge');
    if (b) {
        b.textContent = tx.type === 'in' ? t('mkTabIn') : t('mkTabOut');
        b.className = 'pct ' + tx.type;
    }
    const amtEl = document.getElementById('mk-det-amt');
    const titleEl = document.getElementById('mk-det-title');
    const catEl = document.getElementById('mk-det-cat');
    if (amtEl) amtEl.textContent = tx.amt;
    if (titleEl) titleEl.textContent = getTxTitle(tx);
    if (catEl) catEl.textContent = getTxCat(tx);
    switchMkView('detail');
}

function mkDeleteTx() {
    MOCK_TX.splice(mkSelectedIdx, 1);
    filterMock('all');
    mkToastKey('mkToastDeleted');
    switchMkView('home');
}

function mkToast(msg) {
    const toastEl = document.getElementById('mk-toast');
    if (!toastEl) return;
    toastEl.textContent = msg;
    toastEl.classList.add('show');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toastEl.classList.remove('show'), 1800);
}

function mkToastKey(key) {
    mkToast(t(key));
}

function toggleTheme() {
    const r = document.documentElement;
    const dark = r.dataset.theme === 'dark';
    r.dataset.theme = dark ? 'light' : 'dark';
    const btn = document.querySelector('.theme-toggle');
    if (btn) btn.textContent = dark ? '☀' : '☾';
}

// Scroll Reveal Animation
const io = new IntersectionObserver(entries => {
    entries.forEach(e => { if (e.isIntersecting) e.target.classList.add('in'); });
}, { threshold: 0.15 });
document.querySelectorAll('.reveal').forEach(el => io.observe(el));

// Navbar transparan -> glass + Smooth Lerp Scroll Parallax
const navEl = document.querySelector('.nav');
const heroTitle = document.querySelector('.hero-title');
const heroSubject = document.querySelector('.hero-subject');
const heroCta = document.querySelector('.hero-cta-bar');
const heroSub = document.querySelector('.hero-sub');
const fcLeft1 = document.querySelector('.fc-left-1');
const fcLeft2 = document.querySelector('.fc-left-2');
const fcRight = document.querySelector('.fc-right');
const bgClouds = document.querySelectorAll('.bg-cloud');

let targetY = window.scrollY;
let currentY = window.scrollY;
let targetMX = 0, targetMY = 0;
let currentMX = 0, currentMY = 0;

window.addEventListener('scroll', () => {
    targetY = window.scrollY;
}, { passive: true });

document.addEventListener('mousemove', e => {
    targetMX = e.clientX / window.innerWidth - 0.5;
    targetMY = e.clientY / window.innerHeight - 0.5;
});

function animateParallax() {
    currentY += (targetY - currentY) * 0.08;
    currentMX += (targetMX - currentMX) * 0.08;
    currentMY += (targetMY - currentMY) * 0.08;

    if (navEl) navEl.classList.toggle('scrolled', currentY > 40);

    const vh = window.innerHeight || 800;
    const p = Math.min(Math.max(currentY / (vh * 0.9), 0), 1);

    if (p <= 1.05) {
        if (heroTitle) {
            heroTitle.style.transform = `translate3d(0, ${-p * 65}px, 0) scale(${1 + p * 0.06})`;
            heroTitle.style.opacity = `${Math.max(1 - p * 1.45, 0)}`;
        }
        if (heroSubject) {
            heroSubject.style.transform = `translate3d(${currentMX * -12}px, ${p * 70 + currentMY * -10}px, 0) scale(${1 + p * 0.09})`;
            heroSubject.style.opacity = `${Math.max(1 - p * 1.1, 0)}`;
        }
        if (fcLeft1) {
            fcLeft1.style.transform = `translate3d(${-p * 170 + currentMX * 14}px, ${-p * 45 + currentMY * 14}px, 0) rotate(${-p * 6}deg)`;
            fcLeft1.style.opacity = `${Math.max(1 - p * 1.4, 0)}`;
        }
        if (fcLeft2) {
            fcLeft2.style.transform = `translate3d(${-p * 210 + currentMX * 22}px, ${p * 40 + currentMY * 22}px, 0) rotate(${p * 5}deg)`;
            fcLeft2.style.opacity = `${Math.max(1 - p * 1.4, 0)}`;
        }
        if (fcRight) {
            fcRight.style.transform = `translate3d(${p * 190 + currentMX * -18}px, ${-p * 55 + currentMY * -18}px, 0) rotate(${p * 6}deg)`;
            fcRight.style.opacity = `${Math.max(1 - p * 1.4, 0)}`;
        }
        if (heroCta) {
            heroCta.style.transform = `translate3d(0, ${p * 40}px, 0)`;
            heroCta.style.opacity = `${Math.max(1 - p * 1.6, 0)}`;
        }
        if (heroSub) {
            heroSub.style.transform = `translate3d(0, ${p * 28}px, 0)`;
            heroSub.style.opacity = `${Math.max(0.78 - p * 1.5, 0)}`;
        }
        bgClouds.forEach((c, i) => {
            const dir = i % 2 === 0 ? -1 : 1;
            const baseOp = document.documentElement.dataset.theme === 'dark' ? 0.32 : 0.78;
            const fade = Math.max(1 - p * 1.4, 0);
            c.style.transform = `translate3d(${dir * p * (170 + i * 35) + currentMX * (dir * 12)}px, ${-p * (40 + i * 15) + currentMY * 12}px, 0) rotate(${dir * p * 5}deg) scale(${1 + p * 0.08})`;
            c.style.opacity = `${baseOp * fade}`;
        });
    }

    requestAnimationFrame(animateParallax);
}

function renderReleaseChangelog(data) {
    const listEl = document.getElementById('release-changelog');
    if (!listEl || !data || !Array.isArray(data.changelog) || data.changelog.length === 0) return;
    const enMap = window.CHANGELOG_EN_MAP || {};
    listEl.replaceChildren(...data.changelog.map(item => {
        const translated = currentLang === 'en' ? (enMap[item] || item) : item;
        const li = document.createElement('li');
        const badge = document.createElement('span');
        const lower = translated.toLowerCase();
        if (lower.includes('ui') || lower.includes('tampilan')) {
            badge.className = 'release-cat release-cat--ui';
            badge.textContent = 'UI';
        } else if (lower.includes('ai') || lower.includes('struk') || lower.includes('receipt')) {
            badge.className = 'release-cat release-cat--ai';
            badge.textContent = 'AI';
        } else {
            badge.className = 'release-cat release-cat--default';
            badge.textContent = 'UPDATE';
        }
        const text = document.createElement('span');
        text.textContent = translated.endsWith('.') ? translated : `${translated}.`;
        li.append(badge, text);
        return li;
    }));
}

function setLanguage(lang) {
    currentLang = lang === 'id' ? 'id' : 'en';
    localStorage.setItem('bbk_lang', currentLang);
    document.documentElement.lang = currentLang;

    const dict = (window.I18N && window.I18N[currentLang]) || {};
    if (dict.pageTitle) document.title = dict.pageTitle;

    document.querySelectorAll('[data-i18n]').forEach(el => {
        const key = el.getAttribute('data-i18n');
        if (dict[key] !== undefined) el.textContent = dict[key];
    });
    document.querySelectorAll('[data-i18n-html]').forEach(el => {
        const key = el.getAttribute('data-i18n-html');
        if (dict[key] !== undefined) el.innerHTML = dict[key];
    });
    document.querySelectorAll('[data-i18n-title]').forEach(el => {
        const key = el.getAttribute('data-i18n-title');
        if (dict[key] !== undefined) el.setAttribute('title', dict[key]);
    });
    document.querySelectorAll('[data-i18n-placeholder]').forEach(el => {
        const key = el.getAttribute('data-i18n-placeholder');
        if (dict[key] !== undefined) el.setAttribute('placeholder', dict[key]);
    });
    document.querySelectorAll('[data-i18n-alt]').forEach(el => {
        const key = el.getAttribute('data-i18n-alt');
        if (dict[key] !== undefined) el.setAttribute('alt', dict[key]);
    });
    document.querySelectorAll('[data-i18n-aria]').forEach(el => {
        const key = el.getAttribute('data-i18n-aria');
        if (dict[key] !== undefined) el.setAttribute('aria-label', dict[key]);
    });

    const langBtn = document.querySelector('.lang-toggle');
    if (langBtn) langBtn.textContent = currentLang === 'en' ? 'ID' : 'EN';

    filterMock(currentMockFilter);
    renderReleaseChangelog(cachedReleaseData || {
        changelog: [
            'Tampilan baru (New UI) dengan dukungan mode terang & gelap',
            'Alur pencatatan keuangan dan scan struk AI yang lebih cepat'
        ]
    });
}

function toggleLanguage() {
    setLanguage(currentLang === 'en' ? 'id' : 'en');
}

// Muat catatan rilis & link unduhan secara dinamis dari version.json
fetch('version.json', { cache: 'no-store' })
    .then(res => res.ok ? res.json() : null)
    .then(data => {
        if (!data) return;
        cachedReleaseData = data;
        const titleEl = document.getElementById('release-title');
        const linkEl = document.getElementById('release-link');
        const dlBtn = document.getElementById('download-apk-btn');

        if (titleEl && data.version) titleEl.textContent = `v${data.version}`;
        if (data.version && linkEl && linkEl.getAttribute('href')?.includes('/releases/tag/')) {
            linkEl.href = `https://github.com/shamhasan/bukubiruku/releases/tag/v${data.version}`;
        }
        if (data.releaseUrl && dlBtn) dlBtn.href = data.releaseUrl;
        renderReleaseChangelog(data);
    })
    .catch(() => {});

// Inisialisasi awal
setLanguage(currentLang);
requestAnimationFrame(animateParallax);

// ================= MOBILE HAMBURGER MENU =================
function toggleMobileMenu() {
    const menu = document.getElementById('mobile-menu');
    const btn = document.getElementById('menu-toggle');
    if (!menu || !btn) return;
    const isOpen = menu.classList.toggle('open');
    btn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
}

function closeMobileMenu() {
    const menu = document.getElementById('mobile-menu');
    const btn = document.getElementById('menu-toggle');
    if (menu) menu.classList.remove('open');
    if (btn) btn.setAttribute('aria-expanded', 'false');
}

document.addEventListener('click', e => {
    const nav = document.querySelector('.nav');
    const menu = document.getElementById('mobile-menu');
    if (menu && menu.classList.contains('open') && nav && !nav.contains(e.target)) {
        closeMobileMenu();
    }
});

document.addEventListener('keydown', e => {
    if (e.key === 'Escape') closeMobileMenu();
});
