import Link from "next/link";
import QRCode from "qrcode";
import { app, apkSize } from "@/components/app-info";
import { Manifesto } from "@/components/manifesto";
import { Mark } from "@/components/mark";
import { Phone } from "@/components/phone";
import { HabitShelves, PlanterScene, ShoesScene } from "@/components/room";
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

const differences = [
  ["Made for", "Habits you want to start", "Habits you want to leave behind"],
  ["What you log", "What you did", "The days you didn’t"],
  ["After a slip", "The count goes back to zero", "An amber leaf. The streak restarts, the clean days stay"],
  ["Where it’s kept", "Often in an account, online", "On your phone. The app can’t go online"],
];

export default function Home() {
  return (
    <>
      <div className="relative isolate overflow-hidden bg-wall lg:flex lg:min-h-[min(100svh,54rem)] lg:flex-col">
        <header className="wrap flex items-center justify-between py-6 lg:justify-start lg:gap-12">
          <Link href="/" className="flex items-center gap-2.5 font-display text-xl font-bold">
            <Mark className="h-8 w-8 text-primary" />
            Outgrow
          </Link>
          <nav aria-label="Main" className="flex gap-6 text-sm font-semibold">
            <a href="#how" className="link hidden sm:inline">
              How it works
            </a>
            <a href="#film" className="link hidden sm:inline">
              The film
            </a>
            <a href="#download" className="link">
              Download
            </a>
          </nav>
        </header>

        <div className="wrap relative z-10 pt-8 lg:pt-[7svh] lg:pb-48">
          <h1 className="font-display text-[clamp(2.9rem,6.3vw,6.25rem)] leading-[0.96] font-bold tracking-[-0.03em]">
            You don&rsquo;t <br />
            beat a habit. <br />
            <span className="text-primary">You outgrow it.</span>
          </h1>
          <p className="mt-7 max-w-sm text-lg leading-relaxed text-muted sm:text-xl sm:leading-relaxed">
            Like the shoes you wore at ten. You never fought them. You grew, and one day they didn&rsquo;t fit.
          </p>
          <div className="mt-8 flex flex-wrap items-center gap-x-6 gap-y-4">
            <a
              href="#download"
              className="inline-flex h-15 items-center justify-center rounded-2xl bg-forest px-8 text-lg font-bold text-on-forest transition-colors hover:bg-[#245a3c] active:bg-forest-ink dark:bg-leaf dark:text-forest-ink dark:hover:bg-[#a3d8b6]"
            >
              Get Outgrow, free
            </a>
            <a href="#film" className="font-bold underline underline-offset-4">
              Watch the film
            </a>
          </div>
        </div>

        <ShoesScene className="mt-4 ml-0 block w-[128%] max-w-none overflow-visible sm:w-full lg:absolute lg:right-0 lg:bottom-0 lg:-z-10 lg:w-[min(45vw,42rem)]" />
      </div>

      <main>
        <section className="overflow-hidden bg-tint">
          <div className="py-20 lg:py-28">
            <div className="wrap">
              <h2 className="font-display text-[clamp(2.75rem,6vw,5rem)] leading-[0.98] font-bold tracking-tight">
                Whatever yours is.
              </h2>
              <p className="mt-5 max-w-md text-lg leading-relaxed text-muted">
                Track one habit or several. Each one gets its own ring, and grows at its own pace.
              </p>
            </div>
            <HabitShelves className="mx-auto mt-14 max-w-6xl" />
          </div>
        </section>

        <section className="wrap py-24 lg:py-36">
          <Manifesto />
        </section>

        <section className="bg-forest text-on-forest">
          <div className="wrap grid items-center gap-14 py-20 lg:grid-cols-2 lg:gap-10 lg:py-24">
            <div>
              <h2 className="font-display text-[clamp(3rem,7vw,6rem)] leading-[0.94] font-bold tracking-[-0.03em]">
                Track <br />
                the days <br />
                you didn&rsquo;t.
              </h2>
              <p className="mt-8 max-w-md text-lg leading-relaxed text-forest-muted sm:text-xl sm:leading-relaxed">
                Quiet days don&rsquo;t feel like much while you&rsquo;re in them. Outgrow keeps each one, so you can see
                how far they&rsquo;ve taken you.
              </p>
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
                alt="Outgrow's Today screen with several habits: scrolling in bed, 9 clean days in a row, then sugar and smoking, each with buttons for I slipped and I didn't today"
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
            <Moment when="If you slip," what="that’s okay.">
              <p>
                What counts is that you keep going. A slip adds one amber leaf. Your streak starts again, but the vine
                carries on past it with every clean day still there.
              </p>
              <p>
                Note what set it off, if you want to. After a few, Insights shows you what time slips tend to come and
                what&rsquo;s usually behind them, so you know what to watch for.
              </p>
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

        <section className="wrap py-20 lg:py-28">
          <h2 className="max-w-3xl font-display text-[clamp(2.25rem,4.4vw,3.75rem)] leading-[1.02] font-bold tracking-tight text-balance">
            Why not just use a habit tracker?
          </h2>
          <p className="mt-6 max-w-xl text-lg leading-relaxed text-muted">
            Most of them are built to help you add something. Leaving something behind is a different job.
          </p>
          <table role="table" className="mt-12 block w-full text-left sm:table">
            <thead role="rowgroup" className="sr-only sm:not-sr-only sm:table-header-group">
              <tr role="row">
                <td role="cell" className="w-1/4" />
                <th role="columnheader" scope="col" className="w-[32%] pb-4 font-bold text-muted">
                  Many habit trackers
                </th>
                <th role="columnheader" scope="col" className="pb-4 font-display text-2xl font-bold text-primary">
                  Outgrow
                </th>
              </tr>
            </thead>
            <tbody role="rowgroup" className="block sm:table-row-group">
              {differences.map(([what, others, us]) => (
                <tr
                  key={what}
                  role="row"
                  className="block border-t border-line py-6 sm:table-row sm:py-0 sm:[&>*]:py-7 sm:[&>*]:align-baseline"
                >
                  <th role="rowheader" scope="row" className="block font-bold sm:table-cell sm:pr-6">
                    {what}
                  </th>
                  <td role="cell" className="mt-2 block text-lg text-muted sm:table-cell sm:pr-8">
                    <span className="sm:hidden">Many trackers: </span>
                    {others}
                  </td>
                  <td
                    role="cell"
                    className="mt-1 block font-display text-2xl leading-tight font-bold text-primary sm:table-cell sm:text-[1.7rem]"
                  >
                    {us}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
          <p className="mt-6 max-w-xl text-muted">
            Trackers differ, and some do parts of this too. Outgrow is built around all of it.
          </p>
        </section>

        <section id="film" className="bg-forest text-on-forest">
          <div className="wrap py-20 lg:py-28">
            <h2 className="font-display text-[clamp(2.25rem,4.4vw,3.75rem)] leading-[1.02] font-bold tracking-tight">
              The whole idea in about a minute.
            </h2>
            <video
              controls
              playsInline
              preload="none"
              poster="/film/outgrow.webp"
              width={1280}
              height={720}
              aria-label="A one-minute film about Outgrow, with a voiceover"
              className="mt-10 block aspect-video h-auto w-full rounded-3xl bg-forest-ink"
            >
              <source src="/film/outgrow.mp4" type="video/mp4" />
              <track kind="captions" src="/film/outgrow.vtt" srcLang="en" label="English" />
            </video>
          </div>
        </section>

        <section id="privacy" className="overflow-hidden">
          <div className="wrap grid gap-14 pt-20 lg:grid-cols-[minmax(0,26rem)_1fr] lg:gap-20 lg:pt-28">
            <div className="order-last border-x-[1.25rem] border-t-[1.25rem] border-wall sm:border-x-[1.75rem] sm:border-t-[1.75rem] lg:order-first">
              <div className="relative flex min-h-[30rem] flex-col bg-forest px-7 pt-12 text-on-forest lg:min-h-[38rem]">
                <p className="font-display text-[1.6rem] leading-[1.25] whitespace-nowrap sm:text-[1.95rem] font-bold tracking-tight">
                  No account. <br />
                  No ads. <br />
                  No internet access.
                </p>
                <span
                  aria-hidden="true"
                  className="absolute top-[58%] left-5 h-9 w-9 rounded-full bg-amber shadow-[inset_0_0_0_9px_#e8b75a,inset_0_0_0_20px_#c98f2b]"
                />
                <span
                  aria-hidden="true"
                  className="absolute inset-x-10 top-[72%] bottom-10 border-[3px] border-forest-track"
                />
              </div>
            </div>
            <div className="lg:pb-28">
              <h2 className="font-display text-[clamp(2.25rem,4.4vw,3.75rem)] leading-[1.02] font-bold tracking-tight text-balance">
                What you&rsquo;re outgrowing is your business.
              </h2>
              <dl className="mt-12 grid gap-x-10 gap-y-10 sm:grid-cols-2">
                {privacy.map(([name, detail]) => (
                  <div key={name}>
                    <dt className="font-display text-xl font-bold">{name}</dt>
                    <dd className="mt-2 leading-relaxed text-muted">{detail}</dd>
                  </div>
                ))}
              </dl>
            </div>
          </div>
        </section>

        <section className="relative isolate overflow-hidden bg-wall">
          <div className="wrap relative z-10 pt-20 lg:pt-32 lg:pb-64">
            <div className="pr-16 lg:pr-0">
              <h2 className="max-w-2xl font-display text-[clamp(2.75rem,6vw,5rem)] leading-[0.98] font-bold tracking-tight text-balance">
                The goal is to stop needing us.
              </h2>
              <p className="mt-7 max-w-md text-lg leading-relaxed text-muted">
                Most apps want you back every day, for good. If you notice you haven&rsquo;t opened Outgrow in a while,
                and you haven&rsquo;t missed the habit either, it did its job.
              </p>
            </div>
          </div>
          <PlanterScene className="mt-2 ml-auto block w-[72%] max-w-[22rem] overflow-visible lg:absolute lg:right-[6vw] lg:bottom-0 lg:-z-10 lg:mt-0 lg:max-w-[30rem]" />
        </section>

        <section id="download" className="bg-forest text-on-forest">
          <div className="wrap grid gap-14 py-20 lg:grid-cols-[1fr_1.1fr] lg:py-28">
            <div>
              <h2 className="font-display text-[clamp(2.75rem,6vw,5rem)] leading-[0.95] font-bold tracking-tight">
                Start today.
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
