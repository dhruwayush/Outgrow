export type Mark = "clean" | "slip";
export type Day = { id: number; mark: Mark };

/** How many days the ring shows. */
export const slots = 30;
const radius = 41;
const step = 360 / slots;

// Rounded so the server and the browser write the same numbers.
const round = (n: number) => Math.round(n * 1000) / 1000;

function leaf(length: number, width: number) {
  const bend = round(length * 0.35);
  return `M0 0Q${bend} ${-width} ${length} 0Q${bend} ${width} 0 0Z`;
}

const cleanLeaf = leaf(12.5, 5.5);
const slipLeaf = leaf(10, 5);

/**
 * The app's ring: the last 30 days as a vine, rooted at the bottom and growing
 * clockwise. Same geometry as lib/core/widgets/growth_ring.dart.
 *
 * Days with an id below `grown` open one after another when the page loads.
 */
export function GrowthRing({ days, grown, label }: { days: Day[]; grown: number; label: string }) {
  const shown = days.slice(-slots);
  return (
    <svg viewBox="0 0 100 100" role="img" aria-label={label} className="block h-full w-full overflow-visible">
      <circle cx="50" cy="50" r={radius} fill="none" strokeWidth="2" className="stroke-forest-track" />
      <circle
        cx="50"
        cy="50"
        r={radius}
        fill="none"
        strokeWidth="2"
        strokeLinecap="round"
        pathLength={slots}
        strokeDasharray={`${shown.length} ${slots}`}
        transform="rotate(90 50 50)"
        className="vine stroke-leaf"
      />
      {shown.map((day, i) => {
        const angle = 90 + step * (i + 0.5);
        const radians = (angle * Math.PI) / 180;
        const x = round(50 + radius * Math.cos(radians));
        const y = round(50 + radius * Math.sin(radians));
        const isClean = day.mark === "clean";
        // Slips droop back towards the root, so they differ by shape as well as colour.
        const lean = (isClean ? 43 : 126) * (i % 2 === 0 ? -1 : 1);
        return (
          <g key={day.id} transform={`translate(${x} ${y}) rotate(${round(angle + 90 + lean)})`}>
            <path
              d={isClean ? cleanLeaf : slipLeaf}
              className={`leaf ${isClean ? "fill-leaf" : "fill-amber"}`}
              style={day.id < grown ? { animationDelay: `${200 + i * 45}ms` } : undefined}
            />
          </g>
        );
      })}
    </svg>
  );
}
