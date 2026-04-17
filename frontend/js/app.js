// ============================================================
// Pharmacy Management System - Shared Utilities (app.js)
// ============================================================

const API = 'http://localhost:5000/api';

// ── Auth helpers ─────────────────────────────────────────────
function getToken()  { return localStorage.getItem('pharma_token'); }
function getUser()   {
    const u = localStorage.getItem('pharma_user');
    return u ? JSON.parse(u) : null;
}
function isLoggedIn() { return !!getToken(); }

function requireAuth() {
    if (!isLoggedIn()) { window.location.href = 'login.html'; }
}

function logout() {
    const user = getUser();
    if (user) {
        fetch(`${API}/auth/logout`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ userId: user.id })
        }).catch(() => {});
    }
    localStorage.removeItem('pharma_token');
    localStorage.removeItem('pharma_user');
    window.location.href = 'login.html';
}

// ── Fetch wrapper ────────────────────────────────────────────
async function apiFetch(endpoint, options = {}) {
    const token = getToken();
    const headers = { 'Content-Type': 'application/json', ...(options.headers || {}) };
    if (token) headers['Authorization'] = `Bearer ${token}`;
    try {
        const res = await fetch(`${API}${endpoint}`, { ...options, headers });
        const data = await res.json();
        if (!res.ok && res.status === 401 && endpoint !== '/auth/login') { 
            logout(); 
            return; 
        }
        return data;
    } catch (error) {
        console.error('Fetch error:', error);
        return { success: false, message: 'Network error. Please try again later.' };
    }
}

// ── Toast notifications ──────────────────────────────────────
function showToast(message, type = 'success') {
    let container = document.getElementById('toast-container');
    if (!container) {
        container = document.createElement('div');
        container.id = 'toast-container';
        container.className = 'toast-container';
        document.body.appendChild(container);
    }
    const icons = { success: '✅', error: '❌', warning: '⚠️', info: 'ℹ️' };
    const toast = document.createElement('div');
    toast.className = `toast ${type !== 'success' ? type : ''}`;
    toast.innerHTML = `<span>${icons[type] || '🔔'}</span><span>${message}</span>`;
    container.appendChild(toast);
    setTimeout(() => { toast.style.opacity = '0'; toast.style.transform = 'translateX(120%)'; toast.style.transition = '.3s'; setTimeout(() => toast.remove(), 300); }, 4000);
}

// ── Modal helpers ────────────────────────────────────────────
function openModal(id)  { document.getElementById(id).classList.add('open'); }
function closeModal(id) { document.getElementById(id).classList.remove('open'); }

// ── Sidebar user init ────────────────────────────────────────
function initSidebar() {
    const user = getUser();
    if (!user) return;
    const el = document.getElementById('sidebar-username');
    const rl = document.getElementById('sidebar-role');
    const av = document.getElementById('sidebar-avatar');
    if (el) el.textContent = user.name;
    if (rl) rl.textContent = user.role.charAt(0).toUpperCase() + user.role.slice(1);
    if (av) av.textContent = user.name.charAt(0).toUpperCase();
    // Highlight active nav link
    const path = window.location.pathname.split('/').pop();
    document.querySelectorAll('.nav-link').forEach(a => {
        if (a.getAttribute('href') === path) a.classList.add('active');
    });
}

// ── Format helpers ───────────────────────────────────────────
function formatCurrency(v) { return '₹' + Number(v).toFixed(2); }
function formatDate(d)     { return d ? new Date(d).toLocaleDateString('en-IN') : '-'; }
function daysUntil(d)      { return Math.ceil((new Date(d) - new Date()) / 86400000); }

// ── Debounce ─────────────────────────────────────────────────
function debounce(fn, ms = 300) {
    let timer;
    return (...args) => { clearTimeout(timer); timer = setTimeout(() => fn(...args), ms); };
}

// ── Loading spinner ──────────────────────────────────────────
function showLoading(containerId) {
    const el = document.getElementById(containerId);
    if (el) el.innerHTML = '<div class="loading"><i class="fas fa-spinner"></i>Loading data...</div>';
}

// ── Print invoice helper ─────────────────────────────────────
function printInvoice(html) {
    const w = window.open('', '', 'width=500,height=600');
    w.document.write('<html><body>' + html + '</body></html>');
    w.document.close();
    w.print();
}

// ── Theme Management ─────────────────────────────────────────
function initTheme() {
    const saved = localStorage.getItem('pharma_theme');
    if (saved) {
        document.documentElement.setAttribute('data-theme', saved);
    } else if (window.matchMedia('(prefers-color-scheme: dark)').matches) {
        document.documentElement.setAttribute('data-theme', 'dark');
    } else {
        document.documentElement.setAttribute('data-theme', 'light');
    }
}

function toggleTheme() {
    const current = document.documentElement.getAttribute('data-theme') || 'light';
    const next = current === 'light' ? 'dark' : 'light';
    document.documentElement.setAttribute('data-theme', next);
    localStorage.setItem('pharma_theme', next);
}

initTheme();
