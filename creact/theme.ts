export const C = {
  bg: "#060906",
  card: "#0b140e",
  panel: "#0d1a12",
  accent: "#3fa978",
  danger: "#c0554f",
  warning: "#80652f",
  text: "#eee8d4",
  dim: "#adb3b8",
  gold: "#c9a84c",
  border: "#826c36",
  buttonText: "#e7ddba",
  fontBody: "Raleway-Variable",
  fontSerif: "CinzelDecorative-Black",
  fontDisplay: "CinzelDecorative-Black",
  fontMono: "GeistMono-Regular",
  fontGame: "GameCube",
};

export function layoutScale() {
  const layout = globalThis.__CR_MOD_UI__?.layout;
  if (!layout || layout.width <= 0 || layout.height <= 0) return 0.9;
  return Math.max(0.7, Math.min(4, Math.min(layout.width / 900, layout.height / 620) * 1.25)) * 0.9;
}

export function compactLayout() {
  const width = globalThis.__CR_MOD_UI__?.layout.width;
  return typeof width === "number" && width > 0 && width / layoutScale() < 700;
}

export const T = {
  micro: 14,
  metadata: 16,
  body: 18,
  heading: 20,
  lead: 24,
};

export const L = {
  viewPadding: 16,
  sectionGap: 6,
  actionGap: 6,
  rowGap: 8,
  rowPaddingY: 2,
  actionHeight: 36,
  secondaryActionHeight: 30,
  controlRadius: 3,
};
