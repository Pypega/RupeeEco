import { h } from "../jsx";
import { C, L, T, compactLayout, layoutScale } from "../theme";
import { SoundBox, playUiSound } from "./uiSound";

export function Row({ label, value }: { label: string; value: any }) {
  return (
    <box style={{ flexDirection: "row", justifyContent: "space-between", paddingY: L.rowPaddingY }}>
      <text style={{ color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body }}>{label}</text>
      <text style={{ color: C.text, fontFamily: C.fontMono, fontSize: T.body }}>{String(value)}</text>
    </box>
  );
}
export function Heading({ label, color = C.accent }: { label: string; color?: string }) {
  return (
    <text style={{ color, paddingY: 2, fontFamily: C.fontDisplay, fontSize: T.heading }}>
      {label}
    </text>
  );
}
export function Group({ title, children }: { title: string; children?: any }) {
  return (
    <box
      style={{
        flexDirection: "column",
        gap: L.sectionGap,
        paddingY: L.sectionGap,
      }}
    >
      {children && <Heading label={title} />}
      {children}
    </box>
  );
}
export function Button({
  label,
  active,
  onClick,
  color,
  secondary,
  textColor,
  compact,
  frameWidth,
}: {
  label: string;
  active?: boolean;
  onClick: () => void;
  color?: string;
  secondary?: boolean;
  textColor?: string;
  compact?: boolean;
  frameWidth?: number;
  key?: string;
}) {
  const React = globalThis.__CREACT_REACT__;
  const [hovered, setHovered] = React.useState(false);
  const handleHover = () => {
    setHovered(true);
    playUiSound("hover");
  };
  const handleClick = () => {
    playUiSound("click");
    onClick();
  };
  const scale = layoutScale();
  const width = globalThis.__CR_MOD_UI__.layout.width;
  const availableWidth = width - L.viewPadding * 4 * scale;
  const buttonWidth = frameWidth ?? 132;
  const danger = color === C.warning || color === C.danger;
  if ((!compact || frameWidth !== undefined) && (width <= 0 || buttonWidth * scale <= availableWidth)) {
    const FrameButton = globalThis.__CR_MOD_UI__.components.FrameButton;
    return (
      <box onPointerLeave={() => setHovered(false)} style={{ position: "relative", alignSelf: "flex-start", flexShrink: 0 }}>
        <FrameButton
          width={buttonWidth * scale}
          height={(compact ? 32 : secondary ? 34 : 42) * scale}
          font={(compact ? T.metadata : T.body) * scale}
          label={label}
          selected={Boolean(active || hovered)}
          danger={danger}
          onHover={handleHover}
          onPress={handleClick}
        />
      </box>
    );
  }

  return (
    <SoundBox
      role="button"
      onClick={onClick}
      style={{
        paddingY: 0,
        paddingX: compact ? 10 : secondary ? 10 : 12,
        backgroundColor: active ? (color ?? C.accent) : secondary ? "transparent" : C.card,
        borderColor: active ? C.gold : danger ? C.danger : secondary ? "transparent" : C.border,
        borderWidth: 1,
        borderRadius: L.controlRadius,
        fontFamily: C.fontSerif,
        height: compact ? 32 : secondary ? 34 : 42,
        alignSelf: "flex-start",
        alignItems: "center",
        justifyContent: "center",
      }}
    >
      <text
        style={{
          color: textColor ?? (active ? C.bg : danger ? C.danger : secondary ? C.dim : C.buttonText),
          fontFamily: C.fontBody,
          fontSize: compact ? T.metadata : T.body,
          fontWeight: 700,
          whiteSpace: "nowrap",
        }}
      >
        {label}
      </text>
    </SoundBox>
  );
}
export function Pair({ left, right }: { left: any; right: any }) {
  return (
    <box style={{ flexDirection: compactLayout() ? "column" : "row", gap: L.rowGap }}>
      <box style={{ flexGrow: 1 }}>{left}</box>
      <box style={{ flexGrow: 1 }}>{right}</box>
    </box>
  );
}
