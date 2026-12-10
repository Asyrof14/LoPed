import { ApiError, apiRequest } from './client';

const CLOUD_NAME = import.meta.env.VITE_CLOUDINARY_CLOUD_NAME || 'wfhi0z7z';
const UPLOAD_PRESET =
  import.meta.env.VITE_CLOUDINARY_UPLOAD_PRESET || 'loped_preset';

export const lopedApi = {
  async login({ email, password }) {
    const res = await apiRequest('/auth/login', {
      method: 'POST',
      body: { email, password },
      auth: false,
    });
    return res.data;
  },

  async register({ nama, email, password, password_confirmation }) {
    const res = await apiRequest('/auth/register', {
      method: 'POST',
      body: { nama, email, password, password_confirmation },
      auth: false,
    });
    return res.data;
  },

  async logout() {
    return apiRequest('/auth/logout', { method: 'POST' });
  },

  async getCategories() {
    const res = await apiRequest('/kategori');
    return res.data ?? [];
  },

  async getCompetitions({ q, kategori_id, status, page = 1, per_page = 15 } = {}) {
    return apiRequest('/lomba', {
      query: { q, kategori_id, status, page, per_page },
    });
  },

  async getCompetition(id) {
    const res = await apiRequest(`/lomba/${id}`);
    return res.data;
  },

  async createCompetition(payload) {
    const res = await apiRequest('/lomba', {
      method: 'POST',
      body: payload,
    });
    return res.data;
  },

  async updateCompetition(id, payload) {
    const res = await apiRequest(`/lomba/${id}`, {
      method: 'PUT',
      body: payload,
    });
    return res.data;
  },

  async deleteCompetition(id) {
    return apiRequest(`/lomba/${id}`, {
      method: 'DELETE',
    });
  },

  async curateCompetition(id, status) {
    const res = await apiRequest(`/lomba/${id}/kurasi`, {
      method: 'PATCH',
      body: { status },
    });
    return res.data;
  },

  async registerForCompetition(id, catatan = '') {
    const res = await apiRequest(`/lomba/${id}/pendaftaran`, {
      method: 'POST',
      body: catatan.trim() ? { catatan: catatan.trim() } : {},
    });
    return res.data;
  },

  async getRegistrations({ lomba_id } = {}) {
    const res = await apiRequest('/pendaftaran', {
      query: { lomba_id },
    });
    return res.data ?? [];
  },

  async getCompetitionParticipants(lombaId) {
    const res = await apiRequest(`/lomba/${lombaId}/pendaftaran`);
    return res.data ?? [];
  },

  async uploadParticipantCertificate(pendaftaranId, { file = null, url = '' } = {}) {
    if (file) {
      const formData = new FormData();
      formData.append('sertifikat', file);
      const res = await apiRequest(`/pendaftaran/${pendaftaranId}/sertifikat`, {
        method: 'POST',
        body: formData,
      });
      return res.data;
    }

    const res = await apiRequest(`/pendaftaran/${pendaftaranId}/sertifikat`, {
      method: 'POST',
      body: { sertifikat_url: url.trim() },
    });
    return res.data;
  },

  async cancelRegistration(pendaftaranId) {
    const res = await apiRequest(`/pendaftaran/${pendaftaranId}`, {
      method: 'DELETE',
    });
    return res.data;
  },

  async getNotifications() {
    try {
      const res = await apiRequest('/notifikasi');
      const rawData = res?.data;
      const items = Array.isArray(rawData)
        ? rawData
        : Array.isArray(rawData?.items)
          ? rawData.items
          : [];
      const unreadCount =
        typeof res?.unread_count === 'number'
          ? res.unread_count
          : typeof rawData?.unread_count === 'number'
            ? rawData.unread_count
            : items.filter((n) => !n.sudah_dibaca && !n.is_read && !n.dibaca_pada).length;

      return { items, unreadCount, supported: true };
    } catch (err) {
      if (err instanceof ApiError && err.status === 404) {
        return { items: [], unreadCount: 0, supported: false };
      }
      throw err;
    }
  },

  async markNotificationRead(id) {
    return apiRequest(`/notifikasi/${id}/baca`, {
      method: 'PATCH',
    });
  },

  async markAllNotificationsRead() {
    return apiRequest('/notifikasi/baca-semua', {
      method: 'PATCH',
    });
  },
};

/**
 * Upload a single image file to Cloudinary and return its secure URL.
 * Mirrors the mobile client's CloudinaryService configuration.
 * @param {File} file
 * @returns {Promise<string>}
 */
export async function uploadPosterToCloudinary(file) {
  const formData = new FormData();
  formData.append('file', file);
  formData.append('upload_preset', UPLOAD_PRESET);

  const response = await fetch(
    `https://api.cloudinary.com/v1_1/${CLOUD_NAME}/image/upload`,
    {
      method: 'POST',
      body: formData,
    },
  );

  if (!response.ok) {
    throw new Error(`Gagal mengunggah poster (${file.name}).`);
  }

  const data = await response.json();
  if (!data?.secure_url) {
    throw new Error('Respons upload gambar tidak valid.');
  }
  return data.secure_url;
}
