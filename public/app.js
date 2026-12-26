const state = {
  items: [],
  type: 'all',
  platform: 'all',
  category: 'all',
  sort: 'newest',
  search: '',
  selectedFile: null,
  activeItemId: null,
  staticMode: false
};

const CATEGORIES_BY_TYPE = {
  software: ['البرمجة والتطوير', 'التصميم والمونتاج', 'أدوات النظام', 'الإنتاجية'],
  game: ['ألعاب سباق', 'ألعاب استراتيجية', 'ألعاب أكشن', 'ألعاب مستقلة']
};

const DEFAULT_STATIC_ITEMS = [
  {
    id: 'desert-chronicles',
    title: 'سجلات الصحراء: النهضة',
    type: 'game',
    category: 'ألعاب استراتيجية',
    version: '1.2.0',
    platform: 'متعدد المنصات',
    license: 'مجاني',
    developer: 'Oasis Interactive',
    shortDesc: 'لعبة استراتيجية وبناء حضارات تدور أحداثها في قلب الصحراء العربية القديمة.',
    description:
      'قم ببناء مدينتك، وإدارة الموارد المائية والتجارية، وتطوير الجيوش لحماية القوافل في عالم مفتوح غني بالتفاصيل التاريخية والموسيقى التصويرية الأصلية.',
    coverUrl: './assets/cover_desert.svg',
    originalFileName: 'Desert-Chronicles-v1.2.0.zip',
    fileSize: 890000000,
    sha256: '19aa9591a614627b218a3470770a02345cd34e30e25e11ece64061da0830da9e',
    downloads: 27650,
    ratingSum: 310,
    ratingCount: 64,
    reviews: [
      {
        id: 'r3',
        author: 'سارة العلي',
        rating: 5,
        comment: 'فكرة عربية رائعة وتفاصيل اللعب عميقة وممتعة.',
        createdAt: '2026-12-23T08:45:00Z'
      }
    ],
    createdAt: '2026-12-23T16:20:00Z'
  },
  {
    id: 'novacode-studio',
    title: 'NovaCode Studio',
    type: 'software',
    category: 'البرمجة والتطوير',
    version: '3.4.0',
    platform: 'متعدد المنصات',
    license: 'مفتوح المصدر',
    developer: 'NovaLabs',
    shortDesc: 'بيئة تطوير متكاملة سريعة وخفيفة تدعم أكثر من 40 لغة برمجة مع إكمال تلقائي ذكي.',
    description:
      'محرر أكواد احترافي مصمم للمطورين الباحثين عن السرعة والأداء العالي. يدعم تصحيح الأخطاء الفوري، وإدارة Git المدمجة، وتخصيص الواجهة بالكامل، مع استهلاك منخفض للذاكرة.',
    coverUrl: './assets/cover_novacode.svg',
    originalFileName: 'NovaCode-Studio-v3.4.0-Setup.zip',
    fileSize: 68400000,
    sha256: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
    downloads: 18420,
    ratingSum: 235,
    ratingCount: 49,
    reviews: [
      {
        id: 'r1',
        author: 'أحمد المنصور',
        rating: 5,
        comment: 'سريع جداً في فتح المشاريع الكبيرة وأفضل من المحررات الثقيلة.',
        createdAt: '2026-12-20T10:15:00Z'
      }
    ],
    createdAt: '2026-12-22T14:00:00Z'
  },
  {
    id: 'cyberdrift-horizon',
    title: 'CyberDrift Horizon',
    type: 'game',
    category: 'ألعاب سباق',
    version: '1.8.2',
    platform: 'Windows',
    license: 'مجاني',
    developer: 'Apex Indie Studio',
    shortDesc: 'لعبة سباقات مستقبلية عالية السرعة بفيزياء قيادة دقيقة ومضامير ليلية مذهلة.',
    description:
      'انطلق في سباقات شوارع مستقبلية عبر 12 مدينة مختلفة مع دعم كامل لأذرع التحكم واللعب الجماعي عبر الشبكة المحلية. تتضمن 28 سيارة قابلة للتعديل بالكامل.',
    coverUrl: './assets/cover_cyberdrift.svg',
    originalFileName: 'CyberDrift-Horizon-v1.8.2.zip',
    fileSize: 1450000000,
    sha256: '7f83b1657ff1fc53b92dc18148a1d65dfc2d4b1fa3d677284addd200126d9069',
    downloads: 34210,
    ratingSum: 412,
    ratingCount: 86,
    reviews: [
      {
        id: 'r2',
        author: 'كريم طارق',
        rating: 5,
        comment: 'الجرافيكس والتحكم ممتازان وتعمل بسلاسة على 60 إطار.',
        createdAt: '2026-12-21T18:30:00Z'
      }
    ],
    createdAt: '2026-12-21T09:30:00Z'
  },
  {
    id: 'pixelforge-pro',
    title: 'PixelForge Pro',
    type: 'software',
    category: 'التصميم والمونتاج',
    version: '2.1.5',
    platform: 'Windows',
    license: 'تجريبي',
    developer: 'CreativeCore',
    shortDesc: 'استوديو متكامل لتحرير الصور وتصميم المتجهات والواجهات بدقة عالية.',
    description:
      'أداة شاملة للمصممين تدمج بين تحرير الصور النقطية والرسم المتجهي، مع دعم الطبقات غير المحدودة، وتصدير ملفات SVG وPSD، ومكتبة خطوط عربية مدمجة.',
    coverUrl: './assets/cover_pixelforge.svg',
    originalFileName: 'PixelForge-Pro-v2.1.5.exe',
    fileSize: 215000000,
    sha256: '2c26b46b68ffc68ff99b453c1d30413413422d706483bfa0f98a5e886266e7ae',
    downloads: 12890,
    ratingSum: 148,
    ratingCount: 32,
    reviews: [],
    createdAt: '2026-12-19T12:00:00Z'
  },
  {
    id: 'aegis-system-guard',
    title: 'Aegis System Guard',
    type: 'software',
    category: 'أدوات النظام',
    version: '5.0.1',
    platform: 'Windows',
    license: 'مجاني',
    developer: 'ShieldTech',
    shortDesc: 'مراقبة أداء الجهاز وتنظيف الملفات المؤقتة وإدارة تطبيقات بدء التشغيل.',
    description:
      'حافظ على سرعة جهازك واستقراره مع مراقب حي لحرارة المعالج واستهلاك الذاكرة، وأداة تنظيف آمنة لسجل النظام والملفات الزائدة بضغطة زر.',
    coverUrl: './assets/cover_aegis.svg',
    originalFileName: 'Aegis-Guard-5.0.1-x64.msi',
    fileSize: 28500000,
    sha256: '4b227777d4dd1fc61c6f884f48641d02b4d121d3fd328cb08b5531fcacdabf8a',
    downloads: 15300,
    ratingSum: 115,
    ratingCount: 25,
    reviews: [],
    createdAt: '2026-12-18T11:10:00Z'
  },
  {
    id: 'streamsync-recorder',
    title: 'StreamSync Recorder',
    type: 'software',
    category: 'الإنتاجية',
    version: '4.2.0',
    platform: 'Linux',
    license: 'مفتوح المصدر',
    developer: 'OpenMedia',
    shortDesc: 'تسجيل الشاشة بدقة 4K بمعدل 60 إطار مع بث مباشر منخفض التأخير.',
    description:
      'برنامج خفيف لتسجيل الشروحات والألعاب بجودة عالية دون التأثير على أداء النظام، مع دعم فصل مسارات الصوت وتصدير فوري بصيغة MP4 وMKV.',
    coverUrl: './assets/cover_streamsync.svg',
    originalFileName: 'StreamSync-4.2.0.AppImage',
    fileSize: 54200000,
    sha256: 'ef2d127de37b942baad06145e54b0c619a1f22327b2ebbcfbec78f5564afe39d',
    downloads: 9420,
    ratingSum: 88,
    ratingCount: 19,
    reviews: [],
    createdAt: '2026-12-17T09:00:00Z'
  }
];

