</main>
<footer class="site-footer">
    <div class="container footer-content">
        <div><div class="footer-logo">nōri</div><p>Заказы учебного кафе колледжа</p></div>
        <div class="footer-links">
            <a href="index.php">Главная</a>
            <a href="menu.php">Меню</a>
            <?php if (isset($_SESSION['user_id']) && $_SESSION['role'] === 'client'): ?>
                <a href="cart.php">Корзина</a>
                <a href="profile.php">Мои заказы</a>
            <?php elseif (!isset($_SESSION['user_id'])): ?>
                <a href="login.php">Вход и регистрация</a>
            <?php endif; ?>
        </div>
        <p>&copy; <?= date('Y') ?> Учебное кафе «nōri». Все права защищены.</p>
    </div>
</footer>



<div class="modal-overlay" id="product-modal">
    <div class="modal-content">
        <button class="modal-close" onclick="closeModal()">&times;</button>
        <div class="modal-body">
            <div class="modal-img" id="modal-img"></div>
            <div class="modal-info">
                <span class="modal-cat" id="modal-cat"></span>
                <h2 id="modal-title"></h2>
                <p class="modal-desc" id="modal-desc"></p>
                
                <!-- ДОПОЛНИТЕЛЬНАЯ ИНФОРМАЦИЯ О СОСТАВЕ -->
                <div class="modal-footer">
                    <span class="modal-price" id="modal-price"></span>
                    
                    <form action="cart.php" method="POST" class="modal-add-form">
                        <label class="portion-label">Размер <select name="portion" id="modal-portion"></select></label>
                        <input type="hidden" name="csrf_token" value="<?= $_SESSION['csrf_token'] ?? '' ?>">
                        <input type="hidden" name="id" id="modal-id">
                        <input type="hidden" name="redirect" value="<?= htmlspecialchars($_SERVER['REQUEST_URI'] ?? 'index.php') ?>">
                        <input type="hidden" name="quantity" id="modal-qty-val" value="1">
                        
                        <!-- КРАСИВЫЙ СЧЕТЧИК -->
                        <div class="qty-stepper modal-stepper">
                            <button type="button" class="qty-btn" onclick="changeModalQty(-1)">−</button>
                            <span class="qty-value" id="modal-qty-display">1</span>
                            <button type="button" class="qty-btn" onclick="changeModalQty(1)">+</button>
                        </div>

                        <button type="submit" name="add_to_cart" class="btn-primary">В корзину</button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
<script src="assets/js/main.js?v=5.1"></script>
</body>
</html>