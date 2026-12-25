/**
 * The room from the film: a doorframe with pencil marks, a child's shoes, and
 * what they become. The floor is y=0 and the doorframe starts at x=0.
 */
type Colours = { main: string; deep: string; inside?: string };

const child: Colours = { main: "#e8b75a", deep: "#c98f2b" };
const childBack: Colours = { main: "#c98f2b", deep: "#a87317" };
const grown: Colours = { main: "var(--shoe)", deep: "var(--shoe-deep)", inside: "#0e2417" };
const grownBack: Colours = { main: "var(--shoe-back)", deep: "var(--shoe-deep)", inside: "#0e2417" };

function Shoe({ x, y, size = 1, colours }: { x: number; y: number; size?: number; colours: Colours }) {
  const { main, deep, inside = "#7a5410" } = colours;
  return (
    <g transform={`translate(${x} ${y}) scale(${size})`}>
      <path d="M66-118C70-140 84-146 92-138C94-120 98-100 112-80C94-86 78-98 73-120Z" fill={deep} />
      <ellipse cx="43" cy="-121" rx="30" ry="7" fill={inside} />
      <path
        d="M14-20C5-50 7-92 13-120Q42-131 73-120C77-99 92-83 113-74C143-63 184-60 195-31Q198-20 192-20Z"
        fill={main}
      />
      <path d="M13-120C7-92 5-50 14-24H36C28-56 28-92 32-125Z" fill={deep} />
      <g fill="#fff8e8">
        <path d="M150-24C149-45 160-61 172-57C187-50 197-38 195-24Z" />
        <path d="M8-24H193Q203-23 201-11Q199 0 187 0H17Q5 0 5-12Q5-23 8-24Z" />
        <circle cx="46" cy="-74" r="12" />
      </g>
      <path d="M7-8H200V-4.5H7Z" fill="#17291f" opacity=".13" />
      <path
        d="M80-108L62-98M89-94L70-82M101-83L84-68M117-76L103-59"
        stroke="#fff8e8"
        strokeWidth="6"
        strokeLinecap="round"
      />
    </g>
  );
}

const Shadow = ({ x, y, size = 1 }: { x: number; y: number; size?: number }) => (
  <ellipse cx={x + 104 * size} cy={y + 2} rx={112 * size} ry={9 * size} fill="#0e2417" opacity=".22" />
);

function Leg({ x, y }: { x: number; y: number }) {
  return (
    <g transform={`translate(${x} ${y}) scale(2.05)`} className="hidden lg:block">
      <path d="M4-900V-112Q44-100 88-112L100-900Z" fill="var(--trouser)" />
    </g>
  );
}

const marks = [
  [-250, "Day 1"],
  [-335, "Day 2"],
  [-425, "Day 3"],
  [-530, "Day 5"],
  [-660, "Day 9"],
  [-800, "Day 14"],
] as const;

function Room({ children }: { children: React.ReactNode }) {
  return (
    <>
      <path d="M-6000-78H0V0H-6000Z" fill="var(--post)" />
      <path d="M-6000 0H3000V400H-6000Z" fill="var(--floor)" />
      <path
        d="M-6000 70H3000M-900 0V70M-260 0V70M520 0V70M-1500 0V70"
        stroke="var(--floor-line)"
        strokeWidth="4"
        fill="none"
      />
      <path d="M0-4000H150V0H0Z" fill="var(--post)" />
      <path d="M132-4000H150V0H132ZM0-4000H5V0H0Z" fill="var(--post-shade)" />
      <g stroke="var(--pencil)" strokeWidth="4.5" strokeLinecap="round">
        {marks.map(([y]) => (
          <path key={y} d={`M10 ${y}L72 ${y - 1.5}`} />
        ))}
      </g>
      <g fill="var(--pencil)" fontSize="34" className="font-hand">
        {marks.map(([y, label]) => (
          <text key={y} x="14" y={y - 11}>
            {label}
          </text>
        ))}
      </g>
      {children}
    </>
  );
}

const ChildShoes = () => (
  <>
    <Shadow x={-262} y={-7} />
    <Shoe x={-262} y={-7} colours={childBack} />
    <Shadow x={-300} y={14} />
    <Shoe x={-300} y={14} colours={child} />
  </>
);

