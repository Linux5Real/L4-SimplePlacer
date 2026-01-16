window.addEventListener('message', function (event) {
    const data = event.data;

    if (data.type === 'showDeleteConfirm') {
        const container = document.getElementById('delete-container');
        if (data.status) {
            container.style.display = 'block';
        } else {
            container.style.display = 'none';
        }
    }

    if (data.type === 'setShow') {
        const container = document.getElementById('container');
        if (data.status) {
            container.style.display = 'block';
            if (data.model) {
                document.getElementById('model-name').textContent = data.model;
            }
        } else {
            container.style.display = 'none';
        }
    }

    if (data.type === 'updateMode') {
        const badge = document.getElementById('mode-indicator');
        badge.textContent = data.mode;

        // Reset classes
        badge.className = 'mode-badge';
        // Add specific class
        badge.classList.add(data.mode.toLowerCase());
    }

    if (data.type === 'updateCoords') {
        const h = parseFloat(data.heading).toFixed(2);
        const x = parseFloat(data.coords.x).toFixed(2);
        const y = parseFloat(data.coords.y).toFixed(2);
        const z = parseFloat(data.coords.z).toFixed(2);

        document.getElementById('heading-val').textContent = h;
        document.getElementById('coords-val').textContent = `${x}, ${y}, ${z}`;
    }
});
