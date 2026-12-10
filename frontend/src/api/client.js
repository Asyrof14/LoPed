const TOKEN_KEY = 'loped_token';
const USER_KEY = 'loped_user';

export const API_BASE_URL = (
  import.meta.env.VITE_API_BASE_URL || '/api/v1'
).replace(/\/+$/, '');

export class ApiError extends Error {
  /**
   * @param {object} params
   * @param {number|null} params.status
   * @param {string} params.code
   * @param {string} params.message
   * @param {Record<string, string>} params.fieldErrors
   */
  constructor({ status = null, code = 'ERROR', message, fieldErrors = {} }) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.code = code;
    this.fieldErrors = fieldErrors;
  }
}

export const tokenStorage = {
  getToken() {
    return localStorage.getItem(TOKEN_KEY);
  },
  getUser() {
    const raw = localStorage.getItem(USER_KEY);
    if (!raw) return null;
    try {
      return JSON.parse(raw);
    } catch {
      return null;
    }
  },
  setSession(token, user) {
    localStorage.setItem(TOKEN_KEY, token);
    localStorage.setItem(USER_KEY, JSON.stringify(user));
  },
  clear() {
    localStorage.removeItem(TOKEN_KEY);
    localStorage.removeItem(USER_KEY);
  },
};

let unauthorizedHandler = null;

export function setUnauthorizedHandler(fn) {
  unauthorizedHandler = fn;
}

/**
 * Normalize Laravel validation/business error payloads into fieldErrors and message.
 * @param {number} status
 * @param {any} payload
 */
function parseErrorPayload(status, payload) {
  if (!payload || typeof payload !== 'object') {
    return {
      code: 'ERROR',
      message: `Terjadi kesalahan pada server (${status}).`,
      fieldErrors: {},
    };
  }

  const fieldErrors = {};
  if (payload.errors && typeof payload.errors === 'object') {
    for (const [key, val] of Object.entries(payload.errors)) {
      if (Array.isArray(val) && val.length > 0) {
        fieldErrors[key] = String(val[0]);
      } else if (val != null) {
        fieldErrors[key] = String(val);
      }
    }
  }

  return {
    code: payload.code ? String(payload.code) : 'ERROR',
    message: payload.message
      ? String(payload.message)
      : `Permintaan gagal (${status}).`,
    fieldErrors,
  };
}

/**
 * Execute an HTTP request against the LoPed REST API.
 * @param {string} path
 * @param {object} [options]
 */
export async function apiRequest(path, options = {}) {
  const { method = 'GET', query, body, auth = true } = options;

  let url = `${API_BASE_URL}${path.startsWith('/') ? path : `/${path}`}`;
  if (query && typeof query === 'object') {
    const params = new URLSearchParams();
    for (const [key, value] of Object.entries(query)) {
      if (value !== undefined && value !== null && value !== '') {
        params.set(key, String(value));
      }
    }
    const qs = params.toString();
    if (qs) url += `?${qs}`;
  }

  const headers = {
    Accept: 'application/json',
  };

  const isFormData =
    typeof FormData !== 'undefined' && body instanceof FormData;

  if (body !== undefined && !isFormData) {
    headers['Content-Type'] = 'application/json';
  }

  if (auth) {
    const token = tokenStorage.getToken();
    if (token) {
      headers.Authorization = `Bearer ${token}`;
    }
  }

  let response;
  try {
    response = await fetch(url, {
      method,
      headers,
      body:
        body === undefined
          ? undefined
          : isFormData
            ? body
            : JSON.stringify(body),
    });
  } catch {
    throw new ApiError({
      status: null,
      code: 'NETWORK_ERROR',
      message: 'Tidak dapat terhubung ke server backend. Pastikan server API aktif.',
    });
  }

  let payload = null;
  const contentType = response.headers.get('content-type') || '';
  if (contentType.includes('application/json')) {
    payload = await response.json().catch(() => null);
  }

  if (!response.ok) {
    if (response.status === 401 && !path.includes('/auth/login')) {
      tokenStorage.clear();
      unauthorizedHandler?.();
    }
    const parsed = parseErrorPayload(response.status, payload);
    throw new ApiError({ status: response.status, ...parsed });
  }

  return payload;
}
