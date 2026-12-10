import { Link } from 'react-router-dom';
import personIcon from '../assets/icons/person.svg';
import { getQuotaDisplay, getStatusLabel } from '../utils/formatters';

const STATUS_BADGE_STYLES = {
  terbit:
    'bg-[#fab34a]/25 text-black border-[#fab34a] dark:bg-[#fab34a] dark:text-black',
  draft:
    'bg-white/90 text-[#4f4f4f] border-black/15 dark:bg-[#1b1d21]/90 dark:text-[#d1d5db] dark:border-white/20',
  ditutup: 'bg-black/80 text-white border-black',
};

export default function CompetitionCard({
  lomba,
  showStatus = false,
  extraBadge = null,
}) {
  const poster = Array.isArray(lomba.gambar) ? lomba.gambar[0] : null;
  const organizer = lomba.penyelenggara || lomba.pemosting?.nama || 'LoPed';
  const initial = organizer.charAt(0).toUpperCase();

  return (
    <Link
      to={`/competitions/${lomba.id}`}
      className="group block focus:outline-none"
    >
      <div className="relative aspect-[515/290] w-full overflow-hidden rounded-xl bg-[#d9d9d9] transition duration-200 group-hover:-translate-y-0.5 group-hover:shadow-md dark:bg-[#272a30] dark:group-hover:shadow-black/50">
        {poster ? (
          <img
            src={poster}
            alt={lomba.judul}
            loading="lazy"
            className="h-full w-full object-cover transition duration-300 group-hover:scale-[1.02]"
          />
        ) : (
          <div className="flex h-full w-full flex-col justify-between bg-[#d9d9d9] p-5 dark:bg-[#272a30]">
            <div className="flex items-center justify-between gap-2">
              {lomba.kategori?.nama && (
                <span className="rounded-full bg-white/80 px-3 py-1 text-xs font-medium text-black dark:bg-[#1b1d21]/85 dark:text-white">
                  {lomba.kategori.nama}
                </span>
              )}
            </div>
            <p className="line-clamp-2 font-display text-lg font-semibold text-black/75 dark:text-white/80">
              {lomba.judul}
            </p>
          </div>
        )}

        {(showStatus || extraBadge) && (
          <div className="absolute right-3 top-3 flex items-center gap-2">
            {extraBadge}
            {showStatus && (
              <span
                className={`rounded-full border px-3 py-1 text-xs font-semibold backdrop-blur ${
                  STATUS_BADGE_STYLES[lomba.status] || STATUS_BADGE_STYLES.draft
                }`}
              >
                {getStatusLabel(lomba.status)}
              </span>
            )}
          </div>
        )}
      </div>

      <div className="mt-3.5 flex items-center justify-between gap-3">
        <div className="flex min-w-0 items-center gap-3.5">
          <div
            title={organizer}
            className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-[#d9d9d9] text-sm font-semibold text-black dark:bg-[#2f333b] dark:text-white"
          >
            {initial}
          </div>
          <div className="min-w-0">
            <h3 className="truncate text-lg font-normal text-black group-hover:underline dark:text-white">
              {lomba.judul}
            </h3>
            <p className="truncate text-xs text-[#777777] dark:text-[#9ca3af]">
              {organizer}
              {lomba.kategori?.nama ? ` • ${lomba.kategori.nama}` : ''}
            </p>
          </div>
        </div>

        <div
          className="flex shrink-0 items-center gap-1.5 text-[#777777] dark:text-[#9ca3af]"
          title={
            lomba.kuota == null
              ? 'Kuota tanpa batas'
              : `Sisa kuota ${lomba.sisa_kuota ?? lomba.kuota} dari ${lomba.kuota}`
          }
        >
          <img
            src={personIcon}
            alt=""
            width={22}
            height={22}
            className="shrink-0 opacity-85 dark:invert dark:opacity-75"
          />
          <span className="text-lg font-normal text-[#777777] dark:text-[#9ca3af]">
            {getQuotaDisplay(lomba)}
          </span>
        </div>
      </div>
    </Link>
  );
}
