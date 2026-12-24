"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { APP_CONFIG } from "../config/app.config";
import { caughtErrorMessage, GENERIC_ERROR } from "../lib/errorMessage";

const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:8080";
const GOOGLE_PLACE_ID = "ChIJocAoamrTRIYR3ZABCKuasGA";
const GOOGLE_REVIEWS_URL = `https://www.google.com/maps/search/?api=1&query=ANeighbour&query_place_id=${GOOGLE_PLACE_ID}`;
const GOOGLE_MAPS_URL = `https://www.google.com/maps/place/?q=place_id:${GOOGLE_PLACE_ID}`;

interface GoogleReview {
  author_name: string;
  rating: number;
  relative_time_description: string;
  text: string;
  profile_photo_url?: string;
}

interface PlacesResult {
  rating?: number;
  user_ratings_total?: number;
  reviews?: GoogleReview[];
}

interface PlacesResponse {
  result?: PlacesResult;
  status?: string;
  error?: string;
}

function StarRating({ rating, size = "md" }: { rating: number; size?: "sm" | "md" | "lg" }) {
  const sizeClasses = { sm: "h-4 w-4", md: "h-5 w-5", lg: "h-6 w-6" };
  return (
    <div className="flex items-center gap-0.5">
      {[1, 2, 3, 4, 5].map((star) => (
        <svg
          key={star}
          className={`${sizeClasses[size]} ${star <= rating ? "text-yellow-400" : "text-zinc-300 dark:text-zinc-600"}`}
          fill="currentColor"
          viewBox="0 0 20 20"
        >
          <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z" />
        </svg>
      ))}
    </div>
  );
}

const GoogleLogo = () => (
  <svg className="h-4 w-4" viewBox="0 0 24 24">
    <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" />
    <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" />
    <path fill="#FBBC05" d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z" />
    <path fill="#EA4335" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z" />
  </svg>
);

function ReviewCard({ review }: { review: GoogleReview }) {
  const initials = review.author_name?.charAt(0)?.toUpperCase() || "G";
  return (
    <div className="rounded-xl border border-zinc-200 bg-white p-6 dark:border-zinc-800 dark:bg-zinc-900">
      <div className="flex items-start justify-between">
        <div className="flex items-center gap-3">
          {review.profile_photo_url ? (
            <img
              src={review.profile_photo_url}
              alt={review.author_name}
              className="h-10 w-10 rounded-full object-cover"
              referrerPolicy="no-referrer"
            />
          ) : (
            <div className="flex h-10 w-10 items-center justify-center rounded-full bg-blue-100 text-sm font-semibold text-blue-600 dark:bg-blue-900/30 dark:text-blue-400">
              {initials}
            </div>
          )}
          <div>
            <p className="font-semibold text-zinc-900 dark:text-zinc-100">{review.author_name}</p>
            <p className="text-sm text-zinc-500 dark:text-zinc-400">{review.relative_time_description}</p>
          </div>
        </div>
        <StarRating rating={review.rating} size="sm" />
      </div>
      {review.text && (
        <p className="mt-4 text-zinc-600 dark:text-zinc-400">{review.text}</p>
      )}
      <div className="mt-4 flex items-center gap-2 text-xs text-zinc-400 dark:text-zinc-500">
        <GoogleLogo />
        <span>Posted on Google</span>
      </div>
    </div>
  );
}

