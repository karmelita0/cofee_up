<article class="menu-card">
    <div class="card-img" style="background-image:url('assets/img/<?= htmlspecialchars($item['image']) ?>')"><span class="badge-cat"><?= htmlspecialchars($item['category_name']) ?></span></div>
    <div class="card-body">
        <h3><?= htmlspecialchars($item['title']) ?></h3>
        <p class="desc"><?= htmlspecialchars($item['description'] ?? '') ?></p>
        <button type="button" class="btn-link-view" data-product="<?= htmlspecialchars(json_encode($item, JSON_HEX_APOS | JSON_HEX_QUOT | JSON_UNESCAPED_UNICODE), ENT_QUOTES) ?>">Подробнее о блюде</button>
        <form action="cart.php" method="POST" class="add-form portion-form">
            <?= csrf_field() ?>
            <input type="hidden" name="id" value="<?= (int)$item['id'] ?>">
            <label class="portion-label"> <?= $item['unit'] === 'ml' ? 'Объём' : 'Вес' ?>
                <select name="portion" class="portion-select">
                    <option value="base" data-price="<?= (float)$item['price'] ?>"><?= (int)$item['portion'] ?> <?= $item['unit'] === 'ml' ? 'мл' : 'г' ?></option>
                    <?php if ($item['large_portion']): ?><option value="large" data-price="<?= (float)$item['large_price'] ?>"><?= (int)$item['large_portion'] ?> мл</option><?php endif; ?>
                </select>
            </label>
            <div class="card-footer"><span class="price portion-price"><?= money($item['price']) ?></span><div class="portion-actions"><input type="number" name="quantity" value="1" min="1" max="99" class="qty-input" aria-label="Количество" required><button type="submit" name="add_to_cart" class="btn-icon" aria-label="Добавить в корзину">+</button></div></div>
        </form>
    </div>
</article>
