const lines: { text: string; slip?: boolean }[] = [
  { text: "You picked up this habit for a reason. Maybe it got you through something." },
  { text: "You don’t have to hate it, or yourself, to leave it behind." },
  { text: "Every day you didn’t, you grew a little. Nobody saw it, so we made it a leaf." },
  { text: "Some days you’ll slip. That’s okay. What counts is that you keep going.", slip: true },
  { text: "One day you’ll notice you haven’t thought about it in a while." },
];

/** What we believe, told down a vine. The amber leaf sits beside the line about slipping. */
export function Manifesto() {
  return (
    <div className="mx-auto max-w-4xl">
      <div className="relative pb-14">
        <span
          aria-hidden="true"
          className="stem absolute top-0 bottom-0 left-6 w-1.5 rounded-full bg-vine sm:left-10"
        />
        <div className="space-y-14 sm:space-y-20">
          {lines.map(({ text, slip }, i) => (
            <div key={text} className="grid grid-cols-[3.5rem_1fr] gap-4 sm:grid-cols-[6rem_1fr] sm:gap-8">
              <svg viewBox="-50 -30 100 60" aria-hidden="true" className="sprout mt-1 w-full overflow-visible">
                <g transform={`rotate(${slip ? 48 : i % 2 ? -148 : -32})`}>
                  <path d="M0 0Q20-26 58 0Q20 26 0 0Z" className={slip ? "fill-amber" : "fill-[#459f6e]"} />
                </g>
              </svg>
              <p className="font-display text-[clamp(1.6rem,3.6vw,2.75rem)] leading-[1.18] font-medium tracking-tight text-pretty">
                {text}
              </p>
            </div>
          ))}
        </div>
      </div>
      <p className="font-display mt-8 text-[clamp(3rem,8vw,6rem)] text-balance leading-[0.95] font-bold tracking-[-0.03em] text-primary">
        That&rsquo;s outgrowing it.
      </p>
    </div>
  );
}