export default function ReviewsPage() {
  const [data, setData] = useState<PlacesResult | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    fetch(`${API_BASE_URL}/api/reviews/google`)
      .then((res) => res.json())
      .then((json: PlacesResponse) => {
        if (json.error || json.status === "REQUEST_DENIED" || !json.result) {
          console.error("Google reviews error:", json.error || json.status);
          throw new Error(GENERIC_ERROR);
        }
        setData(json.result);
      })
      .catch((err) => setError(caughtErrorMessage(err)))
      .finally(() => setLoading(false));
  }, []);

  const average = data?.rating ?? 0;
  const total = data?.user_ratings_total ?? 0;
  const reviews = data?.reviews ?? [];

  // Build distribution from fetched reviews
  const distribution = [5, 4, 3, 2, 1].map((stars) => ({
    stars,
    count: reviews.filter((r) => r.rating === stars).length,
  }));

  return (
    <div className="min-h-screen bg-zinc-50 dark:bg-zinc-950">
      {/* Hero */}
      <section className="border-b border-zinc-200 bg-white dark:border-zinc-800 dark:bg-zinc-900">
        <div className="mx-auto max-w-4xl px-6 py-16 text-center">
          <h1 className="text-4xl font-bold text-zinc-900 dark:text-zinc-100 md:text-5xl">
            Customer Reviews
          </h1>
          <p className="mt-4 text-lg text-zinc-600 dark:text-zinc-400">
            See what our customers are saying about {APP_CONFIG.name}
          </p>
        </div>
      </section>

      <main className="mx-auto max-w-4xl px-6 py-12">

        {/* Loading */}
        {loading && (
          <div className="flex items-center justify-center py-20">
            <div className="h-8 w-8 animate-spin rounded-full border-4 border-zinc-300 border-t-zinc-900 dark:border-zinc-700 dark:border-t-zinc-100" />
          </div>
        )}

        {/* Error */}
        {!loading && error && (
          <div className="mb-8 rounded-lg bg-red-50 p-4 text-sm text-red-600 dark:bg-red-900/20 dark:text-red-400">
            Could not load reviews: {error}
          </div>
        )}

        {!loading && (
          <>
            {/* Rating Summary */}
            <section className="mb-12">
              <div className="rounded-2xl border border-zinc-200 bg-white p-8 dark:border-zinc-800 dark:bg-zinc-900">
                <div className="flex flex-col items-center gap-8 md:flex-row md:justify-between">
                  {/* Overall Rating */}
                  <div className="text-center md:text-left">
                    <div className="flex items-center justify-center gap-2 md:justify-start">
                      <span className="text-5xl font-bold text-zinc-900 dark:text-zinc-100">
                        {average ? average.toFixed(1) : "—"}
                      </span>
                      <div className="flex flex-col items-start">
                        <StarRating rating={Math.round(average)} size="lg" />
                        <span className="mt-1 text-sm text-zinc-500 dark:text-zinc-400">
                          {total > 0 ? `${total.toLocaleString()} reviews` : "No reviews yet"}
                        </span>
                      </div>
                    </div>
                    <div className="mt-4 flex items-center justify-center gap-2 md:justify-start">
                      <GoogleLogo />
                      <span className="text-sm font-medium text-zinc-600 dark:text-zinc-400">
                        Google Reviews
                      </span>
                    </div>
                  </div>

                  {/* Distribution (from fetched reviews) */}
                  {reviews.length > 0 && (
                    <div className="w-full max-w-xs space-y-2">
                      {distribution.map((item) => (
                        <div key={item.stars} className="flex items-center gap-2">
                          <span className="w-3 text-sm text-zinc-600 dark:text-zinc-400">{item.stars}</span>
                          <svg className="h-4 w-4 text-yellow-400" fill="currentColor" viewBox="0 0 20 20">
                            <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z" />
                          </svg>
                          <div className="h-2 flex-1 overflow-hidden rounded-full bg-zinc-200 dark:bg-zinc-700">
                            <div
                              className="h-full rounded-full bg-yellow-400"
                              style={{ width: reviews.length > 0 ? `${(item.count / reviews.length) * 100}%` : "0%" }}
                            />
                          </div>
                          <span className="w-6 text-right text-sm text-zinc-500 dark:text-zinc-400">{item.count}</span>
                        </div>
                      ))}
                    </div>
                  )}

                  {/* Leave Review */}
                  <div className="flex flex-col items-center gap-3">
                    <a
                      href={GOOGLE_REVIEWS_URL}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="flex items-center gap-2 rounded-lg bg-blue-600 px-6 py-3 font-semibold text-white transition-colors hover:bg-blue-700"
                    >
                      Leave a Review
                    </a>
                    <a
                      href={GOOGLE_MAPS_URL}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="text-sm text-blue-600 hover:underline dark:text-blue-400"
                    >
                      View on Google Maps
                    </a>
                  </div>
                </div>
              </div>
            </section>

            {/* Reviews Grid */}
            {reviews.length > 0 ? (
              <section className="mb-12">
                <h2 className="mb-6 text-2xl font-bold text-zinc-900 dark:text-zinc-100">
                  Recent Reviews
                </h2>
                <div className="grid gap-6 md:grid-cols-2">
                  {reviews.map((review, i) => (
                    <ReviewCard key={i} review={review} />
                  ))}
                </div>
              </section>
            ) : !error && (
              <div className="mb-12 rounded-xl border border-zinc-200 bg-white p-12 text-center dark:border-zinc-800 dark:bg-zinc-900">
                <p className="text-zinc-500 dark:text-zinc-400">No reviews available yet. Be the first to leave one!</p>
              </div>
            )}

            {/* View All */}
            <div className="mb-12 text-center">
              <a
                href={GOOGLE_MAPS_URL}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-2 rounded-lg border border-zinc-300 bg-white px-6 py-3 font-medium text-zinc-700 transition-colors hover:bg-zinc-50 dark:border-zinc-700 dark:bg-zinc-800 dark:text-zinc-300 dark:hover:bg-zinc-700"
              >
                View All Reviews on Google
                <svg className="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14" />
                </svg>
              </a>
            </div>

            {/* CTA */}
            <section className="rounded-2xl bg-gradient-to-r from-blue-600 to-blue-700 p-8 text-center text-white">
              <h2 className="text-2xl font-bold">Had a great experience?</h2>
              <p className="mt-2 text-blue-100">
                We&apos;d love to hear from you! Your review helps other homeowners find quality service.
              </p>
              <div className="mt-6 flex flex-col justify-center gap-4 sm:flex-row">
                <a
                  href={GOOGLE_REVIEWS_URL}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex items-center justify-center gap-2 rounded-lg bg-white px-6 py-3 font-semibold text-blue-600 transition-colors hover:bg-blue-50"
                >
                  <GoogleLogo />
                  Write a Google Review
                </a>
                <Link
                  href="/contact"
                  className="rounded-lg border border-white/30 px-6 py-3 font-semibold text-white transition-colors hover:bg-white/10"
                >
                  Contact Us
                </Link>
              </div>
            </section>
          </>
        )}
      </main>
    </div>
  );
}
