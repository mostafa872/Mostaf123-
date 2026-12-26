const express = require('express');
const multer = require('multer');
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

const DATA_DIR = path.join(__dirname, 'data');
const UPLOADS_DIR = path.join(__dirname, 'uploads');
const COVERS_DIR = path.join(__dirname, 'uploads', 'covers');
const DB_FILE = path.join(DATA_DIR, 'catalog.json');

// Ensure directories exist
for (const dir of [DATA_DIR, UPLOADS_DIR, COVERS_DIR]) {
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
  }
}

app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));
app.use('/uploads/covers', express.static(COVERS_DIR));

// Multer storage configuration
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    if (file.fieldname === 'cover') {
      cb(null, COVERS_DIR);
    } else {
      cb(null, UPLOADS_DIR);
    }
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e6);
    const ext = path.extname(file.originalname);
    const safeBase = path
      .basename(file.originalname, ext)
      .replace(/[^a-zA-Z0-9_-]/g, '_')
      .slice(0, 40) || 'file';
    cb(null, `${safeBase}-${uniqueSuffix}${ext}`);
  }
});

const upload = multer({
  storage,
  fileFilter: (req, file, cb) => {
    // Covers are served from this site, so allow raster images only
    if (file.fieldname === 'cover' && !/\.(png|jpe?g|gif|webp)$/i.test(file.originalname)) {
      return cb(new Error('صورة الغلاف يجب أن تكون PNG أو JPG أو GIF أو WEBP.'));
    }
    cb(null, true);
  },
  limits: {
    fileSize: 500 * 1024 * 1024 // 500 MB
  }
});

function computeSha256(filePath) {
  return new Promise((resolve, reject) => {
    const hash = crypto.createHash('sha256');
    const stream = fs.createReadStream(filePath);
    stream.on('data', (chunk) => hash.update(chunk));
    stream.on('end', () => resolve(hash.digest('hex')));
    stream.on('error', reject);
  });
}

function readCatalog() {
  if (!fs.existsSync(DB_FILE)) {
    return [];
  }
  try {
    const raw = fs.readFileSync(DB_FILE, 'utf8');
    return JSON.parse(raw);
  } catch {
    return [];
  }
}

function writeCatalog(items) {
  fs.writeFileSync(DB_FILE, JSON.stringify(items, null, 2), 'utf8');
}

function ensureSamplePackage(filename, content) {
  const filePath = path.join(UPLOADS_DIR, filename);
  if (!fs.existsSync(filePath)) {
    fs.writeFileSync(filePath, content, 'utf8');
  }
  const stat = fs.statSync(filePath);
  const hash = crypto.createHash('sha256').update(fs.readFileSync(filePath)).digest('hex');
  return { size: stat.size, sha256: hash };
}

