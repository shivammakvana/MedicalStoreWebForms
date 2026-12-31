/* ==========================================================================
   MediCare Pro — Global Toast Notifications & Confirm Modal
   ========================================================================== */

function showToast(message, type = 'success', duration = null) {
    if (!message) return;

    let container = document.getElementById('mc-toast-container');
    if (!container) {
        container = document.createElement('div');
        container.id = 'mc-toast-container';
        document.body.appendChild(container);
    }

    const config = {
        success: { icon: 'bi-check-circle-fill', time: 4000 },
        error:   { icon: 'bi-x-circle-fill',     time: 6000 },
        warning: { icon: 'bi-exclamation-triangle-fill', time: 5500 },
        info:    { icon: 'bi-info-circle-fill',  time: 4500 }
    };

    const normalizedType = config[type] ? type : 'info';
    const { icon, time } = config[normalizedType];
    const displayMs = duration || time;

    const toast = document.createElement('div');
    toast.className = `mc-toast mc-toast-${normalizedType}`;
    toast.setAttribute('role', 'alert');

    const iconEl = document.createElement('i');
    iconEl.className = `bi ${icon} mc-toast-icon`;

    const bodyEl = document.createElement('div');
    bodyEl.className = 'mc-toast-body';
    bodyEl.textContent = message;

    const closeBtn = document.createElement('button');
    closeBtn.type = 'button';
    closeBtn.className = 'mc-toast-close';
    closeBtn.setAttribute('aria-label', 'Close');
    closeBtn.innerHTML = '<i class="bi bi-x-lg"></i>';

    const progress = document.createElement('div');
    progress.className = 'mc-toast-progress';
    progress.style.animationDuration = `${displayMs}ms`;

    toast.appendChild(iconEl);
    toast.appendChild(bodyEl);
    toast.appendChild(closeBtn);
    toast.appendChild(progress);
    container.appendChild(toast);

    let removed = false;
    const dismiss = () => {
        if (removed) return;
        removed = true;
        toast.style.animation = 'mcToastOut 0.25s ease forwards';
        setTimeout(() => toast.remove(), 260);
    };

    closeBtn.addEventListener('click', dismiss);
    setTimeout(dismiss, displayMs);
}

function confirmAction(e, btn, options = {}) {
    if (e) e.preventDefault();
    const form = btn ? btn.closest('form') : null;
    const href = btn && btn.tagName === 'A' ? btn.getAttribute('href') : null;

    const title = options.title || 'Confirm Action';
    const message = options.message || 'Are you sure you want to continue?';
    const confirmText = options.confirmText || 'Confirm';
    const confirmClass = options.confirmClass || 'btn-danger';

    const modalEl = document.getElementById('mcConfirmModal');
    if (modalEl && typeof bootstrap !== 'undefined') {
        modalEl.querySelector('#mcConfirmTitle').textContent = title;
        modalEl.querySelector('#mcConfirmMessage').textContent = message;
        const okBtn = modalEl.querySelector('#mcConfirmOkBtn');
        okBtn.textContent = confirmText;
        okBtn.className = `btn ${confirmClass} px-4`;

        const modal = bootstrap.Modal.getOrCreateInstance(modalEl);
        const newOkBtn = okBtn.cloneNode(true);
        okBtn.parentNode.replaceChild(newOkBtn, okBtn);

        newOkBtn.addEventListener('click', function () {
            modal.hide();
            if (form) form.submit();
            else if (href) window.location.href = href;
        });

        modal.show();
        return false;
    }

    if (window.confirm(message)) {
        if (form) form.submit();
        else if (href) window.location.href = href;
    }
    return false;
}

function confirmDelete(e, btn) {
    return confirmAction(e, btn, {
        title: 'Confirm Deletion',
        message: 'Are you sure you want to delete this record? This action cannot be undone.',
        confirmText: 'Delete',
        confirmClass: 'btn-danger'
    });
}

document.addEventListener('DOMContentLoaded', function () {
    const s = document.getElementById('tempSuccess')?.value;
    const e = document.getElementById('tempError')?.value;
    const w = document.getElementById('tempWarning')?.value;
    const i = document.getElementById('tempInfo')?.value;

    if (s) showToast(s, 'success');
    if (e) showToast(e, 'error');
    if (w) showToast(w, 'warning');
    if (i) showToast(i, 'info');
});
