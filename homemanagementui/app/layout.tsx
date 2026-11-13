import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import "./globals.css";
import Header from "./components/Header";
import Footer from "./components/Footer";
import ChatBot from "./components/ChatBot";
import { Providers } from "./providers";
import { APP_CONFIG } from "./config/app.config";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

const SITE_URL = "https://www.aneighboratx.com";

export const metadata: Metadata = {
  title: {
    default: APP_CONFIG.name,
    template: `%s | ${APP_CONFIG.name}`,
  },
  description:
    "ANeighbour offers professional home inspection, maintenance management, and property tracking services in Texas. Your trusted neighbor for every home need.",
  metadataBase: new URL(SITE_URL),
  icons: {
    icon: "/Aneighbour.png",
    apple: "/Aneighbour.png",
  },
  openGraph: {
    type: "website",
    url: SITE_URL,
    siteName: APP_CONFIG.name,
    title: "ANeighbour — Your Home, Our Priority",
    description:
      "Professional home inspection and maintenance management in Texas. Schedule inspections, track your property, and protect your biggest investment with ANeighbour.",
    images: [
      {
        url: "/Aneighbour.png",
        width: 1200,
        height: 630,
        alt: "ANeighbour — Your Home, Our Priority",
      },
    ],
  },
  twitter: {
    card: "summary_large_image",
    title: "ANeighbour — Your Home, Our Priority",
    description:
      "Professional home inspection and maintenance management in Texas. Schedule inspections, track your property, and protect your biggest investment with ANeighbour.",
    images: ["/Aneighbour.png"],
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body
        className={`${geistSans.variable} ${geistMono.variable} flex min-h-screen flex-col antialiased`}
      >
        <Providers>
          {/* Background image with opacity */}
          <div
            className="fixed inset-0 -z-10 bg-cover bg-center bg-no-repeat opacity-20"
            style={{
              backgroundImage:
                `url('${process.env.NEXT_PUBLIC_BASE_PATH}/cartoon-drawing-neighborhood-with-houses-background.avif')`,
            }}
          />
          <Header />
          <main className="flex-1">{children}</main>
          <Footer />
          <ChatBot />
        </Providers>
      </body>
    </html>
  );
}
