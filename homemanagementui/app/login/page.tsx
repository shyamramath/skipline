"use client";

import { useState } from "react";
import Image from "next/image";
import { APP_CONFIG } from "../config/app.config";
import { useAuth } from "../context/AuthContext";

const BASE_PATH = process.env.NEXT_PUBLIC_BASE_PATH || "";
const SERIF = "font-[Georgia,'Times_New_Roman',serif]";

export default function LoginPage() {
  const { login, isAuthenticated, isLoading } = useAuth();
  const [googleLoading, setGoogleLoading] = useState(false);

  if (!isLoading && isAuthenticated) {
    window.location.href = `${BASE_PATH}/dashboard`;
    return null;
  }

  function handleGoogleSignIn() {
    setGoogleLoading(true);
    login();
  }

  if (isLoading) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-zinc-50 dark:bg-zinc-950">
        <div className="h-8 w-8 animate-spin rounded-full border-4 border-zinc-300 border-t-zinc-900 dark:border-zinc-700 dark:border-t-zinc-100" />
      </div>
    );
  }

  // Only reached in the browser: the prerendered page always shows the loading state above
  const sessionExpired =
    new URLSearchParams(window.location.search).get("reason") === "session_expired";

  return (
    <div className="flex min-h-[calc(100vh-4rem)] bg-[#faf8f4] dark:bg-zinc-950">

      {/* Photo, on wide screens only */}
      <div className="relative hidden lg:block lg:w-1/2">
        <Image
          src={`${BASE_PATH}/handyman.jpg`}
          alt="A happy homeowner with a home services professional"
          fill
          priority
          sizes="50vw"
          className="object-cover object-[50%_15%]"
        />
        <div className="absolute inset-0 bg-gradient-to-t from-slate-900/90 via-slate-900/25 to-transparent" />
        <div className="absolute inset-x-0 bottom-0 p-12">
          <div className="mb-5 h-px w-16 bg-amber-200/80" />
          <p className={`${SERIF} text-4xl leading-tight text-white`}>Your home, our priority</p>
          <p className="mt-3 max-w-md text-slate-200">
            Home inspections and maintenance, all in one place.
          </p>
        </div>
      </div>

      {/* Login */}
      <div className="flex flex-1 items-center justify-center px-6 py-14">
        <div className="w-full max-w-md border border-stone-300 bg-white px-8 py-12 text-center shadow-sm sm:px-12 dark:border-zinc-700 dark:bg-zinc-900">
          <Image
            src={`${BASE_PATH}/logo.png`}
            alt={APP_CONFIG.name}
            width={72}
            height={72}
            className="mx-auto rounded-xl"
          />

          <h1 className={`${SERIF} mt-6 text-3xl text-slate-900 dark:text-zinc-100`}>Welcome</h1>
          <div className="mx-auto mt-4 h-px w-12 bg-amber-600/60" />
          <p className="mt-4 text-stone-600 dark:text-zinc-400">
            Log in to manage your home and inspections.
          </p>

          {sessionExpired && (
            <p
              role="status"
              className="mt-6 border border-amber-300 bg-amber-50 px-4 py-3 text-sm text-amber-900 dark:border-amber-800 dark:bg-amber-900/20 dark:text-amber-300"
            >
              Please log in to continue. Your session may have expired.
            </p>
          )}

          <button
            type="button"
            onClick={handleGoogleSignIn}
            disabled={googleLoading}
            className="mt-8 flex w-full items-center justify-center gap-3 rounded border border-slate-400 bg-white py-3.5 font-medium text-slate-900 transition-colors hover:border-slate-900 hover:bg-stone-50 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-slate-900 disabled:cursor-not-allowed disabled:opacity-50 dark:border-zinc-600 dark:bg-zinc-800 dark:text-zinc-100 dark:hover:border-zinc-400 dark:hover:bg-zinc-700 dark:focus-visible:outline-zinc-100"
          >
            {googleLoading ? (
              <span className="h-5 w-5 animate-spin rounded-full border-2 border-zinc-400 border-t-transparent" />
            ) : (
              <svg className="h-5 w-5" viewBox="0 0 24 24">
                <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" />
                <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" />
                <path fill="#FBBC05" d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z" />
                <path fill="#EA4335" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z" />
              </svg>
            )}
            {googleLoading ? "Logging in..." : "Continue with Google"}
          </button>

          <p className="mt-8 text-xs leading-relaxed text-stone-500 dark:text-zinc-400">
            By logging in, you agree to our{" "}
            <a href="#" className="underline hover:text-slate-900 dark:hover:text-zinc-200">Terms of Service</a>{" "}
            and{" "}
            <a href="#" className="underline hover:text-slate-900 dark:hover:text-zinc-200">Privacy Policy</a>.
          </p>
        </div>
      </div>
    </div>
  );
}
