const state = {
  items: [],
  type: 'all',
  platform: 'all',
  category: 'all',
  sort: 'newest',
  search: '',
  selectedFile: null,
  activeItemId: null
};

const CATEGORIES_BY_TYPE = {
  software: ['البرمجة والتطوير', 'التصميم والمونتاج', 'أدوات النظام', 'الإنتاجية'],
  game: ['ألعاب سباق', 'ألعاب استراتيجية', 'ألعاب أكشن', 'ألعاب مستقلة']
};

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
  return div.innerHTML;
}

function getRating(item) {
  if (!item.ratingCount) return 'جديد';
  return (item.ratingSum / item.ratingCount).toFixed(1);
}

function initTheme() {
  const saved = localStorage.getItem('raf_theme') || 'light';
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

async function fetchItems() {
  const params = new URLSearchParams({
    type: state.type,
    platform: state.platform,
    category: state.category,
    sort: state.sort,
    search: state.search
  });

  try {
    const res = await fetch(`/api/items?${params.toString()}`);
    const data = await res.json();
    state.items = data.items || [];
    if (data.stats) {
      els.statTotalItems.textContent = formatNumber(data.stats.totalItems);
      els.statTotalDownloads.textContent = formatNumber(data.stats.totalDownloads);
    }
    renderCatalog();
  } catch (err) {
    console.error(err);
    showToast('تعذر تحميل قائمة البرامج والألعاب.');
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
      return `
        <article class="item-card">
          <div class="card-media" data-open-id="${escapeHtml(item.id)}">
            <img src="${escapeHtml(item.coverUrl)}" alt="${escapeHtml(item.title)}" loading="lazy" />
            <span class="type-badge ${escapeHtml(item.type)}">${typeLabel}</span>
          </div>
          <div class="card-body">
            <div class="card-top">
              <h3 class="card-title" data-open-id="${escapeHtml(item.id)}">${escapeHtml(item.title)}</h3>
              <span class="version-tag">v${escapeHtml(item.version)}</span>
            </div>
            <div class="card-meta-sub">
              ${escapeHtml(item.developer)} • ${escapeHtml(item.category)}
            </div>
            <p class="card-desc">${escapeHtml(item.shortDesc)}</p>
            <div class="card-specs">
              <span>${escapeHtml(item.platform)} • ${formatBytes(item.fileSize)}</span>
              <span class="rating-pill">★ ${rating}</span>
              <span>⬇ ${formatNumber(item.downloads)}</span>
            </div>
            <div class="card-actions">
              <button type="button" class="btn btn-secondary" data-open-id="${escapeHtml(item.id)}">
                التفاصيل
              </button>
              <a
                href="/api/items/${encodeURIComponent(item.id)}/download"
                class="btn btn-primary"
                data-download-id="${escapeHtml(item.id)}"
              >
                تحميل
              </a>
            </div>
          </div>
        </article>
      `;
    })
    .join('');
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

  els.detailsTitle.textContent = item.title;
  els.detailsBody.innerHTML = `
    <div class="details-hero">
      <img class="details-cover" src="${escapeHtml(item.coverUrl)}" alt="${escapeHtml(item.title)}" />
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
          href="/api/items/${encodeURIComponent(item.id)}/download"
          class="btn btn-primary"
          style="width: 100%;"
          data-download-id="${escapeHtml(item.id)}"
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
    const rating = document.getElementById('reviewRating').value;
    const comment = document.getElementById('reviewComment').value;

    try {
      const res = await fetch(`/api/items/${encodeURIComponent(item.id)}/reviews`, {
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

// Dropzone interactions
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

// Upload submission with real XHR progress
els.uploadForm.addEventListener('submit', (e) => {
  e.preventDefault();
  if (!state.selectedFile) {
    showToast('يرجى اختيار ملف البرنامج أو اللعبة أولاً.');
    return;
  }

  const formData = new FormData(els.uploadForm);
  formData.set('packageFile', state.selectedFile);

  els.submitUploadBtn.disabled = true;
  els.uploadProgressWrap.classList.add('visible');
  els.uploadProgressStatus.textContent = 'جاري الرفع وحساب بصمة التحقق...';

  const xhr = new XMLHttpRequest();
  xhr.open('POST', '/api/items');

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

// Filtering & Search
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

// Delegated clicks for cards & downloads
document.addEventListener('click', (e) => {
  const openTarget = e.target.closest('[data-open-id]');
  if (openTarget) {
    openDetailsModal(openTarget.dataset.openId);
    return;
  }

  const downloadTarget = e.target.closest('[data-download-id]');
  if (downloadTarget) {
    setTimeout(fetchItems, 900);
    showToast('بدأ التحميل...');
  }
});

// Initialize
initTheme();
syncCategoryOptions();
fetchItems();