function seedCatalogIfEmpty() {
  if (fs.existsSync(DB_FILE)) {
    const existing = readCatalog();
    if (existing.length > 0) return;
  }

  const s1 = ensureSamplePackage(
    'NovaCode-Studio-v3.4.0.txt',
    'NovaCode Studio v3.4.0 - Sample Package\nPlatform: Windows / Linux / macOS\nVerified clean build.'
  );
  const s2 = ensureSamplePackage(
    'CyberDrift-Horizon-v1.8.txt',
    'CyberDrift Horizon v1.8 - Indie Sci-Fi Racing Game\nPlatform: Windows / Linux\nVerified clean build.'
  );
  const s3 = ensureSamplePackage(
    'PixelForge-Pro-v2.1.txt',
    'PixelForge Pro v2.1 - Vector & Raster Design Suite\nPlatform: Windows / macOS\nVerified clean build.'
  );
  const s4 = ensureSamplePackage(
    'Aegis-System-Guard-v5.0.txt',
    'Aegis System Guard v5.0 - System Optimizer & Monitor\nPlatform: Windows\nVerified clean build.'
  );
  const s5 = ensureSamplePackage(
    'Desert-Chronicles-RPG-v1.2.txt',
    'Desert Chronicles v1.2 - Tactical Strategy Adventure\nPlatform: Windows / macOS / Android\nVerified clean build.'
  );
  const s6 = ensureSamplePackage(
    'StreamSync-Recorder-v4.2.txt',
    'StreamSync Recorder v4.2 - Screen Capture & Low-Latency Streaming\nPlatform: Windows / Linux\nVerified clean build.'
  );

  const initialItems = [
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
      coverUrl: '/assets/cover_novacode.svg',
      fileName: 'NovaCode-Studio-v3.4.0.txt',
      originalFileName: 'NovaCode-Studio-v3.4.0-Setup.zip',
      fileSize: 68400000,
      sha256: s1.sha256,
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
      coverUrl: '/assets/cover_cyberdrift.svg',
      fileName: 'CyberDrift-Horizon-v1.8.txt',
      originalFileName: 'CyberDrift-Horizon-v1.8.2.zip',
      fileSize: 1450000000,
      sha256: s2.sha256,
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
      coverUrl: '/assets/cover_pixelforge.svg',
      fileName: 'PixelForge-Pro-v2.1.txt',
      originalFileName: 'PixelForge-Pro-v2.1.5.exe',
      fileSize: 215000000,
      sha256: s3.sha256,
      downloads: 12890,
      ratingSum: 148,
      ratingCount: 32,
      reviews: [],
      createdAt: '2026-12-19T12:00:00Z'
    },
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
      coverUrl: '/assets/cover_desert.svg',
      fileName: 'Desert-Chronicles-RPG-v1.2.txt',
      originalFileName: 'Desert-Chronicles-v1.2.0.zip',
      fileSize: 890000000,
      sha256: s5.sha256,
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
      coverUrl: '/assets/cover_aegis.svg',
      fileName: 'Aegis-System-Guard-v5.0.txt',
      originalFileName: 'Aegis-Guard-5.0.1-x64.msi',
      fileSize: 28500000,
      sha256: s4.sha256,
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
      coverUrl: '/assets/cover_streamsync.svg',
      fileName: 'StreamSync-Recorder-v4.2.txt',
      originalFileName: 'StreamSync-4.2.0.AppImage',
      fileSize: 54200000,
      sha256: s6.sha256,
      downloads: 9420,
      ratingSum: 88,
      ratingCount: 19,
      reviews: [],
      createdAt: '2026-12-17T09:00:00Z'
    }
  ];

  writeCatalog(initialItems);
}

seedCatalogIfEmpty();

// API: Get all items with optional filtering
app.get('/api/items', (req, res) => {
  const { type, category, platform, search, sort } = req.query;
  let items = readCatalog();

  if (type && type !== 'all') {
    items = items.filter((item) => item.type === type);
  }
  if (category && category !== 'all') {
    items = items.filter((item) => item.category === category);
  }
  if (platform && platform !== 'all') {
    items = items.filter((item) => item.platform === platform);
  }
  if (search && search.trim()) {
    const q = search.trim().toLowerCase();
    items = items.filter(
      (item) =>
        item.title.toLowerCase().includes(q) ||
        item.developer.toLowerCase().includes(q) ||
        item.category.toLowerCase().includes(q) ||
        item.shortDesc.toLowerCase().includes(q)
    );
  }

  if (sort === 'downloads') {
    items.sort((a, b) => b.downloads - a.downloads);
  } else if (sort === 'rating') {
    items.sort((a, b) => {
      const ra = a.ratingCount ? a.ratingSum / a.ratingCount : 0;
      const rb = b.ratingCount ? b.ratingSum / b.ratingCount : 0;
      return rb - ra;
    });
  } else {
    items.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
  }

  res.json({
    items,
    stats: {
      totalItems: readCatalog().length,
      totalDownloads: readCatalog().reduce((acc, i) => acc + i.downloads, 0)
    }
  });
});

// Owner-only uploads: the password lives in the OWNER_KEY environment variable
const hashKey = (value) => crypto.createHash('sha256').update(value).digest();

function requireOwner(req, res, next) {
  const ownerKey = process.env.OWNER_KEY;
  let sent = '';
  try {
    sent = decodeURIComponent(req.get('x-owner-key') || '');
  } catch {}
  if (!ownerKey || !sent || !crypto.timingSafeEqual(hashKey(sent), hashKey(ownerKey))) {
    return res.status(403).json({ error: 'الرفع متاح لمالك الموقع فقط.' });
  }
  next();
}

app.get('/api/owner', requireOwner, (req, res) => res.json({ owner: true }));

