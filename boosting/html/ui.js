function startReceivingContracts() {
    fetch('https://boosting/startReceivingContracts', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}
// Profile logic
function saveProfile() {
    const nickname = document.getElementById('profile-nickname').value.trim();
    // Send nickname to Lua (or save locally)
    fetch('https://boosting/saveProfile', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ nickname })
    });
}

function uploadProfilePicture(event) {
    const file = event.target.files[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = function(e) {
        document.getElementById('profile-picture').src = e.target.result;
        // Optionally send to Lua for server-side save
        fetch('https://boosting/saveProfilePicture', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ image: e.target.result })
        });
    };
    reader.readAsDataURL(file);
}
// Live contract timer
let contractTimerInterval = null;
function startContractTimer(seconds) {
    clearInterval(contractTimerInterval);
    function renderTime(sec) {
        const h = Math.floor(sec / 3600);
        const m = Math.floor((sec % 3600) / 60);
        const s = sec % 60;
        let str = '';
        if (h > 0) str += h + ' hour(s) ';
        if (m > 0) str += m + ' minute(s) ';
        if (h === 0 && m === 0) str += s + ' second(s)';
        return str.trim();
    }
    let left = seconds;
    const el = document.querySelector('.contract-timer');
    if (!el) return;
    el.textContent = renderTime(left);
    contractTimerInterval = setInterval(() => {
        left--;
        if (left < 0) {
            clearInterval(contractTimerInterval);
            el.textContent = 'Expired';
            return;
        }
        el.textContent = renderTime(left);
    }, 1000);
}
function buyItem(item) {
    // Send buy request to Lua
    fetch('https://boosting/buyItem', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ item: item })
    });
}
function showPage(page) {
    document.querySelectorAll('.page').forEach(p => p.style.display = 'none');
    const el = document.getElementById('page-' + page);
    if (el) el.style.display = 'block';
}


// Listen for NUI messages
window.addEventListener('message', function(event) {
    if(event.data.type === 'showShop' && Array.isArray(event.data.items)) {
        renderShop(event.data.items);
    }
});

function renderShop(items) {
    const shopList = document.querySelector('.shop-items');
    if (!shopList) return;
    shopList.innerHTML = '';
    items.forEach(item => {
        const div = document.createElement('div');
        div.className = 'shop-item';
        div.innerHTML = `
            <img class="shop-item-picture" src="${item.picture || ''}" alt="${item.name}" style="width:100%;max-width:120px;border-radius:8px;margin-bottom:10px;object-fit:cover;">
            <div class="shop-item-title">${item.name}</div>
            <div class="shop-item-desc">${item.description}</div>
            <div class="shop-item-price">$${item.price}</div>
            <button class="shop-buy-btn" onclick="buyItem('${item.id}')">Buy</button>
        `;
        shopList.appendChild(div);
    });
}