const els = {
  catalogGrid: document.getElementById('catalogGrid'),
  emptyState: document.getElementById('emptyState'),
  statTotalItems: document.getElementById('statTotalItems'),
  statTotalDownloads: document.getElementById('statTotalDownloads'),
  searchInput: document.getElementById('searchInput'),
  platformFilter: document.getElementById('platformFilter'),
  categoryFilter: document.getElementById('categoryFilter'),
  sortFilter: document.getElementById('sortFilter'),
  resetFiltersBtn: document.getElementById('resetFiltersBtn'),
  typeTabs: document.querySelectorAll('.tab-btn'),
  themeToggle: document.getElementById('themeToggle'),
  // Upload modal
  uploadModal: document.getElementById('uploadModal'),
  openUploadBtn: document.getElementById('openUploadBtn'),
  heroUploadBtn: document.getElementById('heroUploadBtn'),
  closeUploadModal: document.getElementById('closeUploadModal'),
  cancelUploadBtn: document.getElementById('cancelUploadBtn'),
  uploadForm: document.getElementById('uploadForm'),
  dropzone: document.getElementById('dropzone'),
  packageFileInput: document.getElementById('packageFileInput'),
  selectedFileBadge: document.getElementById('selectedFileBadge'),
  itemType: document.getElementById('itemType'),
  itemCategory: document.getElementById('itemCategory'),
  uploadProgressWrap: document.getElementById('uploadProgressWrap'),
  uploadProgressBar: document.getElementById('uploadProgressBar'),
  uploadProgressPercent: document.getElementById('uploadProgressPercent'),
  uploadProgressStatus: document.getElementById('uploadProgressStatus'),
  submitUploadBtn: document.getElementById('submitUploadBtn'),
  // Details modal
  detailsModal: document.getElementById('detailsModal'),
  closeDetailsModal: document.getElementById('closeDetailsModal'),
  detailsTitle: document.getElementById('detailsTitle'),
  detailsBody: document.getElementById('detailsBody'),
  toast: document.getElementById('toast')
};

