<?php
$pageTitle = 'Главная';
include 'includes/header.php';
?>

<section class="hero" id="home-hero">
    <div class="container hero-inner">
        <span class="hero-kicker">Учебное кафе колледжа</span>
        <h1>Кофе <span class="italic">без</span> очереди.</h1>
        <p>Выберите напитки и свежую выпечку заранее, оформите заказ онлайн и заберите его на стойке выдачи по готовности.</p>
        <div class="hero-actions">
            <a href="menu.php" class="btn-primary">Открыть меню</a>
            <?php if (!isset($_SESSION['user_id'])): ?>
                <a href="login.php" class="btn-cream">Войти в аккаунт</a>
            <?php endif; ?>
        </div>
    <div class="hero-controls"><button type="button" data-slide="-1" aria-label="Предыдущий слайд">‹</button><button type="button" data-slide="1" aria-label="Следующий слайд">›</button><div class="hero-dots"><button type="button" data-index="0" aria-label="Слайд 1"></button><button type="button" data-index="1" aria-label="Слайд 2"></button><button type="button" data-index="2" aria-label="Слайд 3"></button></div></div>
    </div>
    <div class="hero-visual"><img class="hero-photo" src="assets/img/cappuccino.jpg" alt="Капучино"></div>
</section>

<section class="features container">
    <div class="feature-item">
        <span class="feature-num">01</span>
        <h3>Свежая обжарка</h3>
        <p>Зерна спешелти-класса обжариваются еженедельно для сбалансированного вкуса эспрессо и молочных напитков.</p>
    </div>
    <div class="feature-item">
        <span class="feature-num">02</span>
        <h3>Точное время</h3>
        <p>Отслеживайте статус приготовления в личном кабинете от принятия заказа до готовности к выдаче.</p>
    </div>
    <div class="feature-item">
        <span class="feature-num">03</span>
        <h3>Ассортимент дня</h3>
        <p>Классический кофе, авторские сезонные напитки, десерты и сытные сэндвичи между парами.</p>
    </div>
</section>

<section class="container menu-section">
    <div class="section-header">
        <div>
            <h2>Выбор гостей</h2>
            <p class="section-sub">Популярные позиции из нашего меню</p>
        </div>
        <a href="menu.php" class="btn-outline">Все позиции</a>
    </div>
    <div class="grid-menu">
        <?php
        $stmt = $pdo->query("SELECT m.*, c.name AS category_name FROM menu_items m JOIN categories c ON m.category_id = c.id WHERE m.is_available = 1 ORDER BY m.id ASC LIMIT 3");
        $popular = $stmt->fetchAll();
        foreach ($popular as $item):
        ?>
            <?php include 'includes/product-card.php'; ?>
        <?php endforeach; ?>
    </div>
</section>

<section class="container home-bottom">
    <div class="home-banner"><h2>Больше времени на себя</h2><p>Оформляйте заказ заранее и забирайте его по готовности.</p><a class="btn-primary" href="menu.php">Сделать заказ</a></div>
    <h2>Часто задаваемые вопросы</h2>
    <div class="faq-layout"><img src="assets/img/faq.jpg" alt="Кофе в учебном кафе"><div>
    <details><summary>Нужно ли регистрироваться, чтобы сделать заказ?</summary><p>Да, для оформления заказа необходимо войти в аккаунт.</p></details>
    <details><summary>Как узнать, что заказ готов?</summary><p>Проверьте статус в разделе «Мои заказы».</p></details>
    <details><summary>Где забрать заказ?</summary><p>На стойке выдачи учебного кафе.</p></details>
    <details><summary>Можно ли изменить заказ?</summary><p>До оформления измените состав корзины. После оформления обратитесь к сотруднику кафе.</p></details>
    </div></div>
</section>
<?php include 'includes/footer.php'; ?>