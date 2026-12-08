document.addEventListener('DOMContentLoaded', () => {
    const authCard = document.getElementById('auth-card');
    const tabs = document.querySelectorAll('.auth-tab');
    const panels = document.querySelectorAll('.auth-panel');
    const switchLinks = document.querySelectorAll('.js-switch-tab');

    function activateAuthTab(target) {
        tabs.forEach(t => t.classList.toggle('active', t.dataset.tab === target));
        panels.forEach(p => p.classList.toggle('active', p.id === 'panel-' + target));
        if (authCard) {
            authCard.classList.toggle('auth-card-wide', target === 'register');
        }
    }

    tabs.forEach(tab => {
        tab.addEventListener('click', () => {
            activateAuthTab(tab.dataset.tab);
        });
    });

    switchLinks.forEach(link => {
        link.addEventListener('click', (e) => {
            e.preventDefault();
            activateAuthTab(link.dataset.target);
        });
    });
});

const formatPrice = n => new Intl.NumberFormat('ru-RU', {maximumFractionDigits:2}).format(n) + ' ₽';
function closeModal() {
    document.getElementById('product-modal')?.classList.remove('active');
    document.body.style.overflow = '';
}
let modalQty = 1;
function changeModalQty(change) {
    modalQty = Math.max(1, Math.min(99, modalQty + change));
    document.getElementById('modal-qty-display').textContent = modalQty;
    document.getElementById('modal-qty-val').value = modalQty;
}
document.querySelectorAll('.portion-form').forEach(form => {
    const select = form.querySelector('select');
    select.addEventListener('change', () => form.querySelector('.portion-price').textContent = formatPrice(select.selectedOptions[0].dataset.price));
});
document.querySelectorAll('[data-product]').forEach(button => button.addEventListener('click', () => {
    const item = JSON.parse(button.dataset.product);
    const get = id => document.getElementById(id);
    get('modal-id').value = item.id;
    get('modal-title').textContent = item.title;
    get('modal-desc').textContent = item.description || '';
    get('modal-cat').textContent = item.category_name;
    get('modal-img').style.backgroundImage = `url('assets/img/${item.image}')`;
    const select = get('modal-portion');
    select.replaceChildren();
    const add = (value, label, price) => {const option = new Option(label, value); option.dataset.price = price; select.add(option);};
    add('base', item.portion + (item.unit === 'ml' ? ' мл' : ' г'), item.price);
    if (item.large_portion) add('large', item.large_portion + ' мл', item.large_price);
    select.value = button.closest('.menu-card').querySelector('.portion-select').value;
    const update = () => get('modal-price').textContent = formatPrice(select.selectedOptions[0].dataset.price);
    select.onchange = update; select.dispatchEvent(new Event('portion-refresh')); update(); modalQty = 1; changeModalQty(0);
    get('product-modal').classList.add('active'); document.body.style.overflow = 'hidden';
}));
document.getElementById('product-modal')?.addEventListener('click', e => {if (e.target.id === 'product-modal') closeModal();});
document.addEventListener('keydown', e => {if (e.key === 'Escape') closeModal();});
const hero = document.getElementById('home-hero');
if (hero) {
    const slides = [
        {image: 'cappuccino.jpg', alt: 'Капучино', title: 'Кофе <span class="italic">без</span> очереди.', text: 'Выберите напитки и свежую выпечку заранее, оформите заказ онлайн и заберите его на стойке выдачи по готовности.'},
        {image: 'croissant.jpg', alt: 'Круассан', title: 'Свежая <span class="italic">выпечка</span>.', text: 'Устройте вкусный перерыв между парами. Выбирайте круассаны, десерты и другие позиции в нашем меню.'},
        {image: 'latte.jpg', alt: 'Латте', title: 'Ваш <span class="italic">любимый</span> напиток.', text: 'Выберите кофе по вкусу и подходящий объём. Добавьте напиток в корзину и оформите заказ заранее.'}
    ];
    let current = 0;
    const image = hero.querySelector('.hero-photo');
    const dots = hero.querySelectorAll('[data-index]');
    function show(index) {
        current = (index + slides.length) % slides.length;
        image.src = 'assets/img/' + slides[current].image;
        image.alt = slides[current].alt;
        hero.querySelector('h1').innerHTML = slides[current].title;
        hero.querySelector('.hero-inner p').textContent = slides[current].text;
        dots.forEach((dot,i) => {dot.classList.toggle('active', i === current); dot.setAttribute('aria-pressed', String(i === current));});
    }
    hero.querySelectorAll('[data-slide]').forEach(button => button.addEventListener('click', () => show(current + Number(button.dataset.slide))));
    dots.forEach(dot => dot.addEventListener('click', () => show(Number(dot.dataset.index))));
    show(0);
}


