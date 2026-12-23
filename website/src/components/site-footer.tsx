import Link from "next/link";
import { app } from "./app-info";

export function SiteFooter() {
  return (
    <footer className="bg-forest text-forest-muted">
      <div className="wrap">
        <div className="grid gap-8 border-t border-forest-track py-10 md:grid-cols-[1fr_auto]">
          <p className="max-w-xl text-sm leading-relaxed">
            Outgrow is a journal, not medical care. If your body depends on alcohol or another drug, talk to a doctor
            before you stop, because quitting suddenly can be dangerous.
          </p>
          <nav aria-label="Footer" className="flex flex-wrap gap-x-6 gap-y-3 text-sm font-semibold text-on-forest">
            <Link href="/privacy" className="link">
              Privacy
            </Link>
            <Link href="/terms" className="link">
              Terms
            </Link>
            <a href={app.issues} className="link">
              Report a problem
            </a>
          </nav>
        </div>
      </div>
    </footer>
  );
}