/** Small shoes, and the pair you wear now stepping in beside them. */
export function ShoesScene({ className }: { className?: string }) {
  return (
    <svg viewBox="-810 -520 960 640" className={className} aria-hidden="true">
      <Room>
        <g className="step step-second">
          <Leg x={-735} y={-4} />
          <Shoe x={-735} y={-4} size={2.05} colours={grownBack} />
        </g>
        <ChildShoes />
        <g className="step-shadow">
          <Shadow x={-790} y={26} size={2.05} />
        </g>
        <g className="step">
          <Leg x={-790} y={26} />
          <Shoe x={-790} y={26} size={2.05} colours={grown} />
        </g>
      </Room>
    </svg>
  );
}

const round = (n: number) => Math.round(n * 10) / 10;

/** Out of the shoe, across to the doorframe, and up it. */
function vineAt(u: number): [number, number] {
  const s = u * 1500;
  if (s < 330) {
    const k = s / 330;
    const e = k * k * (3 - 2 * k);
    return [-254 + 380 * e, -122 - 208 * Math.pow(k, 0.75)];
  }
  const q = s - 330;
  return [126 + Math.sin(q / 85) * 20 * Math.min(1, q / 120), -330 - q];
}

const vine =
  "M" +
  Array.from({ length: 121 }, (_, i) => vineAt(i / 120))
    .map(([x, y]) => `${round(x)} ${round(y)}`)
    .join("L");

const vineLeaves = Array.from({ length: 33 }, (_, n) => {
  const i = n + 1;
  const [x, y] = vineAt(i / 34);
  const [x2, y2] = vineAt(i / 34 + 0.004);
  const angle = (Math.atan2(y2 - y, x2 - x) * 180) / Math.PI + (i % 2 ? 49 : -49);
  return { i, x: round(x), y: round(y), angle: round(angle) };
});

/** The same small shoes later on, with something growing out of them. */
export function PlanterScene({ className }: { className?: string }) {
  return (
    <svg viewBox="-420 -700 570 820" className={className} aria-hidden="true">
      <Room>
        <Shadow x={-262} y={-7} />
        <Shoe x={-262} y={-7} colours={childBack} />
        <path d={vine} fill="none" stroke="var(--vine)" strokeWidth="8" strokeLinecap="round" />
        {vineLeaves.map(({ i, x, y, angle }) => (
          <path
            key={i}
            d="M0 0Q23-30 66 0Q23 30 0 0Z"
            transform={`translate(${x} ${y}) rotate(${angle})`}
            fill={i % 3 ? "#459f6e" : "#5db384"}
          />
        ))}
        <Shadow x={-300} y={14} />
        <Shoe x={-300} y={14} colours={child} />
      </Room>
    </svg>
  );
}

const habits: [string, Colours][] = [
  ["Scrolling", { main: "#7fb0b5", deep: "#5c8c92", inside: "#426569" }],
  ["Sugar", { main: "#e39a7b", deep: "#bf7455", inside: "#8a543d" }],
  ["Smoking", { main: "#9da79a", deep: "#778274", inside: "#565e54" }],
  ["Late nights", { main: "#7e8db8", deep: "#5d6b96", inside: "#434d6c" }],
  ["Gaming", { main: "#d9be58", deep: "#b2973a", inside: "#806d2a" }],
  ["Shopping", { main: "#d48ba0", deep: "#af667c", inside: "#7e4959" }],
  ["Nail biting", { main: "#8ccba3", deep: "#5fa079", inside: "#447357" }],
  ["Something else", child],
];

/** Shelves of small shoes, one pair for each habit people come here to outgrow. */
export function HabitShelves({ className = "" }: { className?: string }) {
  return (
    <ul className={`grid grid-cols-2 gap-y-10 sm:grid-cols-4 sm:gap-y-14 ${className}`}>
      {habits.map(([name, colours], i) => (
        <li key={name}>
          <svg viewBox="-60 -160 360 160" aria-hidden="true" className="block w-full">
            <Shoe x={38} y={-1} colours={{ ...colours, main: colours.deep, deep: colours.inside ?? "#a87317" }} />
            <Shoe x={4} y={0} colours={colours} />
          </svg>
          <div className="h-3 border-b-4 border-[var(--post-shade)] bg-[var(--post)]" />
          <div className="mx-auto h-5 w-0.5 bg-muted" />
          <p
            className={`mx-auto w-fit rounded-lg bg-[#fff8e8] px-3 py-1 font-hand text-2xl font-bold whitespace-nowrap text-[#17291f] shadow-[0_3px_0_rgb(14_36_23/0.12)] sm:px-4 sm:text-[1.7rem] ${i % 2 ? "rotate-1" : "-rotate-1"}`}
          >
            {name}
          </p>
        </li>
      ))}
    </ul>
  );
}
