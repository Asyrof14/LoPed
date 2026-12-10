import { useEffect, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { ImagePlus, Link2, Trash2 } from 'lucide-react';
import AuthPromptBanner from '../components/AuthPromptBanner';
import { useAuth } from '../context/AuthContext';
import { lopedApi, uploadPosterToCloudinary } from '../api/lopedApi';
import { toApiDateTime, toDateTimeLocal } from '../utils/formatters';

export default function CompetitionFormPage() {
  const { id } = useParams();
  const isEdit = Boolean(id);
  const navigate = useNavigate();
  const { isAuthenticated } = useAuth();

  const [categories, setCategories] = useState([]);
  const [judul, setJudul] = useState('');
  const [deskripsi, setDeskripsi] = useState('');
  const [kategoriId, setKategoriId] = useState('');
  const [penyelenggara, setPenyelenggara] = useState('');
  const [tanggalBuka, setTanggalBuka] = useState('');
  const [tanggalTutup, setTanggalTutup] = useState('');
  const [kuota, setKuota] = useState('');
  const [status, setStatus] = useState('terbit');
  const [posters, setPosters] = useState([]);
  const [posterUrlInput, setPosterUrlInput] = useState('');

  const [loadingInit, setLoadingInit] = useState(isEdit);
  const [uploadingPoster, setUploadingPoster] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [fieldErrors, setFieldErrors] = useState({});
  const [generalError, setGeneralError] = useState(null);

  useEffect(() => {
    if (!isAuthenticated) return;
    let cancelled = false;

    const loadData = async () => {
      try {
        const cats = await lopedApi.getCategories();
        if (!cancelled) {
          setCategories(cats);
          if (!isEdit && cats.length > 0) {
            setKategoriId((prev) => prev || String(cats[0].id));
          }
        }

        if (isEdit && id) {
          const detail = await lopedApi.getCompetition(id);
          if (cancelled) return;
          setJudul(detail.judul || '');
          setDeskripsi(detail.deskripsi || '');
          setKategoriId(detail.kategori?.id ? String(detail.kategori.id) : '');
          setPenyelenggara(detail.penyelenggara || '');
          setTanggalBuka(toDateTimeLocal(detail.tanggal_buka));
          setTanggalTutup(toDateTimeLocal(detail.tanggal_tutup));
          setKuota(detail.kuota != null ? String(detail.kuota) : '');
          setStatus(detail.status || 'terbit');
          setPosters(Array.isArray(detail.gambar) ? detail.gambar : []);
        }
      } catch (err) {
        if (!cancelled) {
          setGeneralError(err.message || 'Gagal memuat data formulir.');
        }
      } finally {
        if (!cancelled) setLoadingInit(false);
      }
    };

    loadData();
    return () => {
      cancelled = true;
    };
  }, [isAuthenticated, isEdit, id]);

  const handleFileUpload = async (e) => {
    const files = Array.from(e.target.files || []);
    e.target.value = '';
    if (files.length === 0) return;

    const remaining = 5 - posters.length;
    if (remaining <= 0) {
      setFieldErrors((prev) => ({ ...prev, gambar: 'Maksimal 5 poster lomba.' }));
      return;
    }

    const selected = files.slice(0, remaining);
    setUploadingPoster(true);
    setGeneralError(null);
    try {
      const urls = await Promise.all(selected.map(uploadPosterToCloudinary));
      setPosters((prev) => [...prev, ...urls]);
    } catch (err) {
      setGeneralError(err.message || 'Gagal mengunggah gambar.');
    } finally {
      setUploadingPoster(false);
    }
  };

  const handleAddPosterUrl = () => {
    const url = posterUrlInput.trim();
    if (!url) return;
    if (posters.length >= 5) {
      setFieldErrors((prev) => ({ ...prev, gambar: 'Maksimal 5 poster lomba.' }));
      return;
    }
    setPosters((prev) => [...prev, url]);
    setPosterUrlInput('');
  };

  const handleRemovePoster = (index) => {
    setPosters((prev) => prev.filter((_, i) => i !== index));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setSubmitting(true);
    setFieldErrors({});
    setGeneralError(null);

    const payload = {
      judul: judul.trim(),
      deskripsi: deskripsi.trim(),
      kategori_id: kategoriId ? Number(kategoriId) : null,
      penyelenggara: penyelenggara.trim() || null,
      tanggal_buka: toApiDateTime(tanggalBuka),
      tanggal_tutup: toApiDateTime(tanggalTutup),
      kuota: kuota.trim() === '' ? null : Number(kuota),
      gambar: posters,
      status,
    };

    try {
      const saved = isEdit
        ? await lopedApi.updateCompetition(id, payload)
        : await lopedApi.createCompetition(payload);
      navigate(`/competitions/${saved.id}`);
    } catch (err) {
      setFieldErrors(err.fieldErrors || {});
      setGeneralError(err.message || 'Gagal menyimpan lomba.');
    } finally {
      setSubmitting(false);
    }
  };

  const pillInputClass =
    'h-16 w-full rounded-full border border-black bg-white px-7 text-lg text-black placeholder:text-[#777777] focus:border-[#fab34a] focus:outline-none focus:ring-2 focus:ring-[#fab34a]/50 dark:border-white/25 dark:bg-[#1b1d21] dark:text-white dark:placeholder:text-[#9ca3af]';

  if (!isAuthenticated) {
    return (
      <main className="mx-auto max-w-[1440px] px-5 pb-20 pt-10 sm:px-8 lg:px-12">
        <AuthPromptBanner
          title="Masuk untuk membuat lomba"
          description="Kamu harus Sign In terlebih dahulu sebelum memposting atau mengedit lomba."
        />
      </main>
    );
  }

  return (
    <main className="mx-auto max-w-[760px] px-5 pb-24 pt-10 sm:px-8 lg:pt-14">
      <div className="mb-8 text-center">
        <h1 className="font-display text-3xl font-medium text-black sm:text-[42px] dark:text-white">
          {isEdit ? 'Edit Competition' : 'Create New Competition'}
        </h1>
      </div>

      {loadingInit ? (
        <div className="space-y-6 animate-pulse">
          {Array.from({ length: 5 }).map((_, i) => (
            <div
              key={i}
              className="h-16 rounded-full bg-[#ebebeb] dark:bg-[#272a30]"
            />
          ))}
        </div>
      ) : (
        <form onSubmit={handleSubmit} className="space-y-6">
          {generalError && (
            <div className="rounded-2xl border border-red-200 bg-red-50 px-5 py-4 text-sm text-red-700 dark:border-red-500/30 dark:bg-red-500/10 dark:text-red-300">
              {generalError}
            </div>
          )}

          <div>
            <label className="mb-2.5 block pl-4 text-xl font-normal text-black sm:text-2xl dark:text-white">
              Title
            </label>
            <input
              type="text"
              value={judul}
              onChange={(e) => setJudul(e.target.value)}
              placeholder="Title"
              required
              className={pillInputClass}
            />
            {fieldErrors.judul && (
              <p className="mt-1.5 pl-4 text-sm text-red-600 dark:text-red-400">
                {fieldErrors.judul}
              </p>
            )}
          </div>

          <div>
            <label className="mb-2.5 block pl-4 text-xl font-normal text-black sm:text-2xl dark:text-white">
              Description
            </label>
            <textarea
              rows={4}
              value={deskripsi}
              onChange={(e) => setDeskripsi(e.target.value)}
              placeholder="Description"
              required
              className="w-full rounded-[32px] border border-black bg-white px-7 py-5 text-lg text-black placeholder:text-[#777777] focus:border-[#fab34a] focus:outline-none focus:ring-2 focus:ring-[#fab34a]/50 dark:border-white/25 dark:bg-[#1b1d21] dark:text-white dark:placeholder:text-[#9ca3af]"
            />
            {fieldErrors.deskripsi && (
              <p className="mt-1.5 pl-4 text-sm text-red-600 dark:text-red-400">
                {fieldErrors.deskripsi}
              </p>
            )}
          </div>

          <div className="grid grid-cols-1 gap-6 sm:grid-cols-2">
            <div>
              <label className="mb-2.5 block pl-4 text-xl font-normal text-black sm:text-2xl dark:text-white">
                Category
              </label>
              <select
                value={kategoriId}
                onChange={(e) => setKategoriId(e.target.value)}
                required
                className={pillInputClass}
              >
                <option value="">Category</option>
                {categories.map((cat) => (
                  <option key={cat.id} value={cat.id}>
                    {cat.nama}
                  </option>
                ))}
              </select>
              {fieldErrors.kategori_id && (
                <p className="mt-1.5 pl-4 text-sm text-red-600 dark:text-red-400">
                  {fieldErrors.kategori_id}
                </p>
              )}
            </div>

            <div>
              <label className="mb-2.5 block pl-4 text-xl font-normal text-black sm:text-2xl dark:text-white">
                Organizer
              </label>
              <input
                type="text"
                value={penyelenggara}
                onChange={(e) => setPenyelenggara(e.target.value)}
                placeholder="Optional (default: your name)"
                className={pillInputClass}
              />
              {fieldErrors.penyelenggara && (
                <p className="mt-1.5 pl-4 text-sm text-red-600 dark:text-red-400">
                  {fieldErrors.penyelenggara}
                </p>
              )}
            </div>
          </div>

          <div className="grid grid-cols-1 gap-6 sm:grid-cols-2">
            <div>
              <label className="mb-2.5 block pl-4 text-xl font-normal text-black sm:text-2xl dark:text-white">
                Open
              </label>
              <input
                type="datetime-local"
                value={tanggalBuka}
                onChange={(e) => setTanggalBuka(e.target.value)}
                required
                className="h-16 w-full rounded-full border border-black bg-white px-7 text-base text-black focus:border-[#fab34a] focus:outline-none focus:ring-2 focus:ring-[#fab34a]/50 dark:border-white/25 dark:bg-[#1b1d21] dark:text-white"
              />
              {fieldErrors.tanggal_buka && (
                <p className="mt-1.5 pl-4 text-sm text-red-600 dark:text-red-400">
                  {fieldErrors.tanggal_buka}
                </p>
              )}
            </div>

            <div>
              <label className="mb-2.5 block pl-4 text-xl font-normal text-black sm:text-2xl dark:text-white">
                Close
              </label>
              <input
                type="datetime-local"
                value={tanggalTutup}
                onChange={(e) => setTanggalTutup(e.target.value)}
                required
                className="h-16 w-full rounded-full border border-black bg-white px-7 text-base text-black focus:border-[#fab34a] focus:outline-none focus:ring-2 focus:ring-[#fab34a]/50 dark:border-white/25 dark:bg-[#1b1d21] dark:text-white"
              />
              {fieldErrors.tanggal_tutup && (
                <p className="mt-1.5 pl-4 text-sm text-red-600 dark:text-red-400">
                  {fieldErrors.tanggal_tutup}
                </p>
              )}
            </div>
          </div>

          <div className="grid grid-cols-1 gap-6 sm:grid-cols-2">
            <div>
              <label className="mb-2.5 block pl-4 text-xl font-normal text-black sm:text-2xl dark:text-white">
                Quota
              </label>
              <input
                type="number"
                min={1}
                value={kuota}
                onChange={(e) => setKuota(e.target.value)}
                placeholder="Quota (blank if unlimited)"
                className={pillInputClass}
              />
              {fieldErrors.kuota && (
                <p className="mt-1.5 pl-4 text-sm text-red-600 dark:text-red-400">
                  {fieldErrors.kuota}
                </p>
              )}
            </div>

            <div>
              <label className="mb-2.5 block pl-4 text-xl font-normal text-black sm:text-2xl dark:text-white">
                Publish Status
              </label>
              <select
                value={status}
                onChange={(e) => setStatus(e.target.value)}
                className={pillInputClass}
              >
                <option value="terbit">Terbit (Langsung Publish)</option>
                <option value="draft">Draft (Simpan Dulu)</option>
                {isEdit && <option value="ditutup">Ditutup</option>}
              </select>
            </div>
          </div>

          <div>
            <label className="mb-2.5 block pl-4 text-xl font-normal text-black sm:text-2xl dark:text-white">
              Posters ({posters.length}/5)
            </label>
            <div className="rounded-[28px] border border-black/25 p-5 dark:border-white/20 dark:bg-[#1b1d21]">
              <div className="flex flex-wrap items-center gap-3">
                <label className="inline-flex cursor-pointer items-center gap-2 rounded-full bg-[#ebebeb] px-5 py-2.5 text-sm font-medium text-black transition hover:bg-[#d9d9d9] dark:bg-[#272a30] dark:text-white dark:hover:bg-[#333740]">
                  <ImagePlus size={18} />
                  <span>
                    {uploadingPoster ? 'Uploading...' : 'Upload Poster'}
                  </span>
                  <input
                    type="file"
                    accept="image/*"
                    multiple
                    disabled={uploadingPoster || posters.length >= 5}
                    onChange={handleFileUpload}
                    className="hidden"
                  />
                </label>

                <div className="flex flex-1 items-center gap-2">
                  <div className="flex flex-1 items-center gap-2 rounded-full border border-black/20 px-4 py-2 dark:border-white/20">
                    <Link2
                      size={16}
                      className="shrink-0 text-[#777777] dark:text-[#9ca3af]"
                    />
                    <input
                      type="url"
                      value={posterUrlInput}
                      onChange={(e) => setPosterUrlInput(e.target.value)}
                      placeholder="atau tempel URL gambar (https://...)"
                      className="w-full bg-transparent text-sm text-black placeholder:text-[#777777] focus:outline-none dark:text-white dark:placeholder:text-[#9ca3af]"
                    />
                  </div>
                  <button
                    type="button"
                    onClick={handleAddPosterUrl}
                    disabled={posters.length >= 5 || !posterUrlInput.trim()}
                    className="cursor-pointer rounded-full bg-[#d9d9d9] px-4 py-2 text-sm font-medium text-black transition hover:bg-[#c8c8c8] disabled:cursor-not-allowed disabled:opacity-40 dark:bg-[#2f333b] dark:text-white dark:hover:bg-[#3c414b]"
                  >
                    Add URL
                  </button>
                </div>
              </div>

              {fieldErrors.gambar && (
                <p className="mt-2 text-sm text-red-600 dark:text-red-400">
                  {fieldErrors.gambar}
                </p>
              )}

              {posters.length > 0 && (
                <div className="mt-4 grid grid-cols-2 gap-3 sm:grid-cols-3">
                  {posters.map((url, idx) => (
                    <div
                      key={`${url}-${idx}`}
                      className="group relative aspect-[16/9] overflow-hidden rounded-xl bg-[#d9d9d9] dark:bg-[#272a30]"
                    >
                      <img
                        src={url}
                        alt={`Poster ${idx + 1}`}
                        className="h-full w-full object-cover"
                      />
                      <button
                        type="button"
                        onClick={() => handleRemovePoster(idx)}
                        aria-label="Hapus poster"
                        className="absolute right-2 top-2 flex h-7 w-7 cursor-pointer items-center justify-center rounded-full bg-black/70 text-white transition hover:bg-black"
                      >
                        <Trash2 size={14} />
                      </button>
                    </div>
                  ))}
                </div>
              )}
            </div>
          </div>

          <div className="pt-4">
            <button
              type="submit"
              disabled={submitting || uploadingPoster}
              className="h-[74px] w-full cursor-pointer rounded-full bg-[#fab34a] text-xl font-medium text-black transition hover:bg-[#e59d32] disabled:cursor-not-allowed disabled:opacity-60 sm:text-2xl"
            >
              {submitting
                ? 'Saving...'
                : isEdit
                  ? 'Save Changes'
                  : '+ Create New Competition'}
            </button>
            <div className="mt-4 text-center">
              <Link
                to={isEdit ? `/competitions/${id}` : '/my-competitions'}
                className="text-sm text-[#777777] hover:text-black dark:text-[#9ca3af] dark:hover:text-white"
              >
                Cancel
              </Link>
            </div>
          </div>
        </form>
      )}
    </main>
  );
}
