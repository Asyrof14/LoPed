import { useCallback, useEffect, useRef, useState } from 'react';
import { Link, NavLink, useLocation, useNavigate } from 'react-router-dom';
import { Bell, LogOut, Menu, Moon, Sun, User, X } from 'lucide-react';
import searchIcon from '../assets/icons/search.svg';
import { useAuth } from '../context/AuthContext';
import { useTheme } from '../context/ThemeContext';
import { lopedApi } from '../api/lopedApi';
import { formatDateDisplay } from '../utils/formatters';

export default function Navbar() {
  const { user, isAuthenticated, logout } = useAuth();
  const { isDark, toggleTheme } = useTheme();
  const navigate = useNavigate();
  const location = useLocation();

  const [mobileOpen, setMobileOpen] = useState(false);
  const [notifOpen, setNotifOpen] = useState(false);
  const [profileOpen, setProfileOpen] = useState(false);

  const [notifications, setNotifications] = useState([]);
  const [unreadCount, setUnreadCount] = useState(0);
  const [notifSupported, setNotifSupported] = useState(true);
  const [notifLoading, setNotifLoading] = useState(false);

  const actionsRef = useRef(null);

  const searchParams = new URLSearchParams(location.search);
  const urlQuery = searchParams.get('q') || '';
  const [query, setQuery] = useState(urlQuery);

  useEffect(() => {
    setQuery(urlQuery);
  }, [urlQuery]);

  useEffect(() => {
    setMobileOpen(false);
    setNotifOpen(false);
    setProfileOpen(false);
  }, [location.pathname, location.search]);

  useEffect(() => {
    const handlePointerDown = (e) => {
      if (actionsRef.current && !actionsRef.current.contains(e.target)) {
        setNotifOpen(false);
        setProfileOpen(false);
      }
    };
    const handleKeyDown = (e) => {
      if (e.key === 'Escape') {
        setNotifOpen(false);
        setProfileOpen(false);
      }
    };
    document.addEventListener('mousedown', handlePointerDown);
    document.addEventListener('keydown', handleKeyDown);
    return () => {
      document.removeEventListener('mousedown', handlePointerDown);
      document.removeEventListener('keydown', handleKeyDown);
    };
  }, []);

  const loadNotifications = useCallback(async () => {
    if (!isAuthenticated) {
      setNotifications([]);
      setUnreadCount(0);
      return;
    }
    setNotifLoading(true);
    try {
      const res = await lopedApi.getNotifications();
      setNotifications(res.items);
      setUnreadCount(res.unreadCount);
      setNotifSupported(res.supported);
    } catch {
      // Keep navbar quiet if transient error occurs.
    } finally {
      setNotifLoading(false);
    }
  }, [isAuthenticated]);

  useEffect(() => {
    loadNotifications();
  }, [loadNotifications]);

  const handleToggleNotif = () => {
    const next = !notifOpen;
    setProfileOpen(false);
    setNotifOpen(next);
    if (next) {
      loadNotifications();
    }
  };

  const handleToggleProfile = () => {
    setNotifOpen(false);
    setProfileOpen((prev) => !prev);
  };

  const handleNotificationClick = async (item) => {
    const isUnread = !item.sudah_dibaca && !item.is_read && !item.dibaca_pada;
    if (isUnread) {
      setNotifications((prev) =>
        prev.map((n) =>
          n.id === item.id ? { ...n, sudah_dibaca: true, is_read: true } : n,
        ),
      );
      setUnreadCount((prev) => Math.max(0, prev - 1));
      try {
        await lopedApi.markNotificationRead(item.id);
      } catch {
        // Ignore silent failure on read sync.
      }
    }
    setNotifOpen(false);
    if (item.lomba_id) {
      navigate(`/competitions/${item.lomba_id}`);
    } else if (item.tipe === 'sertifikat') {
      navigate('/history');
    }
  };

  const handleMarkAllRead = async () => {
    setNotifications((prev) =>
      prev.map((n) => ({ ...n, sudah_dibaca: true, is_read: true })),
    );
    setUnreadCount(0);
    try {
      await lopedApi.markAllNotificationsRead();
    } catch {
      loadNotifications();
    }
  };

  const handleSearchSubmit = (e) => {
    e.preventDefault();
    const trimmed = query.trim();
    setMobileOpen(false);
    navigate(trimmed ? `/?q=${encodeURIComponent(trimmed)}` : '/');
  };

  const handleLogout = async () => {
    await logout();
    setMobileOpen(false);
    setProfileOpen(false);
    setNotifOpen(false);
    navigate('/login');
  };

  const userInitial = user?.nama?.charAt(0)?.toUpperCase() || 'U';

  const navLinkClass = ({ isActive }) =>
    `text-base lg:text-lg transition-colors whitespace-nowrap ${
      isActive
        ? 'font-semibold text-black underline decoration-[#fab34a] decoration-2 underline-offset-8 dark:text-white'
        : 'font-normal text-black/80 hover:text-black dark:text-white/75 dark:hover:text-white'
    }`;

  return (
    <header className="sticky top-0 z-40 border-b border-black/5 bg-white/95 backdrop-blur transition-colors dark:border-white/10 dark:bg-[#111214]/95">
      <div className="mx-auto flex max-w-[1440px] items-center justify-between gap-4 px-5 py-4 sm:px-8 lg:px-12">
        <div className="flex items-center gap-6 xl:gap-10">
          <Link
            to="/"
            className="font-display text-2xl font-black tracking-tight text-black sm:text-[32px] dark:text-white"
          >
            LOPED
          </Link>

          <nav className="hidden items-center gap-6 lg:flex xl:gap-8">
            <NavLink to="/" end className={navLinkClass}>
              Explore
            </NavLink>
            <NavLink to="/my-competitions" className={navLinkClass}>
              My Competition
            </NavLink>
            <NavLink to="/history" className={navLinkClass}>
              History
            </NavLink>
          </nav>
        </div>

        <div className="hidden flex-1 items-center justify-end gap-4 lg:flex xl:gap-5">
          <form
            onSubmit={handleSearchSubmit}
            className="flex h-12 w-full max-w-[340px] items-center gap-3 rounded-full bg-[#ebebeb] px-5 transition focus-within:ring-2 focus-within:ring-[#fab34a] dark:bg-[#272a30]"
          >
            <img
              src={searchIcon}
              alt=""
              width={20}
              height={20}
              className="shrink-0 opacity-80 dark:invert"
            />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search Competition..."
              aria-label="Search Competition"
              className="w-full bg-transparent text-sm font-light text-black placeholder:text-[#4f4f4f] focus:outline-none lg:text-base dark:text-white dark:placeholder:text-[#9ca3af]"
            />
          </form>

          <button
            type="button"
            onClick={toggleTheme}
            aria-label={isDark ? 'Aktifkan mode terang' : 'Aktifkan mode gelap'}
            title={isDark ? 'Mode Terang' : 'Mode Gelap'}
            className="flex h-11 w-11 shrink-0 cursor-pointer items-center justify-center rounded-full bg-[#ebebeb] text-black transition hover:bg-[#d9d9d9] dark:bg-[#272a30] dark:text-white dark:hover:bg-[#333740]"
          >
            {isDark ? <Sun size={19} /> : <Moon size={19} />}
          </button>

          {isAuthenticated ? (
            <div ref={actionsRef} className="relative flex items-center gap-3">
              {/* Notification Bell */}
              <div className="relative">
                <button
                  type="button"
                  onClick={handleToggleNotif}
                  aria-label="Notifikasi"
                  aria-expanded={notifOpen}
                  className="relative flex h-11 w-11 cursor-pointer items-center justify-center rounded-full bg-[#ebebeb] text-black transition hover:bg-[#d9d9d9] dark:bg-[#272a30] dark:text-white dark:hover:bg-[#333740]"
                >
                  <Bell size={20} />
                  {unreadCount > 0 && (
                    <span className="absolute -right-0.5 -top-0.5 flex h-5 min-w-[20px] items-center justify-center rounded-full bg-[#fab34a] px-1 text-[11px] font-bold text-black ring-2 ring-white dark:ring-[#111214]">
                      {unreadCount > 99 ? '99+' : unreadCount}
                    </span>
                  )}
                </button>

                {notifOpen && (
                  <div className="absolute right-0 mt-3 w-80 overflow-hidden rounded-3xl border border-black/10 bg-white shadow-xl dark:border-white/15 dark:bg-[#1b1d21]">
                    <div className="flex items-center justify-between border-b border-black/10 px-5 py-3.5 dark:border-white/10">
                      <span className="font-display text-sm font-semibold text-black dark:text-white">
                        Notifikasi
                      </span>
                      {unreadCount > 0 && (
                        <button
                          type="button"
                          onClick={handleMarkAllRead}
                          className="cursor-pointer text-xs font-medium text-black/70 underline hover:text-black dark:text-white/75 dark:hover:text-white"
                        >
                          Tandai semua dibaca
                        </button>
                      )}
                    </div>

                    <div className="max-h-80 overflow-y-auto">
                      {notifLoading ? (
                        <div className="space-y-3 p-5">
                          <div className="h-4 w-3/4 animate-pulse rounded bg-[#ebebeb] dark:bg-[#272a30]" />
                          <div className="h-4 w-1/2 animate-pulse rounded bg-[#ebebeb] dark:bg-[#272a30]" />
                        </div>
                      ) : !notifSupported ? (
                        <div className="px-5 py-8 text-center">
                          <p className="text-sm font-medium text-black dark:text-white">
                            Belum ada notifikasi
                          </p>
                          <p className="mt-1 text-xs text-[#777777] dark:text-[#9ca3af]">
                            Menunggu endpoint <code>/api/v1/notifikasi</code>{' '}
                            dari backend.
                          </p>
                        </div>
                      ) : notifications.length === 0 ? (
                        <div className="px-5 py-8 text-center">
                          <p className="text-sm text-[#777777] dark:text-[#9ca3af]">
                            Belum ada notifikasi baru.
                          </p>
                        </div>
                      ) : (
                        <ul className="divide-y divide-black/5 dark:divide-white/10">
                          {notifications.map((item) => {
                            const unread =
                              !item.sudah_dibaca &&
                              !item.is_read &&
                              !item.dibaca_pada;
                            return (
                              <li key={item.id}>
                                <button
                                  type="button"
                                  onClick={() => handleNotificationClick(item)}
                                  className={`w-full cursor-pointer px-5 py-3.5 text-left transition hover:bg-[#ebebeb]/60 dark:hover:bg-white/5 ${
                                    unread
                                      ? 'bg-[#fab34a]/10 dark:bg-[#fab34a]/15'
                                      : 'bg-white dark:bg-[#1b1d21]'
                                  }`}
                                >
                                  <div className="flex items-start justify-between gap-2">
                                    <p className="text-sm font-semibold text-black dark:text-white">
                                      {item.judul || 'Notifikasi'}
                                    </p>
                                    {unread && (
                                      <span className="mt-1.5 h-2 w-2 shrink-0 rounded-full bg-[#fab34a]" />
                                    )}
                                  </div>
                                  {item.pesan && (
                                    <p className="mt-0.5 line-clamp-2 text-xs text-[#4f4f4f] dark:text-[#b0b5bf]">
                                      {item.pesan}
                                    </p>
                                  )}
                                  {(item.created_at || item.tanggal) && (
                                    <p className="mt-1 text-[11px] text-[#777777] dark:text-[#9ca3af]">
                                      {item.created_at
                                        ? formatDateDisplay(item.created_at)
                                        : item.tanggal}
                                    </p>
                                  )}
                                </button>
                              </li>
                            );
                          })}
                        </ul>
                      )}
                    </div>
                  </div>
                )}
              </div>

              {/* Circular Profile Avatar */}
              <div className="relative">
                <button
                  type="button"
                  onClick={handleToggleProfile}
                  aria-label="Profil pengguna"
                  aria-expanded={profileOpen}
                  title={user?.nama || 'Profil'}
                  className="flex h-11 w-11 cursor-pointer items-center justify-center rounded-full bg-[#fab34a] text-base font-bold text-black ring-2 ring-black/5 transition hover:bg-[#e59d32] dark:ring-white/15"
                >
                  {userInitial}
                </button>

                {profileOpen && (
                  <div className="absolute right-0 mt-3 w-64 overflow-hidden rounded-3xl border border-black/10 bg-white shadow-xl dark:border-white/15 dark:bg-[#1b1d21]">
                    <div className="border-b border-black/10 px-5 py-4 dark:border-white/10">
                      <p className="truncate font-display text-sm font-semibold text-black dark:text-white">
                        {user?.nama}
                      </p>
                      <p className="truncate text-xs text-[#777777] dark:text-[#9ca3af]">
                        {user?.email}
                      </p>
                    </div>

                    <div className="p-2">
                      <Link
                        to="/my-competitions"
                        className="flex items-center gap-2.5 rounded-2xl px-3.5 py-2.5 text-sm text-black transition hover:bg-[#ebebeb] dark:text-white dark:hover:bg-white/10"
                      >
                        <User size={16} />
                        <span>My Competition</span>
                      </Link>
                      <button
                        type="button"
                        onClick={handleLogout}
                        className="flex w-full cursor-pointer items-center gap-2.5 rounded-2xl px-3.5 py-2.5 text-left text-sm font-medium text-red-600 transition hover:bg-red-50 dark:text-red-400 dark:hover:bg-red-500/10"
                      >
                        <LogOut size={16} />
                        <span>Sign Out</span>
                      </button>
                    </div>
                  </div>
                )}
              </div>
            </div>
          ) : (
            <div className="flex items-center gap-4">
              <Link
                to="/login"
                className="text-base font-normal text-black transition hover:text-black/70 whitespace-nowrap dark:text-white dark:hover:text-white/75"
              >
                Sign In
              </Link>
              <Link
                to="/register"
                className="rounded-full bg-[#d9d9d9] px-6 py-2.5 text-base font-normal text-black transition hover:bg-[#c8c8c8] whitespace-nowrap dark:bg-[#2f333b] dark:text-white dark:hover:bg-[#3c414b]"
              >
                Sign Up
              </Link>
            </div>
          )}
        </div>

        <div className="flex items-center gap-2 lg:hidden">
          <button
            type="button"
            onClick={toggleTheme}
            aria-label={isDark ? 'Aktifkan mode terang' : 'Aktifkan mode gelap'}
            className="flex h-10 w-10 items-center justify-center rounded-full bg-[#ebebeb] text-black dark:bg-[#272a30] dark:text-white"
          >
            {isDark ? <Sun size={18} /> : <Moon size={18} />}
          </button>
          <button
            type="button"
            onClick={() => setMobileOpen((prev) => !prev)}
            aria-label="Toggle Menu"
            className="flex h-10 w-10 items-center justify-center rounded-full bg-[#ebebeb] text-black dark:bg-[#272a30] dark:text-white"
          >
            {mobileOpen ? <X size={20} /> : <Menu size={20} />}
          </button>
        </div>
      </div>

      {mobileOpen && (
        <div className="border-t border-black/10 bg-white px-5 pb-5 pt-4 lg:hidden dark:border-white/10 dark:bg-[#111214]">
          <form
            onSubmit={handleSearchSubmit}
            className="mb-4 flex h-11 items-center gap-3 rounded-full bg-[#ebebeb] px-4 dark:bg-[#272a30]"
          >
            <img
              src={searchIcon}
              alt=""
              width={18}
              height={18}
              className="dark:invert"
            />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search Competition..."
              className="w-full bg-transparent text-sm text-black placeholder:text-[#4f4f4f] focus:outline-none dark:text-white dark:placeholder:text-[#9ca3af]"
            />
          </form>

          <nav className="flex flex-col gap-3">
            <NavLink
              to="/"
              end
              onClick={() => setMobileOpen(false)}
              className={navLinkClass}
            >
              Explore
            </NavLink>
            <NavLink
              to="/my-competitions"
              onClick={() => setMobileOpen(false)}
              className={navLinkClass}
            >
              My Competition
            </NavLink>
            <NavLink
              to="/history"
              onClick={() => setMobileOpen(false)}
              className={navLinkClass}
            >
              History
            </NavLink>
          </nav>

          <div className="mt-4 border-t border-black/10 pt-4 dark:border-white/10">
            {isAuthenticated ? (
              <div className="flex items-center justify-between gap-3">
                <div className="flex min-w-0 items-center gap-3">
                  <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-[#fab34a] text-sm font-bold text-black">
                    {userInitial}
                  </span>
                  <div className="min-w-0">
                    <p className="truncate text-sm font-semibold text-black dark:text-white">
                      {user?.nama}
                    </p>
                    <p className="truncate text-xs text-[#777777] dark:text-[#9ca3af]">
                      {user?.email}
                    </p>
                  </div>
                </div>
                <button
                  type="button"
                  onClick={handleLogout}
                  className="shrink-0 rounded-full bg-[#d9d9d9] px-5 py-2 text-sm font-medium text-black dark:bg-[#2f333b] dark:text-white"
                >
                  Sign Out
                </button>
              </div>
            ) : (
              <div className="flex items-center gap-3">
                <Link
                  to="/login"
                  onClick={() => setMobileOpen(false)}
                  className="flex-1 rounded-full border border-black py-2 text-center text-sm font-medium dark:border-white/30 dark:text-white"
                >
                  Sign In
                </Link>
                <Link
                  to="/register"
                  onClick={() => setMobileOpen(false)}
                  className="flex-1 rounded-full bg-[#d9d9d9] py-2 text-center text-sm font-medium dark:bg-[#2f333b] dark:text-white"
                >
                  Sign Up
                </Link>
              </div>
            )}
          </div>
        </div>
      )}
    </header>
  );
}