function showToast(message) {
  els.toast.textContent = message;
  els.toast.classList.add('show');
  clearTimeout(showToast._timer);
  showToast._timer = setTimeout(() => {
    els.toast.classList.remove('show');
  }, 3000);
}

function formatBytes(bytes) {
  if (!bytes) return '0 B';
  const k = 1024;
  const sizes = ['B', 'KB', 'MB', 'GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return `${parseFloat((bytes / Math.pow(k, i)).toFixed(1))} ${sizes[i]}`;
}

function formatNumber(num) {
  return new Intl.NumberFormat('ar-EG').format(num || 0);
}

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = str ?? '';
  return div.innerHTML.replace(/"/g, '&quot;').replace(/'/g, '&#39;');
}

function normalizeCoverUrl(url) {
  if (!url) return './assets/cover_novacode.svg';
  if (url.startsWith('/assets/')) return `.${url}`;
  return url;
}

function getRating(item) {
  if (!item.ratingCount) return 'جديد';
  return (item.ratingSum / item.ratingCount).toFixed(1);
}

function initTheme() {
  const saved = localStorage.getItem('raf_theme') || 'dark';
  document.documentElement.setAttribute('data-theme', saved);
}

function toggleTheme() {
  const current = document.documentElement.getAttribute('data-theme') || 'light';
  const next = current === 'dark' ? 'light' : 'dark';
  document.documentElement.setAttribute('data-theme', next);
  localStorage.setItem('raf_theme', next);
}

function syncCategoryOptions() {
  const type = els.itemType.value;
  const cats = CATEGORIES_BY_TYPE[type] || CATEGORIES_BY_TYPE.software;
  els.itemCategory.innerHTML = cats
    .map((c) => `<option value="${escapeHtml(c)}">${escapeHtml(c)}</option>`)
    .join('');
}

function getStaticCatalog() {
  try {
    const saved = localStorage.getItem('raf_static_catalog');
    if (saved) return JSON.parse(saved);
  } catch {}
  localStorage.setItem('raf_static_catalog', JSON.stringify(DEFAULT_STATIC_ITEMS));
  return [...DEFAULT_STATIC_ITEMS];
}

function saveStaticCatalog(items) {
  try {
    localStorage.setItem('raf_static_catalog', JSON.stringify(items));
  } catch {}
}

// Static mode (GitHub Pages): keep uploaded files in this browser only
function fileStore(mode, run) {
  return new Promise((resolve, reject) => {
    const open = indexedDB.open('raf_files', 1);
    open.onupgradeneeded = () => open.result.createObjectStore('files');
    open.onerror = () => reject(open.error);
    open.onsuccess = () => {
      const db = open.result;
      const tx = db.transaction('files', mode);
      const req = run(tx.objectStore('files'));
      tx.oncomplete = () => { db.close(); resolve(req.result); };
      tx.onerror = tx.onabort = () => { db.close(); reject(tx.error); };
    };
  });
}

function filterAndSortItems(allItems) {
  let items = [...allItems];
  if (state.type !== 'all') {
    items = items.filter((i) => i.type === state.type);
  }
  if (state.category !== 'all') {
    items = items.filter((i) => i.category === state.category);
  }
  if (state.platform !== 'all') {
    items = items.filter((i) => i.platform === state.platform);
  }
  if (state.search.trim()) {
    const q = state.search.trim().toLowerCase();
    items = items.filter(
      (i) =>
        i.title.toLowerCase().includes(q) ||
        i.developer.toLowerCase().includes(q) ||
        i.category.toLowerCase().includes(q) ||
        i.shortDesc.toLowerCase().includes(q)
    );
  }
  if (state.sort === 'downloads') {
    items.sort((a, b) => b.downloads - a.downloads);
  } else if (state.sort === 'rating') {
    items.sort((a, b) => {
      const ra = a.ratingCount ? a.ratingSum / a.ratingCount : 0;
      const rb = b.ratingCount ? b.ratingSum / b.ratingCount : 0;
      return rb - ra;
    });
  } else {
    items.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
  }
  return items;
}

async function fetchItems() {
  if (state.staticMode) {
    const all = getStaticCatalog();
    state.items = filterAndSortItems(all);
    els.statTotalItems.textContent = formatNumber(all.length);
    els.statTotalDownloads.textContent = formatNumber(all.reduce((acc, i) => acc + i.downloads, 0));
    renderCatalog();
    return;
  }

  const params = new URLSearchParams({
    type: state.type,
    platform: state.platform,
    category: state.category,
    sort: state.sort,
    search: state.search
  });

  try {
    const res = await fetch(`./api/items?${params.toString()}`);
    const contentType = res.headers.get('content-type') || '';
    if (!res.ok || !contentType.includes('application/json')) {
      throw new Error('Static fallback');
    }
    const data = await res.json();
    state.items = data.items || [];
    if (data.stats) {
      els.statTotalItems.textContent = formatNumber(data.stats.totalItems);
      els.statTotalDownloads.textContent = formatNumber(data.stats.totalDownloads);
    }
    renderCatalog();
  } catch {
    state.staticMode = true;
    const all = getStaticCatalog();
    state.items = filterAndSortItems(all);
    els.statTotalItems.textContent = formatNumber(all.length);
    els.statTotalDownloads.textContent = formatNumber(all.reduce((acc, i) => acc + i.downloads, 0));
    renderCatalog();
  }
}

function renderCatalog() {
  if (!state.items.length) {
    els.catalogGrid.innerHTML = '';
    els.emptyState.style.display = 'block';
    return;
  }

  els.emptyState.style.display = 'none';
  els.catalogGrid.innerHTML = state.items
    .map((item) => {
      const typeLabel = item.type === 'game' ? 'لعبة' : 'برنامج';
      const rating = getRating(item);
      const downloadAttr = state.staticMode
        ? `href="#" data-static-download="${escapeHtml(item.id)}"`
        : `href="./api/items/${encodeURIComponent(item.id)}/download" data-download-id="${escapeHtml(item.id)}"`;
      return `
        <article class="item-card">
          <button type="button" class="card-media" data-open-id="${escapeHtml(item.id)}" aria-label="تفاصيل ${escapeHtml(item.title)}">
            <img src="${escapeHtml(normalizeCoverUrl(item.coverUrl))}" alt="" loading="lazy" data-open-id="${escapeHtml(item.id)}" />
            <span class="type-badge">${typeLabel} • ★ ${rating}</span>
          </button>
          <div class="card-row">
            <h3 class="card-title" data-open-id="${escapeHtml(item.id)}">${escapeHtml(item.title)}</h3>
            <a ${downloadAttr} class="play-btn" aria-label="تحميل ${escapeHtml(item.title)}" title="تحميل">⬇</a>
          </div>
        </article>
      `;
    })
    .join('');
}

async function triggerStaticDownload(itemId) {
  const all = getStaticCatalog();
  const item = all.find((i) => i.id === itemId);
  if (!item) return;

  let blob = null;
  let fileName = item.originalFileName || item.id;
  if (item.uploaded) {
    try {
      blob = await fileStore('readonly', (store) => store.get(item.id));
    } catch {}
    if (!blob) {
      showToast('الملف غير محفوظ في هذا المتصفح.');
      return;
    }
  } else {
    // Sample items have no real package: don't disguise text as .zip/.exe
    blob = new Blob(
      [`ملف تجريبي (لا يحتوي على برنامج حقيقي)\n${item.title} v${item.version}\n`],
      { type: 'text/plain;charset=utf-8' }
    );
    fileName = `${item.id}-sample.txt`;
  }

  item.downloads += 1;
  saveStaticCatalog(all);

  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = fileName;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);

  fetchItems();
  showToast('بدأ التحميل...');
}

