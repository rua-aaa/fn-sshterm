const BASE = import.meta.env.DEV ? '' : '';
const TOKEN_KEY = 'sshterm-token';

export function getToken() {
  try {
    return localStorage.getItem(TOKEN_KEY) || '';
  } catch {
    return '';
  }
}

export function setToken(t) {
  try {
    localStorage.setItem(TOKEN_KEY, t || '');
  } catch {}
}

/** Detect reverse-proxy / gateway prefix such as /app/sshterm */
export function apiBase() {
  if (import.meta.env.DEV) return '';
  const path = (location.pathname || '/').replace(/\/+$/, '');
  const m = path.match(/^(\/app\/sshterm)(?:\/|$)/);
  return m ? m[1] : '';
}

function request(url, options = {}) {
  const token = getToken();
  const headers = { 'Content-Type': 'application/json', ...(options.headers || {}) };
  if (token) headers.Authorization = `Bearer ${token}`;
  const qs =
    token && !url.includes('token=') ? `${url}${url.includes('?') ? '&' : '?'}token=${encodeURIComponent(token)}` : url;
  return fetch(BASE + apiBase() + qs, {
    ...options,
    headers,
  }).then(async (res) => {
    const text = await res.text();
    let data;
    try {
      data = text ? JSON.parse(text) : null;
    } catch {
      data = text;
    }
    if (!res.ok) {
      const message = (data && data.message) || res.statusText || '请求失败';
      const err = new Error(message);
      err.status = res.status;
      throw err;
    }
    return data;
  });
}

export function fetchProfiles() {
  return request('/api/profiles');
}

export function saveProfile(data) {
  return request('/api/profiles', {
    method: 'POST',
    body: JSON.stringify(data),
  });
}

export function deleteProfile(id) {
  return request(`/api/profiles/${id}`, { method: 'DELETE' });
}

/** 单条获取已保存凭据（列表接口已脱敏，连接时按需取） */
export function fetchSecret(id) {
  return request(`/api/profiles/${id}/secret`);
}

/** 令牌校验：成功返回 true，401 返回 false */
export async function checkToken() {
  try {
    await request('/api/auth', { method: 'POST' });
    return true;
  } catch (e) {
    if (e.status === 401) return false;
    throw e;
  }
}

export function fetchSelf() {
  return request('/api/self');
}

export function wsUrl() {
  const proto = location.protocol === 'https:' ? 'wss' : 'ws';
  const host = location.host || 'localhost:1070';
  const token = getToken();
  return `${proto}://${host}${apiBase()}/ws/ssh${token ? `?token=${encodeURIComponent(token)}` : ''}`;
}
