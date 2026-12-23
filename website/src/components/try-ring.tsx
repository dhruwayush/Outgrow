"use client";

import { useState } from "react";
import { GrowthRing, slots, type Day, type Mark } from "./growth-ring";

const start: Day[] = Array.from({ length: 20 }, (_, id) => ({ id, mark: id === 6 ? "slip" : "clean" }));

const count = (n: number, one: string, many = `${one}s`) => `${n} ${n === 1 ? one : many}`;

export function TryRing() {
  const [days, setDays] = useState(start);

  const lastSlip = days.findLastIndex((day) => day.mark === "slip");
  const streak = days.length - 1 - lastSlip;
  const clean = days.filter((day) => day.mark === "clean").length;
  const shown = days.slice(-slots);
  const green = shown.filter((day) => day.mark === "clean").length;
  const touched = days.length > start.length;

  const log = (mark: Mark) => setDays((d) => [...d, { id: d.length, mark }]);

  let message = "Try it: each day you log grows a leaf.";
  if (touched) {
    message =
      streak === 0
        ? `One amber leaf. Your ${count(clean, "clean day")} are still on the vine.`
        : `One more leaf. That's ${count(clean, "clean day")} in total.`;
  }

  return (
    <div className="mx-auto w-full max-w-[34rem]">
      <div className="relative aspect-square">
        <GrowthRing
          days={days}
          grown={start.length}
          label={`A vine growing round a ring, with ${count(green, "green leaf", "green leaves")} for clean days and ${count(shown.length - green, "amber leaf", "amber leaves")} for slips.`}
        />
        <div className="absolute inset-0 flex flex-col items-center justify-center text-center">
          <span className="font-display text-[clamp(4.5rem,11vw,8rem)] leading-none font-bold tabular-nums">
            {streak}
          </span>
          <span className="mt-1 text-forest-muted sm:text-lg">
            {streak === 1 ? "clean day" : "clean days"} in a row
          </span>
        </div>
      </div>

      <div className="mx-auto mt-6 grid max-w-sm grid-cols-2 gap-3">
        <button
          type="button"
          onClick={() => log("slip")}
          className="h-13 cursor-pointer rounded-2xl border border-forest-muted/60 font-bold transition-colors hover:bg-white/8 active:bg-white/15"
        >
          I slipped
        </button>
        <button
          type="button"
          onClick={() => log("clean")}
          className="h-13 cursor-pointer rounded-2xl bg-leaf font-bold text-forest-ink transition-colors hover:bg-[#a3d8b6] active:bg-white"
        >
          I didn&rsquo;t today
        </button>
      </div>
      <p aria-live="polite" className="mx-auto mt-4 min-h-12 max-w-sm text-center text-forest-muted">
        {message}{" "}
        {touched && (
          <button
            type="button"
            onClick={() => setDays(start)}
            className="cursor-pointer underline underline-offset-4 hover:text-white"
          >
            Start over
          </button>
        )}
      </p>
    </div>
  );
}