function openDetailsModal(itemId) {
  const item = state.items.find((i) => i.id === itemId);
  if (!item) return;
  state.activeItemId = itemId;

  const reviewsHtml = (item.reviews || []).length
    ? item.reviews
        .map(
          (r) => `
          <div class="review-item">
            <div class="review-head">
              <strong>${escapeHtml(r.author)}</strong>
              <span class="rating-pill">${'★'.repeat(r.rating)}</span>
            </div>
            ${r.comment ? `<div>${escapeHtml(r.comment)}</div>` : ''}
          </div>
        `
        )
        .join('')
    : '<p style="color: var(--text-subtle); font-size: 0.9rem;">لا توجد تقييمات بعد. كن أول من يقيّم هذه الحزمة!</p>';

  const downloadAttr = state.staticMode
    ? `href="#" data-static-download="${escapeHtml(item.id)}"`
    : `href="./api/items/${encodeURIComponent(item.id)}/download" data-download-id="${escapeHtml(item.id)}"`;

  els.detailsTitle.textContent = item.title;
  els.detailsBody.innerHTML = `
    <div class="details-hero">
      <img class="details-cover" src="${escapeHtml(normalizeCoverUrl(item.coverUrl))}" alt="${escapeHtml(item.title)}" />
      <div class="details-info">
        <h3>${escapeHtml(item.title)}</h3>
        <div class="details-dev">بواسطة ${escapeHtml(item.developer)} • ${escapeHtml(item.category)}</div>
        <div class="specs-grid">
          <div class="spec-cell"><span>الإصدار</span><strong>v${escapeHtml(item.version)}</strong></div>
          <div class="spec-cell"><span>الحجم</span><strong>${formatBytes(item.fileSize)}</strong></div>
          <div class="spec-cell"><span>النظام</span><strong>${escapeHtml(item.platform)}</strong></div>
          <div class="spec-cell"><span>الترخيص</span><strong>${escapeHtml(item.license)}</strong></div>
          <div class="spec-cell"><span>التحميلات</span><strong>${formatNumber(item.downloads)}</strong></div>
          <div class="spec-cell"><span>التقييم</span><strong>★ ${getRating(item)}</strong></div>
        </div>
        <a
          ${downloadAttr}
          class="btn btn-primary"
          style="width: 100%;"
        >
          تحميل مباشر (${escapeHtml(item.originalFileName || item.fileName)})
        </a>
      </div>
    </div>

    <div class="hash-box">
      <span style="font-weight: 600; flex-shrink: 0;">SHA-256:</span>
      <span class="hash-value">${escapeHtml(item.sha256)}</span>
      <button type="button" class="btn btn-secondary" id="copyHashBtn" style="padding: 6px 12px; font-size: 0.8rem;">
        نسخ البصمة
      </button>
    </div>

    <div class="details-description">
      <h4 style="margin: 0 0 8px; color: var(--text);">عن ${item.type === 'game' ? 'اللعبة' : 'البرنامج'}</h4>
      <p style="margin: 0;">${escapeHtml(item.description)}</p>
    </div>

    <div class="reviews-section">
      <h4>التقييمات والمراجعات (${item.ratingCount || 0})</h4>
      <form id="reviewForm" class="review-form">
        <input type="text" id="reviewAuthor" placeholder="اسمك" required style="padding: 9px 12px; border-radius: 8px; border: 1px solid var(--border); background: var(--surface-muted);" />
        <select id="reviewRating" class="select-control">
          <option value="5">5 نجوم ★★★★★</option>
          <option value="4">4 نجوم ★★★★</option>
          <option value="3">3 نجوم ★★★</option>
          <option value="2">نجمتان ★★</option>
          <option value="1">نجمة ★</option>
        </select>
        <textarea id="reviewComment" rows="2" placeholder="شارك رأيك حول الأداء والتجربة..."></textarea>
        <button type="submit" class="btn btn-primary" style="grid-column: 1 / -1; justify-self: start;">إرسال التقييم</button>
      </form>
      <div id="reviewsList">${reviewsHtml}</div>
    </div>
  `;

  document.getElementById('copyHashBtn').addEventListener('click', () => {
    navigator.clipboard.writeText(item.sha256);
    showToast('تم نسخ بصمة التحقق SHA-256');
  });

  document.getElementById('reviewForm').addEventListener('submit', async (e) => {
    e.preventDefault();
    const author = document.getElementById('reviewAuthor').value;
    const rating = Number(document.getElementById('reviewRating').value);
    const comment = document.getElementById('reviewComment').value;

    if (state.staticMode) {
      const all = getStaticCatalog();
      const target = all.find((x) => x.id === item.id);
      if (target) {
        target.ratingSum += rating;
        target.ratingCount += 1;
        target.reviews = target.reviews || [];
        target.reviews.unshift({
          id: Date.now().toString(36),
          author: author.trim() || 'مستخدم',
          rating,
          comment: comment.trim(),
          createdAt: new Date().toISOString()
        });
        saveStaticCatalog(all);
        await fetchItems();
        openDetailsModal(item.id);
        showToast('شكراً لك! تم إضافة تقييمك بنجاح.');
      }
      return;
    }

    try {
      const res = await fetch(`./api/items/${encodeURIComponent(item.id)}/reviews`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ author, rating, comment })
      });
      if (!res.ok) throw new Error('Failed');
      const data = await res.json();
      const idx = state.items.findIndex((x) => x.id === item.id);
      if (idx !== -1) state.items[idx] = data.item;
      renderCatalog();
      openDetailsModal(item.id);
      showToast('شكراً لك! تم إضافة تقييمك بنجاح.');
    } catch {
      showToast('تعذر إرسال التقييم.');
    }
  });

  els.detailsModal.classList.add('open');
}

