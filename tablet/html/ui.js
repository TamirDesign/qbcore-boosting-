window.addEventListener('DOMContentLoaded', () => {
    const tabletBg = document.getElementById('tablet-bg');
    const closeBtn = document.getElementById('close-btn');


    closeBtn.addEventListener('click', () => {
        fetch('https://tablet/closeTablet', { method: 'POST', body: '{}' });
    });

    // Boosting app button
    const boostingBtn = document.getElementById('boosting-app');
    if (boostingBtn) {
        boostingBtn.addEventListener('click', () => {
            fetch('https://tablet/openBoosting', { method: 'POST', body: '{}' });
        });
    }

    window.addEventListener('message', (event) => {
        if (event.data.action === 'open') {
            tabletBg.style.display = 'flex';
        } else if (event.data.action === 'close') {
            tabletBg.style.display = 'none';
        }
    });

    // Start hidden
    tabletBg.style.display = 'none';
});
