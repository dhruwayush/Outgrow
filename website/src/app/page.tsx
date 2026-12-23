import Link from "next/link";
import QRCode from "qrcode";
import { app, apkSize } from "@/components/app-info";
import { Mark } from "@/components/mark";
import { Phone } from "@/components/phone";
import { SiteFooter } from "@/components/site-footer";
import { TryRing } from "@/components/try-ring";

/** A moment, and what the app does in it. */
function Moment({ when, what, children }: { when: string; what: string; children: React.ReactNode }) {
  return (
    <div>
      <h2 className="font-display text-[clamp(2.25rem,4.4vw,3.75rem)] leading-[1.02] font-bold tracking-tight text-balance">
        <span className="block text-muted">{when}</span> {what}
      </h2>
      <div className="mt-6 max-w-md space-y-4 text-lg leading-relaxed text-muted">{children}</div>
    </div>
  );
}

function DownloadButton() {
  return (
    <a
      href={app.apk}
      download={`outgrow-${app.version}.apk`}
      className="inline-flex h-15 items-center justify-center rounded-2xl bg-leaf px-8 text-lg font-bold text-forest-ink transition-colors hover:bg-[#a3d8b6] active:bg-white"
    >
      Download for Android
    </a>
  );
}

function QrCode({ url }: { url: string }) {
  const { size, data } = QRCode.create(url, { errorCorrectionLevel: "M" }).modules;
  let path = "";
  data.forEach((on, i) => {
    if (on) path += `M${i % size} ${Math.floor(i / size)}h1v1h-1z`;
  });
  return (
    <svg
      viewBox={`-3 -3 ${size + 6} ${size + 6}`}
      role="img"
      aria-label="QR code for this page"
      shapeRendering="crispEdges"
      className="w-44 rounded-2xl bg-on-forest text-forest-ink"
    >
      <path d={path} fill="currentColor" />
    </svg>
  );
}

const privacy = [
  [
    "It can’t go online",
    "Outgrow doesn’t ask Android for internet access, so it has no way to send your habits anywhere.",
  ],
  ["No account", "No sign-up and no email. Open it and add your first habit."],
  ["No ads or tracking", "Nobody counts your slips but you. We don’t see them."],
  [
    "Backups are yours",
    "Save a file when you like and restore it on your next phone. It isn’t encrypted, so keep it somewhere private.",
  ],
];

