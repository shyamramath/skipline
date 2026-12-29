import { notFound } from "next/navigation";
import { SHOW_REVIEWS } from "../config/app.config";

export default function ReviewsLayout({ children }: { children: React.ReactNode }) {
  if (!SHOW_REVIEWS) notFound();
  return children;
}
