import { getImageProps } from "next/image";

type Props = {
  /** File name in public/screens, without the theme. */
  screen: string;
  alt: string;
  className?: string;
  /** The screen looks the same in light and dark. */
  oneTheme?: boolean;
};

export function Phone({ screen, alt, className = "", oneTheme = false }: Props) {
  const image = (file: string) =>
    getImageProps({ src: `/screens/${file}.webp`, alt, width: 640, height: 1385, unoptimized: true }).props;
  const light = image(oneTheme ? screen : `${screen}-light`);

  return (
    <div className={`rounded-[13%/6%] bg-bezel p-[2.6%] shadow-[0_24px_60px_-24px_rgb(16_36_24/0.45)] ${className}`}>
      <picture>
        {!oneTheme && <source media="(prefers-color-scheme: dark)" srcSet={image(`${screen}-dark`).src} />}
        {/* eslint-disable-next-line jsx-a11y/alt-text -- alt comes from getImageProps */}
        <img {...light} className="block h-auto w-full rounded-[11.5%/5.3%]" />
      </picture>
    </div>
  );
}