export default function Home() {
  return (
    <>
      <header className="bg-forest text-on-forest">
        <div className="wrap flex items-center justify-between py-6">
          <Link href="/" className="flex items-center gap-2.5 font-display text-xl font-bold">
            <Mark className="h-8 w-8 text-leaf" />
            Outgrow
          </Link>
          <nav aria-label="Main" className="flex gap-6 text-sm font-semibold">
            <a href="#how" className="link hidden sm:inline">
              How it works
            </a>
            <a href="#privacy" className="link hidden sm:inline">
              Privacy
            </a>
            <a href="#download" className="link">
              Download
            </a>
          </nav>
        </div>
      </header>

      <main>
        <section className="bg-forest text-on-forest">
          <div className="wrap grid items-center gap-14 pt-10 pb-20 lg:grid-cols-2 lg:gap-10 lg:pt-6 lg:pb-24">
            <div>
              <h1 className="font-display text-[clamp(3.75rem,8.4vw,7.75rem)] leading-[0.92] font-bold tracking-[-0.03em]">
                Track <br />
                the days <br />
                you didn&rsquo;t.
              </h1>
              <p className="mt-8 max-w-md text-lg leading-relaxed text-forest-muted sm:text-xl sm:leading-relaxed">
                Outgrow is for quitting something. Log each clean day and watch it grow. If you slip, you keep every day
                you&rsquo;ve already earned.
              </p>
              <div className="mt-9">
                <DownloadButton />
                <p className="mt-3 text-sm text-forest-muted">Free. No account, no ads.</p>
              </div>
            </div>
            <TryRing />
          </div>
        </section>

        <section id="how" className="overflow-hidden">
          <div className="wrap grid gap-12 pt-20 lg:grid-cols-2 lg:pt-28">
            <Moment when="Every evening," what="one tap.">
              <p>
                At a time you choose, Outgrow asks how today went. Tap &ldquo;I didn&rsquo;t today&rdquo; and a leaf
                grows.
              </p>
              <p>
                Forgot to log a day? Fill it in later. Your streak follows the calendar, so it&rsquo;s always a number
                you can trust.
              </p>
            </Moment>
            <div className="relative mx-auto h-[30rem] w-full max-w-md sm:h-[34rem]">
              <Phone
                screen="home"
                alt="Outgrow's Today screen: smoking, 9 clean days in a row, with buttons for I slipped and I didn't today"
                className="absolute top-20 right-0 left-0 mx-auto w-[17.5rem] sm:w-[19rem]"
              />
              <div className="absolute inset-x-0 top-0 mx-auto flex max-w-[22rem] gap-3 rounded-3xl bg-card p-4 shadow-[0_18px_50px_-18px_rgb(16_36_24/0.5)]">
                <span className="grid h-10 w-10 shrink-0 place-items-center rounded-full bg-forest">
                  <Mark className="h-6 w-6 text-leaf" />
                </span>
                <div>
                  <p className="text-sm text-muted">Outgrow, 8:00 pm</p>
                  <p className="font-bold">How did today go?</p>
                  <p className="text-muted">Take a second to check in.</p>
                </div>
              </div>
            </div>
          </div>
        </section>

        <section className="overflow-hidden bg-tint">
          <div className="wrap grid gap-12 pt-20 lg:grid-cols-2 lg:pt-28">
            <div className="lg:order-2">
              <Moment when="When an urge hits," what="three minutes.">
                <p>
                  Tap &ldquo;I&rsquo;m feeling an urge&rdquo; and there&rsquo;s a three-minute timer to outlast it, a
                  slow breathing guide, and a few small things to do while you wait.
                </p>
              </Moment>
            </div>
            <div className="mx-auto flex h-[21rem] w-full max-w-lg justify-center gap-4 sm:h-[29rem] sm:gap-6">
              <Phone
                screen="urges"
                alt="The urge screen: a countdown at 2:58 above rolling waves, with breathing, water and moving somewhere else as things to try"
                className="w-1/2 max-w-[17rem] self-start"
              />
              <Phone
                screen="breathe"
                oneTheme
                alt="The breathing guide: a flower that opens and closes, saying Hold, round 1 of 4"
                className="mt-14 w-1/2 max-w-[17rem] self-start"
              />
            </div>
          </div>
        </section>

        <section className="overflow-hidden">
          <div className="wrap grid gap-12 pt-20 lg:grid-cols-[1fr_1.1fr] lg:pt-28">
            <Moment when="If you slip," what="an amber leaf.">
              <p>
                Your streak starts again, but the vine carries on past it with every clean day still there. Note what
                set it off, if you want to.
              </p>
              <p>After a few, Insights shows you what time slips tend to come and what&rsquo;s usually behind them.</p>
            </Moment>
            <div className="mx-auto flex h-[21rem] w-full max-w-lg justify-center gap-4 sm:h-[29rem] sm:gap-6">
              <Phone
                screen="slip"
                alt="Logging a slip: It happens. Stress and Tired are picked as what set it off"
                className="mt-14 w-1/2 max-w-[17rem] self-start"
              />
              <Phone
                screen="insights"
                alt="Insights: most slips come at night, and stress comes up most"
                className="w-1/2 max-w-[17rem] self-start"
              />
            </div>
          </div>
        </section>

        <section id="privacy" className="border-t border-line bg-card">
          <div className="wrap grid gap-12 py-20 lg:grid-cols-[1fr_1.4fr] lg:py-28">
            <h2 className="font-display text-[clamp(2.25rem,4.4vw,3.75rem)] leading-[1.02] font-bold tracking-tight text-balance">
              What you&rsquo;re quitting is your business.
            </h2>
            <dl className="grid gap-x-10 gap-y-10 sm:grid-cols-2">
              {privacy.map(([name, detail]) => (
                <div key={name}>
                  <dt className="font-display text-xl font-bold">{name}</dt>
                  <dd className="mt-2 leading-relaxed text-muted">{detail}</dd>
                </div>
              ))}
            </dl>
          </div>
        </section>

        <section id="download" className="bg-forest text-on-forest">
          <div className="wrap grid gap-14 py-20 lg:grid-cols-[1fr_1.1fr] lg:py-28">
            <div>
              <h2 className="font-display text-[clamp(2.75rem,6vw,5rem)] leading-[0.95] font-bold tracking-tight">
                Start with today.
              </h2>
              <div className="mt-9">
                <DownloadButton />
                <p className="mt-4 text-forest-muted">
                  Version {app.version}, {apkSize}. Needs Android {app.minAndroid} or newer.
                </p>
                <p className="mt-2 text-forest-muted">
                  Phone says the app isn&rsquo;t compatible?{" "}
                  <a
                    href={app.apkOldPhones}
                    download={`outgrow-${app.version}-older-phones.apk`}
                    className="text-on-forest underline underline-offset-4"
                  >
                    Get the version for older phones
                  </a>
                </p>
              </div>
            </div>

            <div className="flex flex-col gap-10 sm:flex-row lg:justify-end">
              <div className="max-w-sm">
                <h3 className="font-display text-xl font-bold">Installing it</h3>
                <p className="mt-2 leading-relaxed text-forest-muted">
                  Outgrow isn&rsquo;t on the Play Store yet, so Android checks with you first.
                </p>
                <ol className="mt-4 text-pretty list-decimal space-y-2 pl-5 leading-relaxed marker:font-bold marker:text-leaf">
                  <li>Download the file on your phone and open it.</li>
                  <li>If Android asks, allow your browser to install apps.</li>
                  <li>Tap Install, then open Outgrow.</li>
                </ol>
              </div>
              <div className="hidden shrink-0 lg:block">
                <QrCode url={app.site} />
                <p className="mt-3 max-w-44 text-sm text-forest-muted">On a computer? Scan this with your phone.</p>
              </div>
            </div>
          </div>
        </section>
      </main>
      <SiteFooter />
    </>
  );
}
