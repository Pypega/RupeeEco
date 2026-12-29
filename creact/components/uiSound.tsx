import { h } from "../jsx";

let soundUnavailable = false;
export function playUiSound(sound: "hover" | "click") {
  if (soundUnavailable) return;
  const native = globalThis.__cr_native;
  if (!native || typeof native.dispatch !== "function") {
    soundUnavailable = true;
    console.error("RupeeEco UI sounds unavailable: host bridge not found");
    return;
  }
  try {
    native.dispatch(JSON.stringify({ type: "audio/sound", sound }));
  } catch (error) {
    soundUnavailable = true;
    console.error("RupeeEco UI sound dispatch failed", error);
  }
}

export function SoundBox({
  role,
  onClick,
  onPointerEnter,
  onPointerLeave,
  style,
  children,
}: {
  role?: string;
  onClick?: () => void;
  onPointerEnter?: () => void;
  onPointerLeave?: () => void;
  style?: Record<string, string | number | undefined>;
  children?: unknown;
}) {
  return (
    <box
      role={role}
      onPointerEnter={onClick ? () => {
        playUiSound("hover");
        onPointerEnter?.();
      } : onPointerEnter}
      onPointerLeave={onPointerLeave}
      onClick={onClick ? () => {
        playUiSound("click");
        onClick();
      } : undefined}
      style={style}
    >
      {children}
    </box>
  );
}