// Styled dropdowns retain the original form select and its submitted value.
let openPortion = null;
document.querySelectorAll('select').forEach((select, index) => {
    const wrapper = document.createElement('span');

    wrapper.className = 'portion-picker' +
        (select.closest('.portion-label') ? '' : ' general-picker');

    select.before(wrapper);
    wrapper.append(select);

    const trigger = document.createElement('button');
    trigger.type = 'button';
    trigger.className = 'portion-trigger';
    trigger.setAttribute('aria-expanded', 'false');

    const list = document.createElement('span');
    list.className = 'portion-options';
    list.id = 'select-options-' + index;
    list.hidden = true;

    trigger.setAttribute('aria-controls', list.id);

    wrapper.append(trigger, list);

    function close() {
        list.hidden = true;
        trigger.setAttribute('aria-expanded', 'false');

        if (openPortion === close) {
            openPortion = null;
        }
    }

    function refresh() {
        close();

        trigger.textContent =
            select.selectedOptions[0]?.textContent || 'Выбрать';

        trigger.setAttribute(
            'aria-label',
            (select.labels?.[0]?.textContent.trim() || 'Выбор') +
            ': ' + trigger.textContent
        );

        trigger.disabled = select.disabled;

        list.replaceChildren();

        Array.from(select.options).forEach(option => {
            const button = document.createElement('button');

            button.type = 'button';
            button.textContent = option.textContent;
            button.disabled = option.disabled;

            button.classList.toggle(
                'selected',
                option.selected
            );

            button.addEventListener('click', event => {
                event.preventDefault();

                select.value = option.value;

                select.dispatchEvent(
                    new Event('change', { bubbles: true })
                );

                refresh();
                trigger.focus();
            });

            list.append(button);
        });
    }

    trigger.addEventListener('click', () => {
        if (!list.hidden) {
            close();
            return;
        }

        if (openPortion) {
            openPortion();
        }

        list.hidden = false;

        const rect = trigger.getBoundingClientRect();

        wrapper.classList.toggle(
            'opens-up',
            window.innerHeight - rect.bottom <
                list.offsetHeight + 12 &&
            rect.top > window.innerHeight - rect.bottom
        );

        trigger.setAttribute('aria-expanded', 'true');
        openPortion = close;
    });

    document.addEventListener('click', event => {
        if (!wrapper.contains(event.target)) {
            close();
        }
    });

    wrapper.addEventListener('keydown', event => {
        if (event.key === 'Escape') {
            close();
            trigger.focus();
        }
    });

    select.addEventListener('change', refresh);

    select.hidden = true;
    refresh();
});


/* Управление количеством товара */

document.querySelectorAll('.qty-input[type="number"]')
    .forEach(input => {

        const group = document.createElement('span');
        group.className = 'catalog-quantity';

        input.before(group);
        group.append(input);

        for (const delta of [-1, 1]) {
            const button = document.createElement('button');

            button.type = 'button';
            button.textContent = delta < 0 ? '−' : '+';

            button.setAttribute(
                'aria-label',
                delta < 0
                    ? 'Уменьшить количество'
                    : 'Увеличить количество'
            );

            button.addEventListener('click', () => {
                const value = Number(input.value) || 1;

                input.value = Math.max(
                    Number(input.min || 1),
                    Math.min(
                        Number(input.max || 99),
                        value + delta
                    )
                );

                input.dispatchEvent(
                    new Event('input', { bubbles: true })
                );

                input.dispatchEvent(
                    new Event('change', { bubbles: true })
                );
            });

            if (delta < 0) {
                group.prepend(button);
            } else {
                group.append(button);
            }
        }
    });