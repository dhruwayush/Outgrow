import type { Metadata, Viewport } from "next";
import { Caveat, Gabarito, Manrope } from "next/font/google";
import { app } from "@/components/app-info";
import "./globals.css";

const gabarito = Gabarito({ variable: "--font-gabarito", subsets: ["latin"] });
const manrope = Manrope({ variable: "--font-manrope", subsets: ["latin"] });

const caveat = Caveat({ variable: "--font-caveat", subsets: ["latin"], weight: "700" });

const title = "Outgrow: you don't beat a habit, you outgrow it";
const description =
  "Track the days you didn't. A free Android app where every clean day grows a leaf, and a slip never takes one away. No account, no ads.";

export const metadata: Metadata = {
  metadataBase: new URL(app.site),
  title: { default: title, template: "%s | Outgrow" },
  description,
  openGraph: { title, description, siteName: "Outgrow", type: "website" },
  twitter: { card: "summary_large_image" },
};

export const viewport: Viewport = {
  themeColor: [
    { media: "(prefers-color-scheme: light)", color: "#ddebde" },
    { media: "(prefers-color-scheme: dark)", color: "#1a2b22" },
  ],
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en" className={`${gabarito.variable} ${manrope.variable} ${caveat.variable}`}>
      <body className="font-sans antialiased">{children}</body>
    </html>
  );
}