// Upload buttons stay hidden unless the server accepts the owner password.
// The owner signs in by opening the site with #owner at the end of the address.
async function checkOwner() {
  let key = sessionStorage.getItem('raf_owner_key');
  if (!key && location.hash === '#owner') {
    key = prompt('كلمة سر المالك:');
  }
  if (!key) return;

  try {
    const res = await fetch('./api/owner', { headers: { 'x-owner-key': encodeURIComponent(key) } });
    const data = await res.json();
    if (!res.ok || !data.owner) throw new Error('denied');
    sessionStorage.setItem('raf_owner_key', key);
    els.openUploadBtn.style.display = '';
    els.heroUploadBtn.style.display = '';
    showToast('تم الدخول كمالك.');
  } catch {
    sessionStorage.removeItem('raf_owner_key');
    showToast('تعذر الدخول كمالك.');
  }
}

window.addEventListener('hashchange', checkOwner);
checkOwner();

function openUploadModal() {
  els.uploadModal.classList.add('open');
  syncCategoryOptions();
}

function closeUploadModal() {
  els.uploadModal.classList.remove('open');
  els.uploadForm.reset();
  state.selectedFile = null;
  els.selectedFileBadge.style.display = 'none';
  els.uploadProgressWrap.classList.remove('visible');
  els.uploadProgressBar.style.width = '0%';
  els.submitUploadBtn.disabled = false;
}

