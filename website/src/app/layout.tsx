import type { Metadata, Viewport } from "next";
import { Gabarito, Manrope } from "next/font/google";
import { app } from "@/components/app-info";
import "./globals.css";

const gabarito = Gabarito({ variable: "--font-gabarito", subsets: ["latin"] });
const manrope = Manrope({ variable: "--font-manrope", subsets: ["latin"] });

const title = "Outgrow: track the days you didn't";
const description =
  "A free Android app for quitting something. Log each clean day and watch it grow. If you slip, the days you've earned stay. No account, no ads.";

export const metadata: Metadata = {
  metadataBase: new URL(app.site),
  title: { default: title, template: "%s | Outgrow" },
  description,
  openGraph: { title, description, siteName: "Outgrow", type: "website" },
  twitter: { card: "summary_large_image" },
};

export const viewport: Viewport = { themeColor: "#1c4531" };

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en" className={`${gabarito.variable} ${manrope.variable}`}>
      <body className="font-sans antialiased">{children}</body>
    </html>
  );
}
