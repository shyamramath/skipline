"use client";

import { useEffect } from "react";
import Link from "next/link";

interface InspectionSuccessProps {
  address: string;
  /** ISO date, e.g. 2027-01-05 */
  date: string;
  time: string;
  types: string[];
  email?: string;
}

const ICONS = {
  home: "M2.25 12l8.954-8.955c.44-.439 1.152-.439 1.591 0L21.75 12M4.5 9.75v10.125c0 .621.504 1.125 1.125 1.125H9.75v-4.875c0-.621.504-1.125 1.125-1.125h2.25c.621 0 1.125.504 1.125 1.125V21h4.125c.621 0 1.125-.504 1.125-1.125V9.75M8.25 21h8.25",
  calendar:
    "M6.75 3v2.25M17.25 3v2.25M3 18.75V7.5a2.25 2.25 0 012.25-2.25h13.5A2.25 2.25 0 0121 7.5v11.25m-18 0A2.25 2.25 0 005.25 21h13.5A2.25 2.25 0 0021 18.75m-18 0v-7.5A2.25 2.25 0 015.25 9h13.5A2.25 2.25 0 0121 11.25v7.5",
  clock: "M12 6v6h4.5m4.5 0a9 9 0 11-18 0 9 9 0 0118 0z",
  checklist: "M9 12.75L11.25 15 15 9.75M21 12a9 9 0 11-18 0 9 9 0 0118 0z",
  mail: "M21.75 6.75v10.5a2.25 2.25 0 01-2.25 2.25h-15a2.25 2.25 0 01-2.25-2.25V6.75m19.5 0A2.25 2.25 0 0019.5 4.5h-15a2.25 2.25 0 00-2.25 2.25m19.5 0l-9.75 6.75L2.25 6.75",
  check: "M4.5 12.75l6 6 9-13.5",
};

function Icon({ path, className }: { path: string; className: string }) {
  return (
    <svg className={className} fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={1.5} aria-hidden="true">
      <path strokeLinecap="round" strokeLinejoin="round" d={path} />
    </svg>
  );
}

export default function InspectionSuccess({ address, date, time, types, email }: InspectionSuccessProps) {
  // This replaces the long form in place, so the browser would otherwise stay scrolled down
  useEffect(() => {
    window.scrollTo(0, 0);
  }, []);

  const details = [
    { icon: ICONS.home, label: "Property", value: address },
    {
      icon: ICONS.calendar,
      label: "Date",
      // Without a time, the date would be read as UTC and could show the day before
      value: new Date(`${date}T00:00:00`).toLocaleDateString("en-US", {
        weekday: "long",
        month: "long",
        day: "numeric",
        year: "numeric",
      }),
    },
    { icon: ICONS.clock, label: "Arrival window", value: time },
    { icon: ICONS.checklist, label: "What we'll inspect", value: types.join(", ") },
  ];

  return (
    <div className="min-h-screen bg-zinc-50 dark:bg-zinc-950">
      <div className="mx-auto max-w-2xl px-6 py-12">
        <div className="rounded-2xl border border-zinc-200 bg-white p-8 shadow-sm dark:border-zinc-800 dark:bg-zinc-900">
          <div className="text-center" role="status">
            <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-green-100 dark:bg-green-900/30">
              <Icon path={ICONS.check} className="h-8 w-8 text-green-600 dark:text-green-400" />
            </div>
            <h1 className="mt-5 text-2xl font-bold text-zinc-900 dark:text-zinc-100">
              Your inspection is scheduled!
            </h1>
            <p className="mt-2 text-zinc-600 dark:text-zinc-400">
              Thank you for trusting us with your home. Here are your appointment details.
            </p>
          </div>

          <dl className="mt-8 divide-y divide-zinc-200 rounded-xl border border-zinc-200 dark:divide-zinc-800 dark:border-zinc-800">
            {details.map(({ icon, label, value }) => (
              <div key={label} className="flex items-center gap-4 p-4">
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-blue-100 dark:bg-blue-900/30">
                  <Icon path={icon} className="h-5 w-5 text-blue-600 dark:text-blue-400" />
                </div>
                <div className="min-w-0">
                  <dt className="text-sm text-zinc-500 dark:text-zinc-400">{label}</dt>
                  <dd className="break-words font-medium text-zinc-900 dark:text-zinc-100">{value}</dd>
                </div>
              </div>
            ))}
          </dl>

          {email && (
            <div className="mt-6 flex items-start gap-3 rounded-xl bg-blue-50 px-4 py-3 text-sm text-blue-800 dark:bg-blue-900/20 dark:text-blue-300">
              <Icon path={ICONS.mail} className="mt-0.5 h-5 w-5 shrink-0" />
              <p className="min-w-0 break-words">
                We&apos;re sending these details to <span className="font-medium">{email}</span>. If you don&apos;t
                see the email soon, please check your spam folder.
              </p>
            </div>
          )}

          <div className="mt-8 flex flex-col gap-3 sm:flex-row">
            <Link
              href="/schedule-inspection/view"
              className="flex-1 rounded-lg bg-zinc-900 py-2.5 text-center text-sm font-semibold text-white transition-colors hover:bg-zinc-800 dark:bg-zinc-100 dark:text-zinc-900 dark:hover:bg-zinc-200"
            >
              View My Inspections
            </Link>
            <Link
              href="/dashboard"
              className="flex-1 rounded-lg border border-zinc-300 bg-white py-2.5 text-center text-sm font-semibold text-zinc-700 transition-colors hover:bg-zinc-50 dark:border-zinc-700 dark:bg-zinc-800 dark:text-zinc-300 dark:hover:bg-zinc-700"
            >
              Go to Dashboard
            </Link>
          </div>

          <p className="mt-6 text-center text-sm text-zinc-500 dark:text-zinc-400">
            Need to make a change?{" "}
            <Link href="/contact" className="font-medium text-blue-600 hover:underline dark:text-blue-400">
              Contact us
            </Link>{" "}
            and we&apos;ll be happy to help.
          </p>
        </div>
      </div>
    </div>
  );
}