function handleSelectedFile(file) {
  if (!file) return;
  state.selectedFile = file;
  els.selectedFileBadge.textContent = `${file.name} (${formatBytes(file.size)})`;
  els.selectedFileBadge.style.display = 'inline-flex';
}

async function computeBrowserSha256(file) {
  const buf = await file.arrayBuffer();
  const hashBuf = await crypto.subtle.digest('SHA-256', buf);
  return Array.from(new Uint8Array(hashBuf))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

// Event Listeners
els.themeToggle.addEventListener('click', toggleTheme);
els.openUploadBtn.addEventListener('click', openUploadModal);
els.heroUploadBtn.addEventListener('click', openUploadModal);
els.closeUploadModal.addEventListener('click', closeUploadModal);
els.cancelUploadBtn.addEventListener('click', closeUploadModal);
els.closeDetailsModal.addEventListener('click', () => els.detailsModal.classList.remove('open'));

els.uploadModal.addEventListener('click', (e) => {
  if (e.target === els.uploadModal) closeUploadModal();
});
els.detailsModal.addEventListener('click', (e) => {
  if (e.target === els.detailsModal) els.detailsModal.classList.remove('open');
});

els.itemType.addEventListener('change', syncCategoryOptions);

els.dropzone.addEventListener('click', () => els.packageFileInput.click());
els.packageFileInput.addEventListener('change', (e) => {
  if (e.target.files[0]) handleSelectedFile(e.target.files[0]);
});
els.dropzone.addEventListener('dragover', (e) => {
  e.preventDefault();
  els.dropzone.classList.add('dragover');
});
els.dropzone.addEventListener('dragleave', () => els.dropzone.classList.remove('dragover'));
els.dropzone.addEventListener('drop', (e) => {
  e.preventDefault();
  els.dropzone.classList.remove('dragover');
  if (e.dataTransfer.files[0]) {
    handleSelectedFile(e.dataTransfer.files[0]);
  }
});

els.uploadForm.addEventListener('submit', async (e) => {
  e.preventDefault();
  if (!state.selectedFile) {
    showToast('يرجى اختيار ملف البرنامج أو اللعبة أولاً.');
    return;
  }

  if (state.staticMode) {
    els.submitUploadBtn.disabled = true;
    els.uploadProgressWrap.classList.add('visible');
    els.uploadProgressStatus.textContent = 'جاري حساب بصمة SHA-256 وحفظ الحزمة...';
    els.uploadProgressBar.style.width = '65%';
    els.uploadProgressPercent.textContent = '65%';

    const sha256 = await computeBrowserSha256(state.selectedFile);
    const formData = new FormData(els.uploadForm);
    const type = formData.get('type') === 'game' ? 'game' : 'software';
    const newItem = {
      id: `item-${Date.now().toString(36)}`,
      title: String(formData.get('title') || state.selectedFile.name).trim(),
      type,
      category: String(formData.get('category') || 'أدوات النظام'),
      version: String(formData.get('version') || '1.0.0'),
      platform: String(formData.get('platform') || 'Windows'),
      license: String(formData.get('license') || 'مجاني'),
      developer: String(formData.get('developer') || 'مطور مستقل'),
      shortDesc: String(formData.get('shortDesc') || 'تم رفع الحزمة وحساب بصمة التحقق بنجاح.'),
      description: String(formData.get('description') || formData.get('shortDesc') || 'حزمة مرفوعة عبر المنصة.'),
      coverUrl: type === 'game' ? './assets/cover_cyberdrift.svg' : './assets/cover_novacode.svg',
      originalFileName: state.selectedFile.name,
      fileSize: state.selectedFile.size,
      sha256,
      downloads: 0,
      ratingSum: 0,
      ratingCount: 0,
      reviews: [],
      uploaded: true,
      createdAt: new Date().toISOString()
    };

    try {
      await fileStore('readwrite', (store) => store.put(state.selectedFile, newItem.id));
    } catch {
      els.submitUploadBtn.disabled = false;
      els.uploadProgressWrap.classList.remove('visible');
      showToast('تعذر حفظ الملف في المتصفح.');
      return;
    }

    const all = getStaticCatalog();
    all.unshift(newItem);
    saveStaticCatalog(all);

    els.uploadProgressBar.style.width = '100%';
    els.uploadProgressPercent.textContent = '100%';
    closeUploadModal();
    fetchItems();
    showToast('تم حفظ الحزمة في هذا المتصفح فقط.');
    return;
  }

  const formData = new FormData(els.uploadForm);
  formData.set('packageFile', state.selectedFile);

  els.submitUploadBtn.disabled = true;
  els.uploadProgressWrap.classList.add('visible');
  els.uploadProgressStatus.textContent = 'جاري الرفع وحساب بصمة التحقق...';

  const xhr = new XMLHttpRequest();
  xhr.open('POST', './api/items');
  xhr.setRequestHeader('x-owner-key', encodeURIComponent(sessionStorage.getItem('raf_owner_key') || ''));

  xhr.upload.onprogress = (event) => {
    if (event.lengthComputable) {
      const pct = Math.round((event.loaded / event.total) * 100);
      els.uploadProgressBar.style.width = `${pct}%`;
      els.uploadProgressPercent.textContent = `${pct}%`;
    }
  };

  xhr.onload = () => {
    if (xhr.status >= 200 && xhr.status < 300) {
      closeUploadModal();
      fetchItems();
      showToast('تم رفع الحزمة ونشرها بنجاح!');
    } else {
      els.submitUploadBtn.disabled = false;
      try {
        const err = JSON.parse(xhr.responseText);
        showToast(err.error || 'فشل رفع الملف.');
      } catch {
        showToast('فشل رفع الملف.');
      }
    }
  };

  xhr.onerror = () => {
    els.submitUploadBtn.disabled = false;
    showToast('حدث خطأ في الاتصال بالخادم.');
  };

  xhr.send(formData);
});

let searchTimer;
els.searchInput.addEventListener('input', (e) => {
  clearTimeout(searchTimer);
  searchTimer = setTimeout(() => {
    state.search = e.target.value;
    fetchItems();
  }, 220);
});

els.typeTabs.forEach((btn) => {
  btn.addEventListener('click', () => {
    els.typeTabs.forEach((b) => b.classList.remove('active'));
    btn.classList.add('active');
    state.type = btn.dataset.type;
    fetchItems();
  });
});

els.platformFilter.addEventListener('change', (e) => {
  state.platform = e.target.value;
  fetchItems();
});

els.categoryFilter.addEventListener('change', (e) => {
  state.category = e.target.value;
  fetchItems();
});

els.sortFilter.addEventListener('change', (e) => {
  state.sort = e.target.value;
  fetchItems();
});

els.resetFiltersBtn.addEventListener('click', () => {
  state.type = 'all';
  state.platform = 'all';
  state.category = 'all';
  state.sort = 'newest';
  state.search = '';
  els.searchInput.value = '';
  els.platformFilter.value = 'all';
  els.categoryFilter.value = 'all';
  els.sortFilter.value = 'newest';
  els.typeTabs.forEach((b) => b.classList.toggle('active', b.dataset.type === 'all'));
  fetchItems();
});

document.addEventListener('click', (e) => {
  const openTarget = e.target.closest('[data-open-id]');
  if (openTarget) {
    openDetailsModal(openTarget.dataset.openId);
    return;
  }

  const staticDownload = e.target.closest('[data-static-download]');
  if (staticDownload) {
    e.preventDefault();
    triggerStaticDownload(staticDownload.dataset.staticDownload);
    return;
  }

  const downloadTarget = e.target.closest('[data-download-id]');
  if (downloadTarget) {
    setTimeout(fetchItems, 900);
    showToast('بدأ التحميل...');
  }
});

// Category pills, built from the (now hidden) category list
const pills = document.getElementById('categoryPills');
function drawPills() {
  pills.innerHTML = [...els.categoryFilter.options]
    .map((o) => `<button type="button" class="pill${o.value === state.category ? ' active' : ''}" data-cat="${escapeHtml(o.value)}">${escapeHtml(o.text)}</button>`)
    .join('');
}
pills.addEventListener('click', (e) => {
  const pill = e.target.closest('[data-cat]');
  if (!pill) return;
  els.categoryFilter.value = pill.dataset.cat;
  els.categoryFilter.dispatchEvent(new Event('change'));
  drawPills();
});
els.resetFiltersBtn.addEventListener('click', () => setTimeout(drawPills));
drawPills();

initTheme();
syncCategoryOptions();
fetchItems();
