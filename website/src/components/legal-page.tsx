import Link from "next/link";
import { Mark } from "./mark";
import { SiteFooter } from "./site-footer";

export function LegalPage({ title, updated, children }: { title: string; updated: string; children: React.ReactNode }) {
  return (
    <>
      <header className="wrap py-6">
        <Link href="/" className="inline-flex items-center gap-2.5 font-display text-xl font-bold">
          <Mark className="h-8 w-8 text-primary" />
          Outgrow
        </Link>
      </header>
      <main className="wrap pt-10 pb-24">
        <h1 className="font-display text-5xl font-bold tracking-tight sm:text-6xl">{title}</h1>
        <p className="mt-4 text-muted">Last updated {updated}</p>
        <div className="prose mt-10 max-w-2xl">{children}</div>
      </main>
      <SiteFooter />
    </>
  );
}
