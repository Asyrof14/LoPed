import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from 'react';
import { setUnauthorizedHandler, tokenStorage } from '../api/client';
import { lopedApi } from '../api/lopedApi';

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [token, setToken] = useState(() => tokenStorage.getToken());
  const [user, setUser] = useState(() => tokenStorage.getUser());
  const [authNotice, setAuthNotice] = useState(null);

  useEffect(() => {
    setUnauthorizedHandler(() => {
      setToken(null);
      setUser(null);
      setAuthNotice('Sesi login telah berakhir. Silakan Sign In kembali.');
    });
    return () => setUnauthorizedHandler(null);
  }, []);

  const login = useCallback(async (credentials) => {
    const data = await lopedApi.login(credentials);
    tokenStorage.setSession(data.token, data.user);
    setToken(data.token);
    setUser(data.user);
    setAuthNotice(null);
    return data.user;
  }, []);

  const register = useCallback(async (payload) => {
    const data = await lopedApi.register(payload);
    tokenStorage.setSession(data.token, data.user);
    setToken(data.token);
    setUser(data.user);
    setAuthNotice(null);
    return data.user;
  }, []);

  const logout = useCallback(async () => {
    try {
      if (tokenStorage.getToken()) {
        await lopedApi.logout();
      }
    } catch {
      // Clear local session even if server token already expired.
    } finally {
      tokenStorage.clear();
      setToken(null);
      setUser(null);
    }
  }, []);

  const clearAuthNotice = useCallback(() => setAuthNotice(null), []);

  const value = useMemo(
    () => ({
      token,
      user,
      isAuthenticated: Boolean(token && user),
      authNotice,
      clearAuthNotice,
      login,
      register,
      logout,
    }),
    [token, user, authNotice, clearAuthNotice, login, register, logout],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error('useAuth must be used within AuthProvider');
  }
  return ctx;
}