// API: Upload new software or game
app.post(
  '/api/items',
  requireOwner, // must run before multer so nothing is saved for others
  upload.fields([
    { name: 'packageFile', maxCount: 1 },
    { name: 'cover', maxCount: 1 }
  ]),
  async (req, res) => {
    try {
      const packageFiles = req.files?.packageFile;
      if (!packageFiles || packageFiles.length === 0) {
        return res.status(400).json({ error: 'يرجى إرفاق ملف البرنامج أو اللعبة.' });
      }

      const pkg = packageFiles[0];
      const coverFile = req.files?.cover?.[0];

      const {
        title,
        type,
        category,
        version,
        platform,
        license,
        developer,
        shortDesc,
        description
      } = req.body;

      if (!title || !title.trim()) {
        return res.status(400).json({ error: 'يرجى إدخال اسم البرنامج أو اللعبة.' });
      }

      const sha256 = await computeSha256(pkg.path);
      const id =
        title
          .trim()
          .toLowerCase()
          .replace(/[^a-z0-9\u0600-\u06FF]+/g, '-')
          .replace(/^-|-$/g, '') +
        '-' +
        Date.now().toString(36);

      const defaultCover =
        type === 'game' ? '/assets/cover_cyberdrift.svg' : '/assets/cover_novacode.svg';

      const newItem = {
        id,
        title: title.trim(),
        type: type === 'game' ? 'game' : 'software',
        category: category?.trim() || (type === 'game' ? 'ألعاب مستقلة' : 'أدوات النظام'),
        version: version?.trim() || '1.0.0',
        platform: platform?.trim() || 'Windows',
        license: license?.trim() || 'مجاني',
        developer: developer?.trim() || 'مطور مستقل',
        shortDesc:
          shortDesc?.trim() || 'تم رفع الحزمة وفحصها بنجاح عبر المنصة.',
        description:
          description?.trim() ||
          shortDesc?.trim() ||
          'حزمة مرفوعة حديثاً متاحة للتحميل المباشر مع التحقق من سلامة الملف.',
        coverUrl: coverFile ? `/uploads/covers/${coverFile.filename}` : defaultCover,
        fileName: pkg.filename,
        originalFileName: pkg.originalname,
        fileSize: pkg.size,
        sha256,
        downloads: 0,
        ratingSum: 0,
        ratingCount: 0,
        reviews: [],
        createdAt: new Date().toISOString()
      };

      const catalog = readCatalog();
      catalog.unshift(newItem);
      writeCatalog(catalog);

      res.status(201).json({ item: newItem });
    } catch (err) {
      console.error('Upload error:', err);
      res.status(500).json({ error: 'حدث خطأ أثناء معالجة الملف المرفوع.' });
    }
  }
);

// API: Download file & increment download count
app.get('/api/items/:id/download', (req, res) => {
  const catalog = readCatalog();
  const item = catalog.find((i) => i.id === req.params.id);
  if (!item) {
    return res.status(404).json({ error: 'العنصر غير موجود.' });
  }

  const filePath = path.join(UPLOADS_DIR, item.fileName);
  if (!fs.existsSync(filePath)) {
    return res.status(404).json({ error: 'ملف التحميل غير موجود على الخادم.' });
  }

  item.downloads += 1;
  writeCatalog(catalog);

  res.download(filePath, item.originalFileName || item.fileName);
});

// API: Add review / rating
app.post('/api/items/:id/reviews', (req, res) => {
  const { author, rating, comment } = req.body || {};
  const numRating = Number(rating);

  if (!Number.isInteger(numRating) || numRating < 1 || numRating > 5) {
    return res.status(400).json({ error: 'يرجى اختيار تقييم من 1 إلى 5 نجوم.' });
  }

  const catalog = readCatalog();
  const item = catalog.find((i) => i.id === req.params.id);
  if (!item) {
    return res.status(404).json({ error: 'العنصر غير موجود.' });
  }

  const review = {
    id: Date.now().toString(36),
    author: author?.trim() || 'مستخدم',
    rating: numRating,
    comment: comment?.trim() || '',
    createdAt: new Date().toISOString()
  };

  item.ratingSum += numRating;
  item.ratingCount += 1;
  item.reviews = item.reviews || [];
  item.reviews.unshift(review);

  writeCatalog(catalog);
  res.status(201).json({ item });
});

// Return upload errors as JSON so the page can show them
app.use((err, req, res, next) => {
  const message = err.code === 'LIMIT_FILE_SIZE' ? 'حجم الملف أكبر من 500 ميجابايت.' : err.message;
  res.status(400).json({ error: message });
});

app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
