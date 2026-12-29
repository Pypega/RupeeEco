import { h } from "../jsx";
import { C } from "../theme";
import { SoundBox } from "./uiSound";
const RUPEE_PIXEL_GRID = [
  "WWWWBBBWWWW",
  "WWWBBGBBWWW",
  "WWBBGGGWBWW",
  "WBGGGGGGWBW",
  "BGBBBBGGGGB",
  "BGGBBGGGGWB",
  "BGGBBGGGGWB",
  "BGGBBGGGGWB",
  "BGGBBGGGGWB",
  "BGGBBGGGGWB",
  "BGBBBBGGWWB",
  "WBGGGGGGWBW",
  "WWBBGGGBBWW",
  "WWWBBGBBWWW",
  "WWWWBBBWWWW",
];

export function RupeePixelGlyph({
  tint,
  shineColumn = -1,
  hovered = false,
  selected = false,
}: {
  tint: string;
  shineColumn?: number;
  hovered?: boolean;
  selected?: boolean;
}) {
  const colors: Record<string, string> = { B: "#000000", G: tint, W: "#ffffff" };
  const isWhiteFacet = (rowIndex: number, row: string, cellIndex: number) =>
    row[cellIndex] === "W" &&
    [
      row[cellIndex - 1],
      row[cellIndex + 1],
      RUPEE_PIXEL_GRID[rowIndex - 1]?.[cellIndex],
      RUPEE_PIXEL_GRID[rowIndex + 1]?.[cellIndex],
    ].includes("G");
  return (
    <box style={{ flexDirection: "column", alignItems: "center", gap: 0 }}>
      {RUPEE_PIXEL_GRID.map((row, rowIndex) => (
        <box key={rowIndex} style={{ flexDirection: "row", gap: 0 }}>
          {row.split("").map((cell, cellIndex) => (
            <box
              key={cellIndex}
              style={{
                width: 2,
                height: 2,
                backgroundColor:
                  cell === "G" && shineColumn === cellIndex
                    ? "#ffffff"
                    : isWhiteFacet(rowIndex, row, cellIndex) && (hovered || selected)
                      ? tint
                      : cell === "W"
                        ? isWhiteFacet(rowIndex, row, cellIndex)
                          ? "#ffffff"
                          : "transparent"
                        : colors[cell] || "transparent",
              }}
            />
          ))}
        </box>
      ))}
    </box>
  );
}

export function BagSilhouette() {
  const bagGrid = [
    ".....BBBBB.....",
    "....BCCCCCB....",
    "...BCCCCCCCB...",
    "..BCCCCCCCCCB..",
    ".BCCCCCCCCCCCB.",
    "BCCCCCCCCCCCCCB",
    "BCCCCCCCCCCCCCB",
    "BCCCCCCCCCCCCCB",
    "BCCCCCCCCCCCCCB",
    "BCCCCCCCCCCCCCB",
    ".BCCCCCCCCCCCB.",
    "..BCCCCCCCCCB..",
    "...BBBBBBBBB...",
  ];
  return (
    <box
      style={{
        position: "absolute",
        top: 14,
        flexDirection: "column",
        alignItems: "center",
        gap: 0,
        zIndex: 0,
      }}
    >
      {bagGrid.map((row, rowIndex) => (
        <box key={rowIndex} style={{ flexDirection: "row", gap: 0 }}>
          {row.split("").map((cell, cellIndex) => (
            <box
              key={cellIndex}
              style={{
                width: 3,
                height: 3,
                backgroundColor:
                  cell === "B" ? "#1a0f09" : cell === "C" ? "#9a6038" : "transparent",
              }}
            />
          ))}
        </box>
      ))}
    </box>
  );
}

export function DifficultyButton({
  label,
  active,
  onClick,
  icon,
  tint,
}: {
  label: string;
  active: boolean;
  onClick: () => void;
  icon?: string;
  tint: string;
}) {
  const React = globalThis.__CREACT_REACT__;
  const [hovered, setHovered] = React.useState(false);
  const [shineColumn, setShineColumn] = React.useState(-1);
  React.useEffect(() => {
    if (!hovered || active) {
      setShineColumn(-1);
      return undefined;
    }
    const timer = setInterval(() => setShineColumn((column: number) => (column + 1) % 11), 90);
    return () => clearInterval(timer);
  }, [hovered, active]);
  return (
    <SoundBox
      role="button"
      onClick={onClick}
      onPointerEnter={() => setHovered(true)}
      onPointerLeave={() => setHovered(false)}
      style={{
        width: 58,
        height: 70,
        position: "relative",
        alignItems: "center",
        justifyContent: "center",
        backgroundColor: "transparent",
        borderRadius: 0,
      }}
    >
      {active && <BagSilhouette />}
      {icon ? (
        <image
          asset={icon}
          style={{
            width: 30,
            height: 40,
            transform: active
              ? "matrix(0.9903, -0.1392, 0.1392, 0.9903, 0, 0)"
              : "matrix(1, 0, 0, 1, 0, 0)",
          }}
        />
      ) : (
        <box
          style={{
            position: "relative",
            zIndex: 1,
            flexDirection: "column",
            alignItems: "center",
            gap: 1,
            transform: active
              ? "matrix(0.9903, -0.1392, 0.1392, 0.9903, 0, 0)"
              : "matrix(1, 0, 0, 1, 0, 0)",
          }}
        >
          <RupeePixelGlyph
            tint={tint}
            shineColumn={shineColumn}
            hovered={hovered && !active}
            selected={active}
          />
        </box>
      )}
    </SoundBox>
  );
}
