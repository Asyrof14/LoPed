/**
 * Parse backend 'YYYY-MM-DD HH:mm' or ISO string safely into a Date object.
 * @param {string|null|undefined} value
 * @returns {Date|null}
 */
export function parseApiDate(value) {
  if (!value || typeof value !== 'string') return null;
  const normalized = value.includes('T') ? value : value.replace(' ', 'T');
  const d = new Date(normalized);
  return Number.isNaN(d.getTime()) ? null : d;
}

/**
 * Convert backend 'YYYY-MM-DD HH:mm' to HTML datetime-local value ('YYYY-MM-DDTHH:mm').
 * @param {string|null|undefined} value
 */
export function toDateTimeLocal(value) {
  if (!value) return '';
  return value.replace(' ', 'T').slice(0, 16);
}

/**
 * Convert HTML datetime-local value ('YYYY-MM-DDTHH:mm') to backend format ('YYYY-MM-DD HH:mm').
 * @param {string} value
 */
export function toApiDateTime(value) {
  if (!value) return '';
  return value.replace('T', ' ').slice(0, 16);
}

/**
 * Format date string into readable Indonesian/numeric display (DD/MM/YYYY HH:mm).
 * @param {string|null|undefined} value
 */
export function formatDateDisplay(value) {
  const d = parseApiDate(value);
  if (!d) return value || '-';
  const dd = String(d.getDate()).padStart(2, '0');
  const mm = String(d.getMonth() + 1).padStart(2, '0');
  const yyyy = d.getFullYear();
  const hh = String(d.getHours()).padStart(2, '0');
  const min = String(d.getMinutes()).padStart(2, '0');
  return `${dd}/${mm}/${yyyy} ${hh}:${min}`;
}

export function isCompetitionOutsideSchedule(lomba) {
  const now = new Date();
  const openAt = parseApiDate(lomba?.tanggal_buka);
  const closeAt = parseApiDate(lomba?.tanggal_tutup);
  if (openAt && now < openAt) return true;
  if (closeAt && now > closeAt) return true;
  return false;
}

export function getStatusLabel(status) {
  switch (status) {
    case 'terbit':
      return 'Terbit';
    case 'draft':
      return 'Draft';
    case 'ditutup':
      return 'Ditutup';
    default:
      return status || '-';
  }
}

export function getQuotaDisplay(lomba) {
  if (lomba?.kuota == null) return '∞';
  if (lomba?.sisa_kuota != null) return String(lomba.sisa_kuota);
  return String(lomba.kuota);
}
