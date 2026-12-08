<?php
$pageTitle = 'Меню';
include 'includes/header.php';

$search = trim($_GET['search'] ?? '');
$category = isset($_GET['category']) && $_GET['category'] !== '' ? (int)$_GET['category'] : null;
$page = isset($_GET['page']) && (int)$_GET['page'] > 0 ? (int)$_GET['page'] : 1;
$limit = 6;
$offset = 0;

$where = "WHERE m.is_available = 1";
$params = [];

if ($search !== '') {
    $where .= " AND m.title LIKE :search";
    $params['search'] = '%' . $search . '%';
}
if ($category !== null) {
    $where .= " AND m.category_id = :category";
    $params['category'] = $category;
}

$countStmt = $pdo->prepare("SELECT COUNT(*) FROM menu_items m $where");
$countStmt->execute($params);
$totalItems = (int)$countStmt->fetchColumn();
$totalPages = max(1, (int)ceil($totalItems / $limit));

if ($page > $totalPages) {
    $page = $totalPages;
    $offset = ($page - 1) * $limit;
}

$offset = ($page - 1) * $limit;
$sql = "SELECT m.*, c.name AS category_name 
        FROM menu_items m 
        JOIN categories c ON m.category_id = c.id 
        $where 
        ORDER BY c.sort_order ASC, m.id ASC 
        LIMIT :limit OFFSET :offset";
$stmt = $pdo->prepare($sql);
foreach ($params as $key => $val) {
    $stmt->bindValue(':' . $key, $val);
}
$stmt->bindValue(':limit', $limit, PDO::PARAM_INT);
$stmt->bindValue(':offset', $offset, PDO::PARAM_INT);
$stmt->execute();
$items = $stmt->fetchAll();

$cats = $pdo->query("SELECT * FROM categories ORDER BY sort_order ASC, name ASC")->fetchAll();
?>

<section class="menu-page container">
    <div class="section-header">
        <div>
            <h1>Меню кафе</h1>
            <p class="section-sub">Найдено позиций: <?= $totalItems ?></p>
        </div>
        <form method="GET" action="menu.php" class="filter-form">
            <input type="text" name="search" placeholder="Поиск по названию..." value="<?= htmlspecialchars($search) ?>">
            <select name="category">
                <option value="">Все категории</option>
                <?php foreach ($cats as $cat): ?>
                    <option value="<?= (int)$cat['id'] ?>" <?= ($category === (int)$cat['id']) ? 'selected' : '' ?>>
                        <?= htmlspecialchars($cat['name']) ?>
                    </option>
                <?php endforeach; ?>
            </select>
            <button type="submit" class="btn-primary">Найти</button>
            <?php if ($search !== '' || $category !== null): ?>
                <a href="menu.php" class="btn-outline">Сбросить</a>
            <?php endif; ?>
        </form>
    </div>

    <?php if (isset($_SESSION['success'])): ?>
        <div class="alert success"><?= htmlspecialchars($_SESSION['success']); unset($_SESSION['success']); ?></div>
    <?php endif; ?>
    <?php if (isset($_SESSION['error'])): ?>
        <div class="alert error"><?= htmlspecialchars($_SESSION['error']); unset($_SESSION['error']); ?></div>
    <?php endif; ?>

    <?php if (empty($items)): ?>
        <div class="empty-box">
            <h3>Позиции не найдены</h3>
            <p>Попробуйте изменить поисковый запрос или выбрать другую категорию.</p>
            <a href="menu.php" class="btn-outline">Показать всё меню</a>
        </div>
    <?php else: ?>
        <div class="grid-menu">
            <?php foreach ($items as $item): ?>
                <?php include 'includes/product-card.php'; ?>
            <?php endforeach; ?>
        </div>

        <?php if ($totalPages > 1): ?>
            <nav class="pagination" aria-label="Постраничная навигация">
                <?php $pageUrl = fn($p) => 'menu.php?' . http_build_query(['page'=>$p,'search'=>$search,'category'=>$category ?? '']); ?>
                <?php if ($page > 1): ?><a class="page-link" href="<?= htmlspecialchars($pageUrl($page-1)) ?>">← Назад</a><?php endif; ?>
                <?php for ($p = 1; $p <= $totalPages; $p++): 
                    $queryParams = ['page' => $p];
                    if ($search !== '') $queryParams['search'] = $search;
                    if ($category !== null) $queryParams['category'] = $category;
                    $url = 'menu.php?' . http_build_query($queryParams);
                ?>
                    <a href="<?= htmlspecialchars($url) ?>" class="page-link <?= $p === $page ? 'active' : '' ?>" <?= $p === $page ? 'aria-current="page"' : '' ?>><?= $p ?></a>
                <?php endfor; ?>
            <?php if ($page < $totalPages): ?><a class="page-link" href="<?= htmlspecialchars($pageUrl($page+1)) ?>">Далее →</a><?php endif; ?>
            </nav><p class="page-summary">Страница <?= $page ?> из <?= $totalPages ?> · Всего <?= $totalItems ?> позиций</p>
        <?php endif; ?>
    <?php endif; ?>
</section>

<?php include 'includes/footer.php'; ?>